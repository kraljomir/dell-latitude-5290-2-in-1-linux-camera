#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
uname -r
for f in sys_vendor product_name; do cat "/sys/class/dmi/id/$f"; done
dkms status
dpkg-query -W pipewire libspa-0.2-libcamera libcamera0.7 wireplumber
sha256sum /usr/lib/x86_64-linux-gnu/spa-0.2/libcamera/libspa-libcamera.so
cam -l
wpctl status
echo 'Review output for personal identifiers before sharing.'
