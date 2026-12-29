local LINUX_SERIES <const> = "v7.x"
local LINUX_VERSION <const> = "7.4"

local pkg = Package {
    name = "linux",
    version = LINUX_VERSION,
    revision = 1,
    source = Source {
        name = "linux",
        Archive (
            "https://cdn.kernel.org/pub/linux/kernel/" .. LINUX_SERIES .. "/linux-" .. LINUX_VERSION .. ".tar.xz",
            "59e4a4492710120c2bbbb4308a230137d40e5c3addfda656ef443153f02c5db6"
        )
    },
    env = {
        ARCH = chariot.target_arch
    },
    dependencies = {
        "base-devel", "bc", "rsync",
    },
    configure = [[
        make -C "${SOURCE_DIR}" O="${BUILD_DIR}" defconfig
        "${SOURCE_DIR}/scripts/config" --file "${BUILD_DIR}/.config" --set-str CONFIG_LOCALVERSION "-chariot"
        "${SOURCE_DIR}/scripts/config" --file "${BUILD_DIR}/.config" \
            --enable CONFIG_FB                                       \
            --enable CONFIG_DRM_EFIDRM                               \
            --enable CONFIG_DRM_VESADRM                              \
            --enable CONFIG_DRM_SIMPLEDRM                            \
            --enable CONFIG_DRM_BOCHS                                \
            --enable CONFIG_DRM_FBDEV_EMULATION                      \
            --enable CONFIG_FRAMEBUFFER_CONSOLE
        make -C "${SOURCE_DIR}" O="${BUILD_DIR}" olddefconfig
    ]],
    build = [[
        make -C "${SOURCE_DIR}" O="${BUILD_DIR}" -j${PARALLELISM}
    ]],
    install = [[
        mkdir -p "${INSTALL_DIR}/boot"
        IMAGE_PATH=$(make -s -C "${SOURCE_DIR}" O="${BUILD_DIR}" image_name)
        cp "${BUILD_DIR}/${IMAGE_PATH}" "${INSTALL_DIR}/boot/vmlinuz"
        cp "${BUILD_DIR}/System.map" "${INSTALL_DIR}/boot/System.map"

        make -C "${SOURCE_DIR}" O="${BUILD_DIR}" INSTALL_MOD_PATH="${INSTALL_DIR}" INSTALL_MOD_STRIP=1 modules_install
        make -C "${SOURCE_DIR}" O="${BUILD_DIR}" INSTALL_HDR_PATH="${INSTALL_DIR}/usr" headers_install
    ]],
}

return pkg
