#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
source "$(dirname -- "$0")/scripts/common.sh"
user_only; platform; versions; secureboot; managed
[[ $(sudo cat "$STATE/version") == "$PIPEWIRE_VERSION" ]] || fail 'New package version requires a reviewed patch and migration; no changes made'
[[ $(sudo cat "$STATE/stage") == installed ]] || fail 'Incomplete installation; recover first'
workspace; pristine
[[ $(sudo sha256sum "$STATE/original.so" | cut -d ' ' -f1) == "$(hash "$ORIGINAL")" ]] || fail 'Backup does not match vendor package'
actual=$(hash "$PLUGIN"); expected=$(sudo cat "$STATE/patched.sha256")
if [[ $actual == "$expected" ]]; then echo 'Patched plugin already installed'; exit 0; fi
[[ $actual == "$(hash "$ORIGINAL")" ]] || fail 'Unknown plugin contents'
confirm 'Rebuild and restore patch for the same supported package version?'
build; versions
[[ $(hash "$PLUGIN") == "$actual" ]] || fail 'Plugin changed during build'
record patched.sha256 "$(hash "$BINARY")"
replace_plugin "$BINARY"
echo 'Reapplied patch. Reboot before testing.'
