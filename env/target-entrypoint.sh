#!/bin/sh
# Managed node start: public key of the control node -> ~ubuntu/.ssh/authorized_keys, then systemd.
set -e
i=0
while [ ! -s /keys/id_ed25519.pub ] && [ "$i" -lt 60 ]; do sleep 1; i=$((i + 1)); done
install -d -m 700 -o ubuntu -g ubuntu /home/ubuntu/.ssh
install -m 600 -o ubuntu -g ubuntu /keys/id_ed25519.pub /home/ubuntu/.ssh/authorized_keys
exec "$@"
