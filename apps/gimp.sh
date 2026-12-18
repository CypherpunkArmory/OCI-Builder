#!/bin/sh
# The GIMP app's image, on userland-ubuntu_basic: GIMP; wmctrl, with which the app's script
# maximizes GIMP's window; and a colour emoji font, which GIMP's welcome dialog uses for its
# links' icons.
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends wmctrl fonts-noto-color-emoji
apt-get install -y gimp
apt-get clean
rm -rf /var/lib/apt/lists/*
