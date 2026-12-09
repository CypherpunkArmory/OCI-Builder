#!/bin/sh
# The ApkStudio app's image, on userland-ubuntu_basic: what Android Studio needs from the system
# (its runtime, JetBrains', comes from apkstudio-fetch.sh); libegl1 for skiko, which draws
# Studio's Compose screens (the New Project wizard among them). git for projects, wmctrl to maximize
# Studio's window, adb as a fallback on amd64 (arm64 uses android-sdk-tools' newer one, which also
# finds the phone by mDNS).
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates curl unzip git socat \
  fontconfig fonts-dejavu-core libxtst6 libxi6 libxrender1 libfreetype6 libegl1 \
  wmctrl adb
apt-get clean
rm -rf /var/lib/apt/lists/*

# A login shell (the session's terminal) finds the SDK and Studio's runtime, as Studio does.
cat > /etc/profile.d/apkstudio.sh <<'EOF'
# The SDK the app downloaded into /opt, or one installed in the home folder
if [ -d /opt/android-sdk/platforms ]; then export ANDROID_HOME=/opt/android-sdk
else export ANDROID_HOME="$HOME/Android/Sdk"; fi
export JAVA_HOME=/opt/apkstudio/jbr
case ":$PATH:" in *":$ANDROID_HOME/platform-tools:"*) ;; *) PATH="$PATH:$ANDROID_HOME/platform-tools" ;; esac
EOF
