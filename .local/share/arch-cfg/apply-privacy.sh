#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"

sudo install -Dm644 privacy/disable-capture.conf /etc/modprobe.d/disable-capture.conf
sudo install -Dm644 privacy/99-disable-capture.rules /etc/udev/rules.d/99-disable-capture.rules
sudo install -Dm644 privacy/99-disable-onboard-mic.conf /etc/wireplumber/wireplumber.conf.d/99-disable-onboard-mic.conf
sudo udevadm control --reload-rules
systemctl --user restart wireplumber
# Reboot for the camera driver blacklist to take effect.
