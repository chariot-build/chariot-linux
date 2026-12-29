local helpers <const> = require("dist.target.helpers")
local NANO_VERSION <const> = "9.4"

Package {
    name = "nano",
    version = NANO_VERSION,
    revision = 1,
    source = Source {
        name = "nano",
        Archive (
            string.gsub("https://mirrors.ocf.berkeley.edu/gnu/nano/nano-${version}.tar.xz", "${version}", NANO_VERSION),
            "f3b688f50d7458cd6cfcea1200a8dad7405fe92da7036200eb7ecf42480c99be"
        )
    },
    env = {
        TARGET_TRIPLE = helpers.targetTriple[chariot.target_arch]
    },
    dependencies = {
        "base-devel", "clang", "lld", "llvm", "compiler-rt",
        helpers.require_target("ncurses"),
        helpers.require_target("linux"),
        helpers.require_target("musl")
    },
    configure = [[
        "${SOURCE_DIR}"/configure                                                                       \
        CC="clang --target=${TARGET_TRIPLE} --sysroot=${SYSROOT_DIR} -fuse-ld=lld --rtlib=compiler-rt"  \
        PKG_CONFIG_LIBDIR="${SYSROOT_DIR}/usr/lib/pkgconfig"                                            \
        PKG_CONFIG_SYSROOT_DIR="${SYSROOT_DIR}"                                                         \
        --host="${TARGET_TRIPLE}"                                                                       \
        --prefix="${PREFIX}"
    ]],
    build = [[
        make -j"${PARALLELISM}"
    ]],
    install = [[
        make DESTDIR="${INSTALL_DIR}" install
        find "${INSTALL_DIR}" -type f ! -name '*.o' ! -name '*.a' -exec strip {} + || true
    ]]
}
