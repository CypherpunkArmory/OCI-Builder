#!/bin/sh
# The GIMP app's image, on userland-ubuntu_basic: GIMP, without its welcome dialog; wmctrl, with
# which the app's script maximizes GIMP's window; and a colour emoji font, which the welcome dialog
# (still in GIMP's Help menu) uses for its links' icons.
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends wmctrl fonts-noto-color-emoji
apt-get install -y gimp
apt-get clean
rm -rf /var/lib/apt/lists/*

# No welcome dialog. Turning it off in GIMP's settings still leaves it on a user's first start of a
# version (when their own settings have no config-version, or an older one), so new users' homes
# start with this version's. And no checking gimp.org for a newer GIMP: it comes with the image.
for f in /etc/gimp/*/gimprc; do
  printf '(show-welcome-dialog no)\n(check-updates no)\n' >> "$f"
done
v=$(dpkg-query -W -f='${Version}' gimp | sed 's/^[0-9]*://; s/-.*//')
mkdir -p "/etc/skel/.config/GIMP/${v%.*}"
printf '(config-version "%s")\n' "$v" > "/etc/skel/.config/GIMP/${v%.*}/gimprc"
