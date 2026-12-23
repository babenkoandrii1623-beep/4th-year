#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ${EUID} -ne 0 ]]; then
    echo 'Run with sudo.' >&2
    exit 1
fi

echo '=== Namespaces ==='
ip netns list
echo
echo '=== Router forwarding ==='
ip netns exec lab-router sysctl net.ipv4.ip_forward
echo
echo '=== Client routes ==='
ip netns exec lab-client ip route
echo
echo '=== Client -> Router ==='
ip netns exec lab-client ping -c 2 -W 1 10.20.1.1
echo
echo '=== Client -> Server Network ==='
ip netns exec lab-client ping -c 2 -W 1 10.20.2.10
echo
echo '=== Client -> Applications Network ==='
ip netns exec lab-client ping -c 2 -W 1 10.20.20.10
echo
echo '=== Application addresses ==='
ip netns exec lab-app ip addr show dev app-net
