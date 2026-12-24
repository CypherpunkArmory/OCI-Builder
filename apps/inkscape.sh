#!/bin/sh
# The Inky app's image, on userland-ubuntu_basic: Inkscape, and wmctrl, with which the app's script
# maximizes Inkscape's window. The Standard desktop already keeps every window on screen, so
# Inkscape's dialogs no longer need a rule of their own.
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends wmctrl
apt-get install -y inkscape
apt-get clean
rm -rf /var/lib/apt/lists/*
