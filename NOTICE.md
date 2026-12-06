# Authorship and licenses

All code here is Apache License 2.0 (see `LICENSE`), as are the upstream sources it is derived from. The
original copyright headers and SPDX tags in each file are kept.

## Upstream

| Part | Origin | Revision |
|---|---|---|
| `device/motorola/vegas26` | [jimmielin/android_device_motorola_vegas26](https://github.com/jimmielin/android_device_motorola_vegas26) (LineageOS 23.2 tree, forked from `device/motorola/vegas`) | `2f272f6001fe50e41449dba42c88d4f8f7d6c793` |
| `device/motorola/mt6835-common` | [jimmielin/android_device_motorola_mt6835-common](https://github.com/jimmielin/android_device_motorola_mt6835-common) | `7165604e8239615da71cb0133c5e71f84738b2cf` |
| `patches/debug/packages_modules_adb` | Christopher A. Williamson (author line in the patch) | as in the patch |
| `patches/platform/*` | ours, applied to PixelOS-AOSP `frameworks/base` and `system/core` (branch `seventeen`) | as in the patch |

## Ours

On top of the upstream revisions above:
- the Android 17 fixes in both device trees;
- the PixelOS 17 product `custom_vegas26` and the first-boot fixes (thermal, IMS, DT2W, sepolicy, APEX);
- `patches/platform`, `scripts/`, `local_manifests/` and this documentation.

The Motorola and MediaTek proprietary files the build needs are not part of this repository and are not
covered by its license.

## No warranty

Provided "as is", without warranty of any kind (see `LICENSE`). Not affiliated with or endorsed by
Motorola, MediaTek, Google, LineageOS or the PixelOS project.

## Trademarks

Motorola, moto and the M logo are trademarks of Motorola Trademark Holdings, LLC. Android, Google and Pixel
are trademarks of Google LLC. MediaTek is a trademark of MediaTek Inc. Names are used only to identify the
software and the device.

## Removal requests

If you hold rights in any file published here and want it removed, open an issue in this repository; it
will be taken down promptly.
