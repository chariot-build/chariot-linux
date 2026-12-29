#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname -- "$0")"

ARCH="${ARCH:-x86_64}"

PACKAGES_DIR="$(realpath ./host-packages)"
CHARIOT_DIR="$(realpath ../chariot/)"
CHARIOT="${CHARIOT_DIR}/chariot-linux-x86_64"

PROJECT_DIR="$(realpath ../)"
INITRAMFS_DIR="$(realpath ./initramfs/)"
ISO_DIR="$(realpath ./iso/)"

PACKAGES=(
    linux
    basefs
    musl
    bash
    coreutils
    util-linux
    shadow
    fastfetch
    ncurses
    nano
)

cd "${PROJECT_DIR}"
mkdir -p "${INITRAMFS_DIR}"
${CHARIOT} install --arch "${ARCH}" --allow-new-profiles --force "${PACKAGES[@]}" "${INITRAMFS_DIR}"

cd "${INITRAMFS_DIR}"
find . -print0 | cpio --null -ov --format=newc | zstd -19 -f -o "${ISO_DIR}/initramfs.zst"
cp "${INITRAMFS_DIR}/boot/vmlinuz" "${ISO_DIR}/vmlinuz"

mkdir -p "${ISO_DIR}/EFI/BOOT/"
cp "${PACKAGES_DIR}"/limine/usr/local/share/limine/BOOTX64.EFI        "${ISO_DIR}"/EFI/BOOT/
cp "${PACKAGES_DIR}"/limine/usr/local/share/limine/BOOTIA32.EFI       "${ISO_DIR}"/EFI/BOOT/
cp "${PACKAGES_DIR}"/limine/usr/local/share/limine/limine-uefi-cd.bin "${ISO_DIR}"
cp "${PACKAGES_DIR}"/limine/usr/local/share/limine/limine-bios-cd.bin "${ISO_DIR}"
cp "${PACKAGES_DIR}"/limine/usr/local/share/limine/limine-bios.sys    "${ISO_DIR}"

cd "${PROJECT_DIR}"
"${PACKAGES_DIR}/xorriso/usr/local/bin/xorriso" \
    -as mkisofs -V "Chariot Linux" -R -r -J     \
    --modification-date=2026010100000000        \
    --set_all_file_dates 2026010100000000       \
    -hfsplus -apm-block-size 2048               \
    -b limine-bios-cd.bin                       \
    -no-emul-boot                               \
    -boot-load-size 4                           \
    -boot-info-table                            \
    --efi-boot limine-uefi-cd.bin               \
    -efi-boot-part                              \
    --efi-boot-image                            \
    --protective-msdos-label                    \
    -o chariot-linux.iso                        \
    "${ISO_DIR}"
