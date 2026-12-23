#!/usr/bin/env bash
set -Eeuo pipefail

readonly SSH_DROPIN='/etc/ssh/sshd_config.d/99-linux-server-lab.conf'

usage() {
    cat <<'EOF'
Usage:
  SSH_PUBLIC_KEY='ssh-ed25519 AAAA...' sudo -E ./setup-server.sh [username]

The script requires a public SSH key so password authentication is not
disabled before key-based access is prepared.
EOF
}

if [[ ${1:-} == '-h' || ${1:-} == '--help' ]]; then
    usage
    exit 0
fi

if [[ ${EUID} -ne 0 ]]; then
    echo 'Run this script with sudo.' >&2
    exit 1
fi

USERNAME="${1:-student01}"
SSH_PUBLIC_KEY="${SSH_PUBLIC_KEY:-}"

if [[ ! ${USERNAME} =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; then
    echo "Invalid Linux username: ${USERNAME}" >&2
    exit 1
fi

if [[ -z ${SSH_PUBLIC_KEY} ]]; then
    echo 'SSH_PUBLIC_KEY is empty. Pass the public key through the environment.' >&2
    usage >&2
    exit 1
fi

if [[ ! ${SSH_PUBLIC_KEY} =~ ^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp256)[[:space:]] ]]; then
    echo 'SSH_PUBLIC_KEY does not look like an OpenSSH public key.' >&2
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install --yes openssh-server ufw

if ! id "${USERNAME}" >/dev/null 2>&1; then
    useradd --create-home --shell /bin/bash "${USERNAME}"
fi

usermod --append --groups sudo "${USERNAME}"

echo "Set a local sudo password for ${USERNAME}. This password is not stored by the script."
passwd "${USERNAME}"

SSH_DIR="/home/${USERNAME}/.ssh"
AUTHORIZED_KEYS="${SSH_DIR}/authorized_keys"
install --directory --owner "${USERNAME}" --group "${USERNAME}" --mode 700 "${SSH_DIR}"
touch "${AUTHORIZED_KEYS}"
chmod 600 "${AUTHORIZED_KEYS}"
chown "${USERNAME}:${USERNAME}" "${AUTHORIZED_KEYS}"

if ! grep --fixed-strings --line-regexp --quiet "${SSH_PUBLIC_KEY}" "${AUTHORIZED_KEYS}"; then
    printf '%s\n' "${SSH_PUBLIC_KEY}" >> "${AUTHORIZED_KEYS}"
fi

install --directory --mode 755 /etc/ssh/sshd_config.d
cat > "${SSH_DROPIN}" <<'EOF'
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no
PermitRootLogin no
UsePAM yes
EOF
chmod 644 "${SSH_DROPIN}"

sshd -t
systemctl enable --now ssh
systemctl reload ssh

ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw --force enable

echo
echo 'Server configuration completed successfully.'
echo "User: ${USERNAME}"
echo "SSH drop-in: ${SSH_DROPIN}"
echo
systemctl is-active ssh
ufw status verbose
