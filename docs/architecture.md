# Architecture

OV5670 -> TPS68470 board data / Intel IPU3 kernel drivers -> libcamera -> patched PipeWire SPA plugin -> WirePlumber / XDG camera portal -> WebRTC browser / Teams PWA.

The DKMS replacement adds the Dell DMI entry and namespace compatibility. The PipeWire patch advertises seven tested resolutions and fixed 29/30 FPS metadata. Neither changes libcamera itself. No virtual camera or persistent GStreamer process is needed.
