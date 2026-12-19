#!/bin/sh
# The GIMP app's image, on userland-ubuntu_basic: GIMP, opening on its Create or Open dialog;
# wmctrl, with which the app's script maximizes GIMP's window; and a colour emoji font, which GIMP's
# welcome dialog uses for its links' icons.
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends wmctrl fonts-noto-color-emoji
apt-get install -y gimp
apt-get clean
rm -rf /var/lib/apt/lists/*

# GIMP starts with its welcome dialog on the Create tab: create a new image, open one, or pick a
# recent one. It opens on the Welcome tab (what's new) instead on a user's first start of a version,
# when their own settings have no config-version or an older one, so new users' homes start with
# this version's. And no checking gimp.org for a newer GIMP: it comes with the image.
for f in /etc/gimp/*/gimprc; do
  printf '(check-updates no)\n' >> "$f"
done
v=$(dpkg-query -W -f='${Version}' gimp | sed 's/^[0-9]*://; s/-.*//')
mkdir -p "/etc/skel/.config/GIMP/${v%.*}"
printf '(config-version "%s")\n' "$v" > "/etc/skel/.config/GIMP/${v%.*}/gimprc"
