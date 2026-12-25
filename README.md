# Dell Latitude 5290 2-in-1 Linux camera

Experimental release candidate v0.1.0-rc3. Native OV5670 / Intel IPU3 front camera support on Ubuntu 26.04.1 amd64. No virtual webcam required.

## Safety notice — read before running

**Experimental, potentially risky system modification.** This replaces a kernel driver and a package-managed multimedia library. Installation can cause boot failure, hardware conflicts, loss of camera/audio functionality or crashes. Back up your system, retain a known-good kernel and have recovery media available. Do not use on critical systems. No warranty. Clean installation and rollback have not been tested on real hardware. Secure Boot enabled or unknown is rejected; never disable Secure Boot merely to run this installer.

Start with `./install.sh --dry-run` (read-only checks) or `./install.sh --build-only` (downloads and builds in temporary storage, no privileged installation). Build-only requires dependencies already installed. `./update.sh` repairs only a managed installation on the exact supported package version; it deliberately refuses newer versions. `./verify.sh` checks registration and reports checksums. See docs/upgrade-recovery.md for recovery. Existing manual installations are not adopted. Do not run install/uninstall on the original working laptop.

## Evidence
Kernel 7.0.0-44: native capture, Firefox and Edge WebRTC, Teams device detection and reboot verified. DKMS installed on 7.0.0-48 and 7.0.0-56; camera enumeration verified on -56. Live Teams meeting and clean installer/rollback are not yet verified.

Tested package baseline: PipeWire and libspa-0.2-libcamera 1.6.2-1ubuntu1.3, libcamera0.7 0.7.0-1ubuntu2, WirePlumber 0.5.13-1ubuntu1.1.

## Installation (review candidate)
Read docs/installation.md first. The scripts are untested on a clean laptop. They intentionally require the exact tested hardware and package versions. Run as your desktop user, not root. Secure Boot may require DKMS key enrollment; do not disable it automatically.

    ./install.sh --dry-run
    ./install.sh --build-only

Only after reviewing the risks and preparing recovery media, the experimental installation command is `./install.sh`.

The script does not modify GRUB or browser launchers. See the manual steps in the installation guide. Reboot after installation. Run ./diagnose.sh to inspect the result.

## Rollback
    ./uninstall.sh

Revert any manually applied GRUB or browser changes separately. Installed build dependencies are retained intentionally. Do not use automatic package removal without reviewing the proposed changes.

## Limitations
The PipeWire patch applies to all libcamera devices on the machine, advertises fixed rates, and filters enumeration rather than enforcing all possible requests. It does not repair the underlying libcamera geometry or buffer-cache assertions. Rear camera untested. Missing sensor calibration may affect image quality. Package updates may replace the plugin; do not hold security updates. Never reuse a binary built for a different package version.

## Licensing

This project contains components under different licenses:

- Kernel sources and derived build files: GPL-2.0-only.
- Installation scripts and project documentation: GPL-2.0-only.
- PipeWire/libcamera patch: MIT.

Original copyright and attribution notices are preserved.
Full license texts are available in [LICENSES/](LICENSES/).

The immediate kernel source repository and commit have
been identified and verified against the local source files.
The precise original mainline Linux revision remains unknown.

See the [validation record](docs/validation.md) and
[source provenance](docs/provenance.md) for details.

## Credits and acknowledgements

This project builds upon the work of the
[latitude-5290-camera](https://github.com/jelsco/latitude-5290-camera)
project by **jelsco**.

Original source revision:
[`d75d9453e7cfb35e0c47dfa0c03f3c5ef739111d`](https://github.com/jelsco/latitude-5290-camera/commit/d75d9453e7cfb35e0c47dfa0c03f3c5ef739111d)

### Original contributors

- **jelsco** — Dell Latitude 5290 hardware enablement,
  TPS68470 DMI board-data adaptation, ACPI investigation
  and original DKMS integration.
- **Hans de Goede and Dan Scally** — upstream Intel camera
  infrastructure and TPS68470 driver development.
- **Red Hat** — contributions to the upstream kernel driver.
- **Collabora and Wim Taymans** — PipeWire development.
- **The libcamera community** — native Linux camera
  infrastructure.

### Contributions of this project

- Linux 7.0 kernel namespace compatibility.
- Ubuntu 26.04 LTS desktop integration.
- PipeWire/libcamera frame-rate metadata correction.
- Investigation of resolution-dependent IPU3 crashes.
- Tested camera resolution whitelist.
- Native WebRTC integration with Firefox and Microsoft Edge.
- Microsoft Teams PWA camera integration.
- Repeatable PipeWire plugin compilation.
- Hardware-aware installation, verification, diagnostics
  and experimental recovery tooling.

Development, troubleshooting and testing were performed
collaboratively by **Dragan and OpenAI ChatGPT**.

The original hardware-enablement work belongs to its
respective contributors. This project extends that work
to native desktop camera and video-conferencing integration.

This is an independent community project and is not
affiliated with or endorsed by the original authors,
Dell, Canonical, PipeWire, libcamera or Microsoft.
