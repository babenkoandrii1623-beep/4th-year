#!/usr/bin/env bash
set -Eeuo pipefail

USERNAME="${1:-student01}"

if [[ ${EUID} -ne 0 ]]; then
    echo 'Run this script with sudo.' >&2
    exit 1
fi

section() {
    printf '\n===== %s =====\n' "$1"
}

section 'Operating system'
cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_ID)='

section 'User and sudo'
id "${USERNAME}"
groups "${USERNAME}"
sudo -l -U "${USERNAME}" || true

section 'SSH service'
systemctl --no-pager --full status ssh
systemctl is-enabled ssh

section 'SSH journal'
journalctl -u ssh --no-pager -n 50

section 'Effective SSH settings'
sshd -T | grep -E '^(passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|permitrootlogin) '

section 'Firewall'
ufw status verbose

section 'Listening ports'
ss -lntup

section 'Network addresses'
ip addr

section 'Routing table'
ip route
