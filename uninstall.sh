#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
source "$(dirname -- "$0")/scripts/common.sh"
user_only; hardware
case ${1:-} in ''|--kernel-only|--plugin-only) ;; *) fail 'Usage: uninstall.sh [--kernel-only|--plugin-only]' ;; esac
sudo test -d "$STATE" || fail 'No managed installation state; do not use on manual installations'
confirm 'Restore managed camera components? Have recovery access ready.'
if [[ ${1:-} != --plugin-only ]]; then
    if [[ -n $(dkms status -m "$MODULE" -v 0.1) ]]; then sudo dkms remove -m "$MODULE" -v 0.1 --all; fi
    sudo rm -rf -- "$SRC"
    record kernel-removed yes
fi
if [[ ${1:-} != --kernel-only ]]; then
    managed
    v=$(sudo cat "$STATE/version")
    [[ $(version libspa-0.2-libcamera) == "$v" ]] || fail 'Plugin package changed. Restore current vendor package via apt reinstall; see recovery guide. Kernel rollback can run independently.'
    original=$(sudo sha256sum "$STATE/original.so" | cut -d ' ' -f1)
    [[ $original == $(sudo cat "$STATE/original.sha256") ]] || fail 'Backup checksum mismatch'
    actual=$(hash "$PLUGIN")
    [[ $actual == "$original" || $actual == $(sudo cat "$STATE/patched.sha256") ]] || fail 'Unknown plugin contents; manual review required'
    if [[ $actual != "$original" ]]; then replace_plugin "$STATE/original.so"; fi
    record plugin-restored yes
fi
if sudo test -f "$STATE/kernel-removed" && sudo test -f "$STATE/plugin-restored"; then
    echo "Rollback complete; backup retained at $STATE. See recovery guide before reinstalling."
else echo 'Partial rollback complete; state retained.'; fi
echo 'Undo manual GRUB/browser changes separately and reboot.'
