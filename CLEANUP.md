# Cleanup review: what is not for MT6835 / vegas26

Rule: keep everything generic to MT6835 in `mt6835-common` (other MT6835 phones can build on it); remove only
what belongs to other SoCs or is clearly dead. Checked on 2026-11-23.

## Other SoCs

Searched both trees for other MediaTek, Qualcomm, Exynos and Tensor platform names. None found. The remaining
`mt6xxx` names are companion chips of the MT6835 platform itself, so they stay:

| Name | What | Where |
|---|---|---|
| MT6377 | audio codec | `configs/audio/audio_device.xml`, `init.mt6835.rc`, genfs |
| MT6375 | charger / PMIC | genfs (`mt6835-common`, `vegas26`) |
| MT6685 | RTC (SPMI) | `vegas26` genfs wakeup labels |
| MT6338 | AUXADC | `vegas26` genfs wakeup labels |
| MT6631 | Wi-Fi / Bluetooth combo | `vendor.prop`, `BoardConfig.mk`, blob list |

## Dead files

Every file under `configs/`, `init/` and `overlay/` is installed: the audio, media and Wi-Fi configs are
copied as whole directories by `find-copy-subdir-files` in `mt6835.mk`; the init scripts and overlays are
referenced from `mt6835.mk`, `device.mk` or `Android.bp`. Nothing removed.

## Other devices: kept

| Item | Why kept |
|---|---|
| `mt6835-common/README.md`, blob list comments mentioning moto g power 2025 (`vegas`) | `vegas` is an MT6835 phone that shares this common tree upstream |
| `mt6835-common/patches/ImsService`, `patches/GbaService` | used by `vegas`; `vegas26` carries its own ImsService rebase and overrides the fixup |
| `lineage.dependencies` (both trees) | read by PixelOS roomservice (`breakfast`), which comes from LineageOS |

## Removed relative to `main` (the plain AOSP layer, provided by PixelOS itself)

| Item | Reason |
|---|---|
| `mt6835-common/compat/` (libbase, libprocessgroup shims) | PixelOS has them in `hardware/lineage/compat`; duplicate module names |
| `mt6835-common/sensors/subhal-1.0` | in `hardware/lineage/interfaces` on PixelOS |
| `mt6835-common/sepolicy/libperfmgr` | included from `device/lineage/sepolicy` on PixelOS |
| `NcmTetheringOverlayMT6835` | PixelOS ships `NcmTetheringOverlay` from `vendor/lineage` |
| `aosp_vegas26.mk`, AOSP `apply.sh`, `gen-compat.py`, AOSP manifest, AOSP patches | AOSP-only; see branch `main` |

Restored from upstream for PixelOS: `LineageApertureOverlayMT6835`, the `vendor.lineage.touch` HAL and its
sepolicy, `custom_vegas26.mk`.
