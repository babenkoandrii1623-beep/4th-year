#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ${EUID} -ne 0 ]]; then
    echo 'Run with sudo.' >&2
    exit 1
fi

readonly ROUTER='lab-router'
readonly CLIENT='lab-client'
readonly SERVER='lab-server'
readonly APP='lab-app'

namespaces=("${ROUTER}" "${CLIENT}" "${SERVER}" "${APP}")
bridges=(lab-br-management lab-br-servers lab-br-applications)

cleanup_existing() {
    for ns in "${namespaces[@]}"; do
        ip netns del "${ns}" 2>/dev/null || true
    done
    for bridge in "${bridges[@]}"; do
        ip link del "${bridge}" 2>/dev/null || true
    done
}

cleanup_existing

for ns in "${namespaces[@]}"; do
    ip netns add "${ns}"
    ip netns exec "${ns}" ip link set lo up
done

for bridge in "${bridges[@]}"; do
    ip link add "${bridge}" type bridge
    ip link set "${bridge}" up
done

connect() {
    local ns="$1"
    local ns_if="$2"
    local bridge="$3"
    local bridge_if="$4"
    ip link add "${ns_if}" type veth peer name "${bridge_if}"
    ip link set "${ns_if}" netns "${ns}"
    ip link set "${bridge_if}" master "${bridge}"
    ip link set "${bridge_if}" up
    ip netns exec "${ns}" ip link set "${ns_if}" up
}

connect "${ROUTER}" router-mgmt lab-br-management br-router-mgmt
connect "${ROUTER}" router-servers lab-br-servers br-router-servers
connect "${ROUTER}" router-apps lab-br-applications br-router-apps
connect "${CLIENT}" client-mgmt lab-br-management br-client-mgmt
connect "${SERVER}" server-net lab-br-servers br-server-net
connect "${APP}" app-net lab-br-applications br-app-net

ip netns exec "${ROUTER}" ip addr add 10.20.1.1/24 dev router-mgmt
ip netns exec "${ROUTER}" ip addr add 10.20.2.1/24 dev router-servers
ip netns exec "${ROUTER}" ip addr add 10.20.20.1/24 dev router-apps
ip netns exec "${ROUTER}" sysctl -w net.ipv4.ip_forward=1 >/dev/null

ip netns exec "${CLIENT}" ip addr add 10.20.1.10/24 dev client-mgmt
ip netns exec "${CLIENT}" ip route add default via 10.20.1.1

ip netns exec "${SERVER}" ip addr add 10.20.2.10/24 dev server-net
ip netns exec "${SERVER}" ip route add default via 10.20.2.1

ip netns exec "${APP}" ip addr add 10.20.20.10/24 dev app-net
ip netns exec "${APP}" ip addr add 10.20.20.11/24 dev app-net
ip netns exec "${APP}" ip addr add 10.20.20.12/24 dev app-net
ip netns exec "${APP}" ip route add default via 10.20.20.1

echo 'Network lab created.'
echo 'Namespaces: lab-router, lab-client, lab-server, lab-app'
echo 'Run: sudo ./scripts/verify-lab.sh'
