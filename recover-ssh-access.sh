#!/usr/bin/env bash
# recover-ssh-access.sh
# WHEN: run this in the provider CONSOLE (Hostinger hPanel "Browser terminal" or
#       Contabo VNC) after a lockout, to re-grant SSH key access so Howard / Claude
#       can SSH back in. Then connect normally with the key.
# SAFE: contains ONLY a PUBLIC SSH key + standard sshd-enable steps. No secrets.
#       Public keys are designed to be shared, so this file is safe to host anywhere
#       (even a public URL) and safe to `curl ... | bash`.
# IDEMPOTENT: re-running it does nothing harmful.
set -e

PUBKEY='ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHE4vY5NhcDdXbSUqqNii77uAxMjA4GjFtW0w70Rkdfa marky.kessa.ky@gmail.com'

# 1. authorize the key for root
mkdir -p /root/.ssh && chmod 700 /root/.ssh
touch /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys
grep -qF "$PUBKEY" /root/.ssh/authorized_keys || echo "$PUBKEY" >> /root/.ssh/authorized_keys

# 2. make sure sshd accepts key auth for root (key-only; password stays off)
mkdir -p /etc/ssh/sshd_config.d
cat > /etc/ssh/sshd_config.d/00-recovery.conf <<'CONF'
PubkeyAuthentication yes
PermitRootLogin prohibit-password
CONF
sshd -t && systemctl restart ssh

# 3. bring Tailscale up if installed (so the tailnet IP works again)
command -v tailscale >/dev/null 2>&1 && tailscale up 2>/dev/null || true

echo "OK: SSH key access restored. Howard's key is authorized."
echo "Connect now:  ssh root@<box-ip-or-tailnet-name>"
