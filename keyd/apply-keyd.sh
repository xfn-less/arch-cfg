#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"

keyd check 60.conf laptop.conf new.conf
for name in 60 laptop new; do
    sudo install -Dm644 "$name.conf" "/etc/keyd/$name.conf"
done
sudo install -Dm644 70-vial.rules /etc/udev/rules.d/70-vial.rules
sudo udevadm control --reload-rules
sudo systemctl restart keyd.service
