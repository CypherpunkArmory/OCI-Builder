#!/bin/sh
# The DroidStudio app's image, on userland-ubuntu_basic: what Android Studio needs from the system
# (its runtime, JetBrains', comes from droidstudio-fetch.sh); libegl1 for skiko, which draws
# Studio's Compose screens (the New Project wizard among them). git for projects, wmctrl to maximize
# Studio's window, adb as a fallback on amd64 (arm64 uses android-sdk-tools' newer one, which also
# finds the phone by mDNS).
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates curl unzip git \
  fontconfig fonts-dejavu-core libxtst6 libxi6 libxrender1 libfreetype6 libegl1 \
  wmctrl adb
apt-get clean
rm -rf /var/lib/apt/lists/*

# A login shell (the session's terminal) finds the SDK and Studio's runtime, as Studio does.
cat > /etc/profile.d/droidstudio.sh <<'EOF'
export ANDROID_HOME="$HOME/Android/Sdk"
export JAVA_HOME=/opt/droidstudio/jbr
case ":$PATH:" in *":$ANDROID_HOME/platform-tools:"*) ;; *) PATH="$PATH:$ANDROID_HOME/platform-tools" ;; esac
EOF
