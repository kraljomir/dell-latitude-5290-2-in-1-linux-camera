# Upgrade and recovery

Never hold security updates or copy an old compiled plugin over a different package version. RC3 supports only the exact Ubuntu PipeWire and libcamera versions listed in README. `update.sh` rebuilds a managed installation only if the vendor plugin has replaced the patch at the same package version. A newer package requires a reviewed patch and a new release.

Installer state lives in `/var/lib/latitude5290-camera` (root-only). The stage file records progress; original.so, original.sha256, patched.sha256 and version identify the backup. Keep this directory after any failure. No automatic rollback is attempted. If installation fails before backup is complete, inspect state and the DKMS registration before doing anything else. Never remove state blindly.

`./uninstall.sh --kernel-only` removes the managed DKMS replacement independently of the plugin version. `./uninstall.sh --plugin-only` restores the verified backup only when its package version and current contents match. `./uninstall.sh` attempts both, kernel first. If the package version changed or contents are unknown, review `apt-get -s install --reinstall libspa-0.2-libcamera` and then reinstall the current vendor package if safe. Do not use the old backup. Undo manual GRUB and browser changes separately. Reboot; use recovery media or a known-good kernel if needed. The scripts retain state and build dependencies intentionally. After verifying both components are restored, archive the state directory outside its original location as root before reinstalling. Do not do this if any rollback step failed.

Manual installations (including the original development laptop) have no managed state. Use their original backups and manual recovery procedures instead. RC3 does not adopt them.
