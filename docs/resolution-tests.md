# Direct libcamera capture tests

Ubuntu libcamera 0.7.0, NV12, 30 buffers per test, no explicit FPS constraint.

| Result | Resolutions |
|---|---|
| Pass, 30 FPS negotiated | 320x240, 640x480, 960x540, 1024x576, 960x640, 1024x600 |
| Pass, 29 FPS negotiated | 1280x720 |
| SIGABRT, std::clamp<float> invalid range | 160x120, 240x160, 400x240, 640x360, 720x480, 768x480, 854x480 |
| Internal stream error | 480x320, 720x576, 800x600 |

Standalone reproducer (may abort and generate a core dump; close camera apps first):

    timeout -k 3s 10s gst-launch-1.0 -v libcamerasrc ! video/x-raw,width=640,height=360 ! fakesink num-buffers=30

Suspected location: src/libcamera/pipeline/ipu3/imgu.cpp calculateBDSHeight, unsigned subtraction for minIFHeight. No debugger backtrace confirms this yet. A separate streamOff buffer-cache assertion was also observed. The whitelist is not a libcamera fix.
