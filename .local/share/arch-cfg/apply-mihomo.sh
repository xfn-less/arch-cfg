#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"

sudo install -Dm755 mihomo/mihomoctl /usr/local/bin/mihomoctl
sudo install -Dm644 mihomo/mihomo.service /etc/systemd/system/mihomo.service
sudo systemctl daemon-reload
sudo systemctl enable mihomo
sudo systemctl restart mihomo
