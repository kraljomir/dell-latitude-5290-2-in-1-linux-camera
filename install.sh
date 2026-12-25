#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
source "$(dirname -- "$0")/scripts/common.sh"
user_only
case ${1:-} in ''|--dry-run|--build-only) ;; *) fail 'Usage: install.sh [--dry-run|--build-only]' ;; esac
platform; versions; secureboot; check_sources
if [[ ${1:-} == --dry-run ]]; then
    echo 'Hardware, OS, package versions, Secure Boot and source index: PASS'
    echo 'Existing installation indicators:'
    ls -ld "$STATE" "$SRC" 2>/dev/null || true
    command -v dkms >/dev/null && dkms status || true
    echo 'No changes made. Vendor binary comparison is performed during installation.'
    exit 0
fi
if [[ ${1:-} == --build-only ]]; then
    workspace; build
    echo "Build and link checks passed: $(hash "$BINARY") (temporary binary removed on exit)"
    exit 0
fi
[[ ! -e $STATE && ! -e $SRC ]] || fail 'Existing installation; refusing to overwrite'
if command -v dkms >/dev/null && [[ -n $(dkms status -m "$MODULE" -v 0.1) ]]; then fail 'Existing DKMS registration'; fi
case $(uname -r) in 7.0.0-44-generic|7.0.0-48-generic|7.0.0-56-generic) ;; *) fail 'Kernel not in tested DKMS baseline';; esac
confirm 'EXPERIMENTAL: kernel and system library replacement can cause boot or multimedia failures. Read docs/installation.md and prepare recovery media.'
workspace; pristine
[[ $(hash "$PLUGIN") == "$(hash "$ORIGINAL")" ]] || fail 'Installed plugin differs from vendor package; refusing to overwrite'
sudo apt-get install build-essential dkms "linux-headers-$(uname -r)" meson ninja-build pkg-config patch "libcamera-dev=$CAMVERSION" libdbus-1-dev libglib2.0-dev
versions; build
[[ $(hash "$PLUGIN") == "$(hash "$ORIGINAL")" ]] || fail 'Plugin changed during build'
sudo mkdir -m 0700 "$STATE"
trap 'echo "Installation interrupted. Retain $STATE and consult docs/upgrade-recovery.md; use uninstall.sh if backup is complete." >&2' ERR
sudo install -m 0600 "$ORIGINAL" "$STATE/original.so"
record version "$PIPEWIRE_VERSION"; record original.sha256 "$(hash "$ORIGINAL")"; record patched.sha256 "$(hash "$BINARY")"; record stage backup-ready
sudo mkdir "$SRC"
sudo install -m 0644 "$ROOT"/kernel/* "$SRC/"
record stage kernel-source-copied
sudo dkms add -m "$MODULE" -v 0.1
record stage dkms-added
sudo dkms install -m "$MODULE" -v 0.1 -k "$(uname -r)"
record stage dkms-installed
versions
[[ $(hash "$PLUGIN") == "$(hash "$ORIGINAL")" ]] || fail 'Plugin changed during installation'
replace_plugin "$BINARY"
record stage installed
 echo 'Installed. Review optional manual ACPI/browser steps and reboot.'
