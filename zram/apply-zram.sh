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

if [ ! -d "/lib/modules/$(uname -r)" ]; then
    echo "内核已升级（当前运行 $(uname -r)），配置已写好，重启后自动生效。"
    exit 0
fi

sudo systemctl restart systemd-zram-setup@zram0.service

echo '--- zram status ---'
zramctl
swapon --show
