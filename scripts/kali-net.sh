#!/bin/bash
IFACE=$(ip -o link show | awk -F': ' '{print $2}' | grep -E '^eth[1-9]' | head -1)
if [ -z "$IFACE" ]; then IFACE=$(ip -o link show | awk -F': ' '{print $2}' | grep -vE '^(lo|eth0)' | head -1); fi
echo "iface=$IFACE"
nmcli con delete labnet 2>/dev/null
nmcli con add type ethernet ifname "$IFACE" con-name labnet ip4 10.10.10.10/24
nmcli con up labnet
ip -brief addr
