#!/usr/bin/env python3
"""
Tiny load tester for any OpenAI-compatible chat endpoint (vLLM, NIM, TensorRT-LLM/Triton OpenAI frontend).
Standard library only, so it runs on the VM host or your Mac (through an SSH tunnel).

Measures, per concurrency level:
  TTFT  - time to first token (prefill + queueing)     -> what a chat user "feels"
  TPOT  - time per output token after the first (decode)
  E2E   - total request latency
  Throughput - output tokens/s across ALL concurrent requests -> what the operator pays for

Usage:
  python3 llm_load_test.py --url http://localhost:8000 --model Qwen/Qwen2.5-1.5B-Instruct --concurrency 1,8,32
"""
import argparse
import json
import statistics
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor

PROMPTS = [
    "Explain in three sentences why GPUs are good at matrix multiplication.",
    "Write a short haiku about liquid cooling in a data center.",
    "List five things to check before commissioning a GPU rack.",
    "What is the difference between training and inference? Answer briefly.",
    "Describe what an InfiniBand fabric is used for in an AI cluster.",
    "Give two reasons a GPU might throttle its clocks.",
]


def one_request(url, model, prompt, max_tokens, api_key):
    body = json.dumps({
        "model": model,
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": max_tokens,
        "temperature": 0.7,
        "stream": True,
        "stream_options": {"include_usage": True},
    }).encode()
    headers = {"Content-Type": "application/json"}
    if api_key:
        headers["Authorization"] = f"Bearer {api_key}"
    req = urllib.request.Request(f"{url}/v1/chat/completions", data=body, headers=headers)
    t0 = time.perf_counter()
    ttft = None
    chunks = 0
    usage_tokens = None
    with urllib.request.urlopen(req, timeout=300) as resp:
        for raw in resp:
            line = raw.decode("utf-8", "ignore").strip()
            if not line.startswith("data:"):
                continue
            data = line[5:].strip()
            if data == "[DONE]":
                break
            try:
                obj = json.loads(data)
            except json.JSONDecodeError:
                continue
            if obj.get("usage"):
                usage_tokens = obj["usage"].get("completion_tokens")
            for ch in obj.get("choices", []):
                if ch.get("delta", {}).get("content"):
                    if ttft is None:
                        ttft = time.perf_counter() - t0
                    chunks += 1
    e2e = time.perf_counter() - t0
    tokens = usage_tokens or chunks  # fall back to chunk count if the server sends no usage
    tpot = (e2e - ttft) / max(tokens - 1, 1) if ttft is not None else float("nan")
    return {"ttft": ttft if ttft is not None else float("nan"), "e2e": e2e, "tokens": tokens, "tpot": tpot}


def pct(values, p):
    values = sorted(v for v in values if v == v)  # drop NaN
    if not values:
        return float("nan")
    k = min(len(values) - 1, int(round(p / 100 * (len(values) - 1))))
    return values[k]


def run_level(args, conc):
    n = max(args.requests, conc * 2)
    prompts = [PROMPTS[i % len(PROMPTS)] for i in range(n)]
    t0 = time.perf_counter()
    with ThreadPoolExecutor(max_workers=conc) as ex:
        results = list(ex.map(lambda p: one_request(args.url, args.model, p, args.max_tokens, args.api_key), prompts))
    wall = time.perf_counter() - t0
    total_tokens = sum(r["tokens"] for r in results)
    return {
        "conc": conc, "n": n,
        "ttft_p50": pct([r["ttft"] for r in results], 50), "ttft_p95": pct([r["ttft"] for r in results], 95),
        "tpot_p50": pct([r["tpot"] for r in results], 50),
        "e2e_p50": pct([r["e2e"] for r in results], 50),
        "tok_s": total_tokens / wall, "req_s": n / wall,
        "tok_per_req": statistics.mean(r["tokens"] for r in results),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", default="http://localhost:8000")
    ap.add_argument("--model", required=True)
    ap.add_argument("--concurrency", default="1,8,32")
    ap.add_argument("--requests", type=int, default=16, help="minimum requests per level")
    ap.add_argument("--max-tokens", type=int, default=256)
    ap.add_argument("--api-key", default="", help="only if the server needs one")
    args = ap.parse_args()

    print("warm-up request...")
    one_request(args.url, args.model, "Say hello.", 16, args.api_key)
    print(f"{'conc':>5} {'reqs':>5} {'TTFT p50':>9} {'TTFT p95':>9} {'TPOT p50':>9} {'E2E p50':>8} "
          f"{'tok/s':>8} {'req/s':>6} {'tok/req':>7}")
    for c in [int(x) for x in args.concurrency.split(",")]:
        r = run_level(args, c)
        print(f"{r['conc']:>5} {r['n']:>5} {r['ttft_p50']*1000:>7.0f}ms {r['ttft_p95']*1000:>7.0f}ms "
              f"{r['tpot_p50']*1000:>7.1f}ms {r['e2e_p50']:>7.2f}s {r['tok_s']:>8.0f} {r['req_s']:>6.2f} "
              f"{r['tok_per_req']:>7.0f}")
    print("\nRead it like an operator: as concurrency rises, total tok/s should climb (batching) while "
          "per-user TTFT/TPOT get worse. The 'right' concurrency is the highest one that still meets your latency SLO.")


if __name__ == "__main__":
    main()
