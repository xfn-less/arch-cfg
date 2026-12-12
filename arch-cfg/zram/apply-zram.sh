#!/bin/sh
# 一键安装并启用 zram 交换空间（Arch Linux / systemd）
set -eu

sudo pacman -S --needed --noconfirm zram-generator
sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
# 最多 4G 虚拟交换空间，按需压缩，通常实际只占几百 MB ~ 1.5G 物理内存
zram-size = min(ram / 2, 4096)
compression-algorithm = zstd
swap-priority = 100
EOF
sudo systemctl daemon-reload
sudo systemctl restart systemd-zram-setup@zram0.service

echo '--- zram status ---'
zramctl
swapon --show
