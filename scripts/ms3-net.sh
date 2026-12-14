#!/bin/bash
if ! grep -q "auto eth1" /etc/network/interfaces; then
cat >> /etc/network/interfaces <<'EOF'
auto eth1
iface eth1 inet static
    address 10.10.10.20
    netmask 255.255.255.0
EOF
fi
ifup eth1
ip -brief addr
