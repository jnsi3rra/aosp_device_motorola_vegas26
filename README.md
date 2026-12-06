# PixelOS 17 device tree for moto g power 2026 (vegas26)

Branch `pixelos`: PixelOS 17 (`seventeen`) device configuration for the Motorola moto g power - 2026 (XT2617V,
`vegas26`, MediaTek MT6835 / Dimensity 6300), product `custom_vegas26`. The plain AOSP 17 build
(`aosp_vegas26`) is on branch `main`.

Status: experimental. Checked on one phone: Android 17 boots after a data wipe, LTE on both SIMs, VoLTE calls,
Wi-Fi, camera, double tap to wake, chop-chop flashlight. SystemUI shade blur is off by default (too slow on the
Mali-G57 MC2: `persist.sysui.disableBlur=true` in `mt6835-common/product.prop`). Other hardware is not yet checked on 17. Video calling (ViLTE) is off until there is an Android 17
MediaTek VT stack; VoWiFi does not work yet. There are no OTA updates: you update by flashing images.

## Contents

| Path | What |
|---|---|
| `device/motorola/vegas26`, `device/motorola/mt6835-common` | Device trees (copied into the PixelOS tree) |
| `patches/platform/frameworks_base` | SystemUI DozeSensors: wake on the non-one-shot Motorola double-tap sensor (DT2W) |
| `patches/platform/system_core` | task_profiles: SurfaceFlinger main and RenderEngine threads on all cores |
| `patches/platform/vendor_lineage` | release config `cp2a`: new SystemUI shade (scene container, new QS tiles, Compose media), lockscreen blur kept off |
| `device/motorola/vegas26/VegasActions` | chop-chop gesture (vendor ChopChop sensor) toggles the flashlight |
| `device/motorola/vegas26/seccomp` | MediaTek Codec2 HAL seccomp policy extended for Android 17 bionic (the stock one kills the HAL after a wipe: no codecs, no camera) |
| `patches/debug/packages_modules_adb` | adbd honours `ro.adb.secure` (debug builds only, `--debug`) |
| `local_manifests/vegas26-pixelos17.xml` | kernel, vendor and HAL repositories pinned to exact revisions |
| `scripts/apply-pixelos.sh` | Copies the device trees, applies the patches, overlays the vendor delta |
| `CLEANUP.md` | What was checked for other SoCs and devices, and what was kept |

No proprietary files are in this repository. Default: jimmielin's public vendor trees (pinned in the local
manifest) plus our Android 17 delta,
[proprietary_vendor_motorola_vegas26-extra](https://github.com/jnsi3rra/proprietary_vendor_motorola_vegas26-extra).
Alternative: extract everything from the stock firmware of your own phone.

## Build

PixelOS manifest revision used: `29f6010bcd2bd4742502ea7ccee763c64f02a3c1` (branch `seventeen`).

```bash
mkdir pixelos17 && cd pixelos17
repo init -u https://github.com/PixelOS-AOSP/android_manifest.git -b seventeen --depth=1
mkdir -p .repo/local_manifests
cp /path/to/aosp_device_motorola_vegas26/local_manifests/vegas26-pixelos17.xml .repo/local_manifests/
repo sync -c -j8 --no-tags

# Keep the -extra repo OUTSIDE the source tree.
git clone https://github.com/jnsi3rra/proprietary_vendor_motorola_vegas26-extra ../vegas26-extra
/path/to/aosp_device_motorola_vegas26/scripts/apply-pixelos.sh "$PWD" ../vegas26-extra

source build/envsetup.sh
lunch custom_vegas26-cp2a-userdebug
m bacon superimage
```

Required before `m`: this tree sets `PRODUCT_COMPRESSED_APEX := false` (`device/motorola/vegas26/device.mk`),
but PixelOS ships `vendor/pixel/gms/common/proprietary/system/apex/com.google.android.extservices.apex` as a
compressed APEX under a `.apex` name. Left as is, it never activates on a fresh `/data` and system_server dies
with "Required services extension package is missing" (boot hangs on the logo after a wipe). Decompress it in
place first (after `lunch`):

```bash
m deapexer
F=vendor/pixel/gms/common/proprietary/system/apex/com.google.android.extservices.apex
mv $F /tmp/extservices.capex
out/host/linux-x86/bin/deapexer decompress --input /tmp/extservices.capex --output $F
```

Alternative, blobs from your own firmware (vendor `W1WEOS36.48-22-3-3-4-3`): remove the two `vendor/motorola`
projects from the local manifest, run `apply-pixelos.sh "$PWD"` without the -extra path, then
`device/motorola/vegas26/extract-files.py /path/to/stock-dump`.

Release builds: sign with your own keys (jimmielin's notes: the Trustonic TEE was only tested with
release-keys builds). Never ship an adb key or `ro.adb.secure=0`.

## Flash (slot A only)

Read `device/motorola/vegas26/MAINTAINERS.md` (hard rules) first. Use `device/motorola/vegas26/tools/flash-vegas26.sh`
from `out/target/product/vegas26`, phone in bootloader fastboot mode. It flashes vbmeta first, then
boot, init_boot, vendor_boot and dtbo to slot A, then the logical partitions from fastbootd. It never touches
firmware partitions, never switches slots and never wipes data: format data yourself (`fastboot -w`) when
coming from stock or another ROM.

Never flash or erase the bootloader chain or firmware partitions (`preloader*`, `lk*`, `tee*`, `gz*`, `sspm*`,
`scp*`, `vcp*`, `spmfw*`, `mcupm*`, `dpm*`, `pi_img*`, `md1img*`, `connsys_*`, `seccfg`, `proinfo`, `nvram`,
`nvdata`, `nvcfg`, `persist`, `protect*`, `efuse*`, `utags*`). Never relock the bootloader with this build.

See `NOTICE.md` for authorship and licenses.
