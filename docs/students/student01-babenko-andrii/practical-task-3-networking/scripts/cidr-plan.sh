#!/usr/bin/env bash
set -Eeuo pipefail

cat <<'EOF'
CIDR plan for 10.20.0.0/16
=========================
10.20.1.0/24   Management    gateway 10.20.1.1
10.20.2.0/24   Servers       gateway 10.20.2.1
10.20.10.0/24  Kubernetes    gateway 10.20.10.1
10.20.20.0/24  Applications  gateway 10.20.20.1
10.20.30.0/24  Monitoring    gateway 10.20.30.1

Mask: 255.255.255.0
Usable hosts per /24: 254
EOF
