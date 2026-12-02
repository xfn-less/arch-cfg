#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"

for name in 60 laptop new; do
    kanata --check --cfg "kanata/$name.kbd"
done
sudo install -Dm644 kanata/kanata@.service /etc/systemd/system/kanata@.service
sudo install -Dm644 kanata/70-vial.rules /etc/udev/rules.d/70-vial.rules
for name in 60 laptop new; do
    sudo install -Dm644 "kanata/$name.kbd" "/etc/kanata/$name.kbd"
done
sudo systemctl daemon-reload
sudo udevadm control --reload-rules
sudo systemctl enable kanata@60 kanata@laptop kanata@new
sudo systemctl restart kanata@60 kanata@laptop kanata@new
