#!/bin/sh
# The Inky app's image, on userland-ubuntu_basic: Inkscape, opening on its welcome screen's "Time to
# Draw" tab, and wmctrl, with which the app's script maximizes Inkscape's window. The Standard
# desktop already keeps every window on screen, so Inkscape's dialogs no longer need a rule of their
# own.
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends wmctrl
apt-get install -y inkscape
apt-get clean
rm -rf /var/lib/apt/lists/*

# Inkscape's welcome screen opens on "Time to Draw" (a new document from a template, or open one).
# On a user's first start of a version it opens on Quick Setup instead and goes through two more
# tabs, unless their preferences record that version's welcome as shown, so new users' homes start
# with that.
v=$(dpkg-query -W -f='${Version}' inkscape | sed 's/^[0-9]*://; s/-.*//')
mkdir -p /etc/skel/.config/inkscape
cat > /etc/skel/.config/inkscape/preferences.xml <<XML
<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<inkscape version="1">
  <group id="options">
    <group id="boot">
      <group id="shown" ver$v="1" />
    </group>
  </group>
</inkscape>
XML
