# Validation record — 2026-12-25

One Dell Latitude 5290 2-in-1, board 0M27Y3, Ubuntu 26.04.1 amd64, Secure Boot disabled. Kernel 7.0.0-44 was used for original capture and browser tests; DKMS registration was observed on -48 and -56, with camera enumeration on -56. Live capture on -56 is not established by these logs.

Corrected RC2 scripts (the two build changes carried into RC3) passed Bash syntax, dry-run, build-only, verify and diagnose on the reference laptop. The build used Ubuntu PipeWire source 1.6.2-1ubuntu1.3, Meson 1.10.1, Ninja 1.13.2 and GCC 15.2.0. Disabling wrap downloads and session managers produced the same SHA-256 as the original installed plugin:

    2b501fb3ce0d953ed9d7c982d20a5b615d81ce711fa73b2f643ce1b7d150f309

This is repeatability in one environment, not a universal expected checksum. The reference installation was manual and is not managed by these scripts. Clean privileged installation, update and rollback have not been tested. No raw personal logs are included.
