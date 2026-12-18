#!/bin/sh
# Control node start: SSH key pair in /keys (generated once), private key copied with mode 600.
set -e
if [ ! -s /keys/id_ed25519 ]; then
  ssh-keygen -q -t ed25519 -N '' -C lab6-control -f /keys/id_ed25519
fi
install -d -m 700 /root/.ssh
install -m 600 /keys/id_ed25519 /root/.ssh/id_ed25519
install -m 644 /keys/id_ed25519.pub /root/.ssh/id_ed25519.pub
exec "$@"
