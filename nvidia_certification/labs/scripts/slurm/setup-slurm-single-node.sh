#!/usr/bin/env bash
# Single-node Slurm with GPU GRES (Lab 06). Controller + compute on the same VM.
# Tested logic for Ubuntu 22.04/24.04 packages (slurm-wlm). Run with sudo.
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }

apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y munge slurm-wlm

# 1. MUNGE: authentication between Slurm daemons (the package generates /etc/munge/munge.key)
[ -s /etc/munge/munge.key ] || { /usr/sbin/mungekey --create 2>/dev/null || create-munge-key -f; }
chown munge:munge /etc/munge/munge.key && chmod 400 /etc/munge/munge.key
systemctl enable --now munge
munge -n | unmunge | grep -q STATUS && echo "munge OK"

# 2. Directories the daemons expect
mkdir -p /etc/slurm /var/spool/slurmctld /var/spool/slurmd /var/log/slurm
chown slurm:slurm /var/spool/slurmctld /var/log/slurm

HOST=$(hostname -s)
NGPU=$(nvidia-smi -L | wc -l)
# slurmd -C prints this node's real hardware as a NodeName line. Drop the UpTime line and
# shave 5% off RealMemory so the node isn't marked "low memory" if the OS uses a bit more.
NODELINE=$(slurmd -C | head -1 | awk '{
  for (i=1;i<=NF;i++){ if ($i ~ /^RealMemory=/){ split($i,a,"="); $i="RealMemory=" int(a[2]*0.95) } }
  print }')

# 3. slurm.conf: the cluster definition
cat > /etc/slurm/slurm.conf <<CONF
ClusterName=lab
SlurmctldHost=${HOST}
AuthType=auth/munge
SlurmUser=slurm
StateSaveLocation=/var/spool/slurmctld
SlurmdSpoolDir=/var/spool/slurmd
SlurmctldLogFile=/var/log/slurm/slurmctld.log
SlurmdLogFile=/var/log/slurm/slurmd.log
ReturnToService=2
# Scheduling: backfill lets small jobs jump ahead if they don't delay the big job at the front
SchedulerType=sched/backfill
# cons_tres = schedule individual cores, memory and GPUs (not whole nodes)
SelectType=select/cons_tres
SelectTypeParameters=CR_Core_Memory
ProctrackType=proctrack/linuxproc
GresTypes=gpu
${NODELINE} Gres=gpu:${NGPU} State=UNKNOWN
PartitionName=gpu Nodes=${HOST} Default=YES MaxTime=02:00:00 State=UP
CONF

# 4. gres.conf: which device files are the GPUs
: > /etc/slurm/gres.conf
for i in $(seq 0 $((NGPU-1))); do echo "Name=gpu File=/dev/nvidia${i}" >> /etc/slurm/gres.conf; done

systemctl enable --now slurmctld
systemctl enable --now slurmd
sleep 3
scontrol update nodename="${HOST}" state=resume 2>/dev/null || true
sinfo
echo
echo "Try:  srun --gres=gpu:1 nvidia-smi -L"
echo "Logs: /var/log/slurm/slurmctld.log and slurmd.log ;  check config: scontrol show node ${HOST}"
