#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -u
[[ ${1:-} == --accept-crash-risk ]] || { echo 'May trigger libcamera aborts or leave camera busy. Close camera apps. Use --accept-crash-risk to proceed.'; exit 1; }
command -v gst-launch-1.0 >/dev/null || exit 1
out=$(mktemp -d); echo "Logs: $out"
for r in 160x120 240x160 320x240 400x240 480x320 640x360 640x480 720x480 768x480 854x480 720x576 800x600 960x540 1024x576 960x640 1024x600 1280x720; do
    timeout -k 3s 10s gst-launch-1.0 -v libcamerasrc ! "video/x-raw,width=${r%x*},height=${r#*x}" ! fakesink num-buffers=30 > "$out/$r.log" 2>&1
    rc=$?; printf '%s exit=%s\n' "$r" "$rc"; grep -m1 'framerate=(fraction)' "$out/$r.log" || true
    sleep 2
done
