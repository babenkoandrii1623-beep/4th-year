#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ${EUID} -ne 0 ]]; then
    echo 'Run with sudo.' >&2
    exit 1
fi

for ns in lab-router lab-client lab-server lab-app; do
    ip netns del "${ns}" 2>/dev/null || true
done

for bridge in lab-br-management lab-br-servers lab-br-applications; do
    ip link del "${bridge}" 2>/dev/null || true
done

echo 'Network lab cleaned.'
