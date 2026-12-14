#!/bin/bash
# shared ssh helpers: poll sshd, retry every remote command, survive guest drops
SSHO="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=10 -o ServerAliveInterval=5 -o ServerAliveCountMax=3 -o TCPKeepAlive=yes"

_hn(){ case "$1" in
  ms3)  echo "2220 vagrant vagrant Metasploitable3";;
  kali) echo "2222 kali kali $(VBoxManage list vms | grep -oE 'kali-linux-[^"]+' | head -1)";;
  sens) echo "2230 lab cne417 Ubuntu-Sensor";;
esac; }

guest_ssh_start(){
  local h=$1; local line; line=$(_hn "$h")
  set -- $line; local port=$1 user=$2 pass=$3 vm=$4
  [ -z "$vm" ] && return 1
  VBoxManage guestcontrol "$vm" run --exe /bin/bash --username "$user" --password "$pass" --wait-stdout -- \
    -c "echo $pass | sudo -S systemctl start ssh 2>/dev/null || echo $pass | sudo -S service ssh start 2>/dev/null; true" >/dev/null 2>&1
  return 0
}

sshd_wait(){
  local h=$1; local line; line=$(_hn "$h"); set -- $line
  local port=$1 user=$2 pass=$3 i
  for i in $(seq 1 24); do
    timeout 12 sshpass -p "$pass" ssh $SSHO -p "$port" "$user"@127.0.0.1 'true' >/dev/null 2>&1 && return 0
    [ $((i % 4)) -eq 1 ] && guest_ssh_start "$h"
    sleep 5
  done
  echo "[sshd_wait $h gave up]" >&2
  return 1
}

sshd_wait_all(){ local h; for h in ms3 kali sens; do sshd_wait "$h"; done; }

rsh(){
  local h=$1; shift; local cmd="$*"
  local line; line=$(_hn "$h"); set -- $line
  local port=$1 user=$2 pass=$3 i out rc
  local tmo=${RSH_TIMEOUT:-120}
  for i in $(seq 1 "${RSH_RETRIES:-6}"); do
    out=$(timeout "$tmo" sshpass -p "$pass" ssh $SSHO -p "$port" "$user"@127.0.0.1 "$cmd" 2>&1); rc=$?
    if [ $rc -eq 0 ] && ! printf '%s' "$out" | grep -qE 'banner exchange|Connection timed out|Connection closed by remote|kex_exchange_identification|Connection reset by peer'; then
      printf '%s\n' "$out"; return 0
    fi
    echo "[rsh $h try $i rc=$rc: $(printf '%s' "$out" | head -1)]" >&2
    sshd_wait "$h" >/dev/null 2>&1
    sleep 5
  done
  printf '%s\n' "$out"; return 1
}

rscp(){ rget "$@"; }

rput(){
  # rput <host> <local-file> <remote-path>
  local h=$1 lf=$2 rf=$3
  local line; line=$(_hn "$h"); set -- $line
  local port=$1 user=$2 pass=$3 i
  for i in 1 2 3 4; do
    timeout 120 sshpass -p "$pass" scp -O $SSHO -P "$port" "$lf" "$user@127.0.0.1:$rf" && return 0
    sshd_wait "$h" >/dev/null 2>&1
    sleep 5
  done
  return 1
}

rget(){
  # rget <host> <remote-path> <local-path>
  local h=$1 rp=$2 lp=$3
  local line; line=$(_hn "$h"); set -- $line
  local port=$1 user=$2 pass=$3 i
  for i in 1 2 3 4 5 6; do
    timeout 240 sshpass -p "$pass" scp -O $SSHO -P "$port" "$user@127.0.0.1:$rp" "$lp" && return 0
    sshd_wait "$h" >/dev/null 2>&1
    sleep 5
  done
  echo "[rget $h $rp failed]" >&2
  return 1
}
