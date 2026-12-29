local helpers <const> = require("dist.target.helpers")
local UTIL_LINUX_VERSION <const> = "2.42.4"

Package {
    name = "util-linux",
    version = UTIL_LINUX_VERSION,
    revision = 1,
    source = Source {
        name = "util-linux",
        Archive (
            string.gsub("https://www.kernel.org/pub/linux/utils/util-linux/v2.42/util-linux-${version}.tar.xz", "${version}", UTIL_LINUX_VERSION),
            "fbd62a100ab7bb8746ba0661255c3c48185b1e9021507c624da01fbc696330ec"
        )
    },
    env = {
        TARGET_TRIPLE = helpers.targetTriple[chariot.target_arch]
    },
    dependencies = {
        "base-devel", "clang", "lld", "llvm", "compiler-rt",
        helpers.require_target("linux"),
        helpers.require_target("musl")
    },
    configure = [[
        "${SOURCE_DIR}"/configure                                                                      \
        CC="clang --target=${TARGET_TRIPLE} --sysroot=${SYSROOT_DIR} -fuse-ld=lld --rtlib=compiler-rt" \
        PKG_CONFIG_LIBDIR="${SYSROOT_DIR}/usr/lib/pkgconfig"                                           \
        PKG_CONFIG_SYSROOT_DIR="${SYSROOT_DIR}"                                                        \
        --host="${TARGET_TRIPLE}"                                                                      \
        --prefix="${PREFIX}"                                                                           \
        --disable-kill                                                                                 \
        --disable-makeinstall-chown                                                                    \
        --disable-makeinstall-setuid                                                                   \
        --without-python

        sed -i 's/need_relink=yes/need_relink=no/' libtool
    ]],
    build = [[
        make -j"${PARALLELISM}"
    ]],
    install = [[
        make DESTDIR="${INSTALL_DIR}" install
        find "${INSTALL_DIR}" -type f ! -name '*.o' ! -name '*.a' -exec strip {} + || true
    ]]
}
