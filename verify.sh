#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
source "$(dirname -- "$0")/scripts/common.sh"
user_only; platform; versions
printf 'Kernel: '; uname -r
dkms status -m "$MODULE" -v 0.1
printf 'Plugin SHA256: '; hash "$PLUGIN"
if sudo -n test -f "$STATE/patched.sha256" 2>/dev/null; then
    [[ $(hash "$PLUGIN") == $(sudo -n cat "$STATE/patched.sha256") ]] || fail 'Managed plugin checksum mismatch'
    echo 'Managed plugin checksum matches'
else echo 'Managed checksum not accessible (manual install or sudo authentication required)'; fi
cam -l
wpctl status
echo 'Enumeration is not proof of live capture; test a browser preview.'
