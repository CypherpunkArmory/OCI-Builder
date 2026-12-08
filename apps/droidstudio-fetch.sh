#!/bin/sh
# What the DroidStudio image adds for $TARGETARCH, fetched into /out/opt/droidstudio and checked
# against published or pinned checksums. Run in a stage on the build machine's own architecture
# (Dockerfile.droidstudio), so nothing here runs under emulation.
#
#   jbr/      JetBrains Runtime 25, the build Android Studio bundles, for this architecture, as a
#             full JDK (jbrsdk): Studio runs on it (STUDIO_JDK), and Gradle builds with it, which
#             needs its jlink. Studio's own is x86-64 only.
#   arm64/    on arm64, the native parts Android Studio ships only for x86-64, from the same
#             open-source projects for aarch64 (droidstudio copies them into Studio once it is
#             downloaded), and android-sdk-tools: static aarch64 builds of the SDK's aapt2, aidl,
#             zipalign and adb (Google's are x86-64 only), which droidstudio puts in their place.
#
# The versions match Android Studio Rabbit 3 (2026.2.3.6), the one droidstudio installs.
set -eu
O=/out/opt/droidstudio
mkdir -p "$O" /tmp/f
cd /tmp/f

JBR=25.0.4.1 JBR_BUILD=b635.79
case "$TARGETARCH" in
  arm64) jbr_arch=aarch64 ;;
  amd64) jbr_arch=x64 ;;
  *) echo "unsupported architecture $TARGETARCH" >&2; exit 1 ;;
esac
f=jbrsdk-$JBR-linux-$jbr_arch-$JBR_BUILD.tar.gz
curl -fsSLO "https://cache-redirector.jetbrains.com/intellij-jbr/$f"
curl -fsSLO "https://cache-redirector.jetbrains.com/intellij-jbr/$f.checksum"
sha512sum -c "$f.checksum"
mkdir -p "$O/jbr"
tar -xzf "$f" -C "$O/jbr" --strip-components=1

[ "$TARGETARCH" = arm64 ] || exit 0
N=$O/arm64
mkdir -p "$N"

# get URL SHA256 FILE
get() {
  curl -fsSL -o "$3" "$1"
  echo "$2  $3" | sha256sum -c
}
M=https://repo1.maven.org/maven2
# Studio's lib/jna/amd64/libjnidispatch.so is JNA 5.17.0's x86-64 one, its terminal pty4j 0.13.13's,
# and its skiko 0.150.1's (whose jar names the arm64 library's sha256).
get $M/net/java/dev/jna/jna/5.17.0/jna-5.17.0.jar \
  b3a9408e7c51e08ef0e3bfcc08f443f6ec0f6191ba8cd7c18d53d2b22e5bdbc0 jna.jar
unzip -p jna.jar com/sun/jna/linux-aarch64/libjnidispatch.so > "$N/libjnidispatch.so"
get $M/org/jetbrains/pty4j/pty4j/0.13.13/pty4j-0.13.13.jar \
  e9bf5de4703d14e175d846f267e41291896caa9d4cecc365a17178e4612b2fd7 pty4j.jar
unzip -p pty4j.jar resources/com/pty4j/native/linux/aarch64/libpty.so > "$N/libpty.so"
get $M/org/jetbrains/skiko/skiko-awt-runtime-linux-arm64/0.150.1/skiko-awt-runtime-linux-arm64-0.150.1.jar \
  2de2e59a628ff459c42fb51e636f6d10bcff1474ece1a3f97bddd2830f45a893 skiko.jar
unzip -p skiko.jar libskiko-linux-arm64.so > "$N/libskiko-linux-arm64.so"

# fsnotifier (file watching), restarter and the sqlite library, from IntelliJ IDEA's aarch64
# build of the same platform (2026.2): open source (intellij-community), shipped with it.
f=idea-2026.2.6-aarch64.tar.gz
curl -fsSLO "https://download.jetbrains.com/idea/$f"
curl -fsSLO "https://download.jetbrains.com/idea/$f.sha256"
sha256sum -c "$f.sha256"
mkdir idea
tar -xzf "$f" -C idea --strip-components=1 --wildcards \
  '*/bin/fsnotifier' '*/bin/restarter' '*/lib/native/linux-aarch64/libsqliteij.so'
cp idea/bin/fsnotifier idea/bin/restarter idea/lib/native/linux-aarch64/libsqliteij.so "$N/"
rm -rf idea "$f"

# lzhiyong/android-sdk-tools 37.0.0: AOSP android-17.0.0_r1, static (musl), Apache-2.0. Pinned to
# the archive's sha256 as first downloaded; the project publishes none.
get https://github.com/lzhiyong/android-sdk-tools/releases/download/37.0.0/android-sdk-tools-static-aarch64.zip \
  f6a4783f86e4edb164df6e5444681f817039f5a75f626299e55904e82795e234 sdk-tools.zip
mkdir -p "$N/sdk-tools"
unzip -q sdk-tools.zip 'build-tools/*' 'platform-tools/adb' -d "$N/sdk-tools"
chmod -R a+rX "$O"
chmod a+x "$N"/fsnotifier "$N"/restarter "$N"/sdk-tools/build-tools/* "$N"/sdk-tools/platform-tools/adb
