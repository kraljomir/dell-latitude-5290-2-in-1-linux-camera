#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
export LC_ALL=C
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
STATE=/var/lib/latitude5290-camera
PLUGIN=/usr/lib/x86_64-linux-gnu/spa-0.2/libcamera/libspa-libcamera.so
MODULE=int3472-tps68470-latitude5290
SRC=/usr/src/$MODULE-0.1
PIPEWIRE_VERSION=1.6.2-1ubuntu1.3
CAMVERSION=0.7.0-1ubuntu2
fail(){ echo "ERROR: $*" >&2; exit 1; }
version(){ dpkg-query -W -f='${Version}' "$1"; }
hash(){ sha256sum "$1" | cut -d ' ' -f1; }
user_only(){ [[ $EUID != 0 ]] || fail 'Run as desktop user, not root'; }
hardware(){ [[ $(cat /sys/class/dmi/id/sys_vendor) == 'Dell Inc.' && $(cat /sys/class/dmi/id/product_name) == 'Latitude 5290 2-in-1' ]] || fail 'Unsupported hardware'; }
platform(){ hardware; . /etc/os-release; [[ $ID == ubuntu && $VERSION_ID == 26.04 && $(dpkg --print-architecture) == amd64 ]] || fail 'Requires Ubuntu 26.04 amd64'; }
versions(){ for p in pipewire libspa-0.2-libcamera libspa-0.2-modules; do [[ $(version "$p") == "$PIPEWIRE_VERSION" ]] || fail "Unsupported $p version"; done; [[ $(version libcamera0.7) == "$CAMVERSION" ]] || fail 'Unsupported libcamera version'; }
secureboot(){ command -v mokutil >/dev/null || fail 'Install mokutil and check Secure Boot'; [[ $(mokutil --sb-state 2>/dev/null) == 'SecureBoot disabled' ]] || fail 'Secure Boot enabled or unknown; signing not validated. Do not disable it automatically.'; }
confirm(){ read -r -p "$1 Type yes: " answer; [[ $answer == yes ]] || fail 'Cancelled'; }
workspace(){ WORK=$(mktemp -d); trap 'rm -rf -- "$WORK"' EXIT; }
pristine(){ mkdir -p "$WORK/vendor"; (cd "$WORK/vendor"; apt-get download "libspa-0.2-libcamera:amd64=$PIPEWIRE_VERSION"; dpkg-deb -x ./*.deb extracted); ORIGINAL=$WORK/vendor/extracted$PLUGIN; [[ -f $ORIGINAL ]] || fail 'Vendor plugin missing'; }
check_sources(){ apt-cache showsrc pipewire 2>/dev/null | grep -Fx "Version: $PIPEWIRE_VERSION" >/dev/null || fail 'Exact source unavailable; enable official deb-src and apt update'; }
check_build_tools(){ for p in meson ninja pkg-config patch cc c++; do command -v "$p" >/dev/null || fail "Missing $p; see docs/installation.md"; done; for p in libcamera dbus-1 glib-2.0; do pkg-config --exists "$p" || fail "Missing development dependency $p"; done; [[ $(version libcamera-dev) == "$CAMVERSION" ]] || fail 'libcamera-dev version mismatch'; }
build(){ check_sources; check_build_tools; (cd "$WORK"; apt-get source "pipewire=$PIPEWIRE_VERSION"; cd pipewire-1.6.2; patch --batch --forward --fuzz=0 -p1 < "$ROOT/patches/pipewire-1.6.2-v2.patch"; meson setup build-camera --wrap-mode=nodownload -Dsession-managers= --buildtype=release -Dauto_features=disabled -Dlibcamera=enabled; ninja -C build-camera spa/plugins/libcamera/libspa-libcamera.so); BINARY=$WORK/pipewire-1.6.2/build-camera/spa/plugins/libcamera/libspa-libcamera.so; ldd -r "$BINARY" > "$WORK/link.log" 2>&1; if grep -E 'not found|undefined symbol' "$WORK/link.log"; then fail 'Link validation failed'; fi; }
record(){ printf '%s\n' "$2" | sudo tee "$STATE/$1" >/dev/null; }
replace_plugin(){ local tmp; tmp=$(sudo mktemp "${PLUGIN}.latitude.XXXXXX"); sudo install -o root -g root -m 0644 "$1" "$tmp" && sudo mv -T "$tmp" "$PLUGIN"; }
managed(){ sudo test -f "$STATE/version" && sudo test -f "$STATE/original.so" && sudo test -f "$STATE/patched.sha256" || fail 'No complete managed backup; see recovery guide'; }
