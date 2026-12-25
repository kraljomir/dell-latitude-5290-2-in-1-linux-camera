# Source provenance

## Kernel components

Immediate source repository:

https://github.com/jelsco/latitude-5290-camera

Source commit:

d75d9453e7cfb35e0c47dfa0c03f3c5ef739111d

Source directory:

kernel/int3472_tps68470/

The original project distributes its kernel sources
and userspace tools under GPL-2.0.

A direct comparison performed on 2026-12-25 confirmed
that the following files are identical to the original
local repository checkout:

- common.h
- tps68470.h
- tps68470_board_data.c
- Makefile
- dkms.conf

The only difference in tps68470.c is the addition of:

    MODULE_IMPORT_NS("INTEL_INT3472");

This modification was made on 2026-12-04 for Linux 7.0
kernel namespace compatibility.

Original SPDX identifiers, author information and
copyright notices are preserved.

The Dell Latitude 5290 DMI entry and reuse of the
Dell Latitude 7212 board data originate from jelsco's
project and are not original contributions of this
repository.

The precise mainline Linux revision used by the
original project has not been independently established.

## PipeWire components

The PipeWire patch targets the Ubuntu source package:

    pipewire 1.6.2-1ubuntu1.3

Modified upstream file:

    spa/plugins/libcamera/libcamera-source.cpp

The original MIT license and copyright notices
are retained in LICENSES/MIT.txt.

The modifications add frame-rate metadata and restrict
advertised resolutions to formats verified on the
reference Dell Latitude 5290.

## Distribution

No precompiled kernel modules or shared libraries
are distributed.

Original source licenses remain applicable.

Automated compilation has been verified on the reference
laptop. Clean automated installation and complete
rollback remain untested.

See README.md for credits and experimental risk warnings.
