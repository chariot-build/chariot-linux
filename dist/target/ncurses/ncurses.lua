local helpers <const> = require("dist.target.helpers")
local NCURSES_VERSION <const> = "6.6"

local pkg = Package {
    name = "ncurses",
    version = NCURSES_VERSION,
    revision = 1,
    source = Source {
        name = "ncurses",
        Archive (
            string.gsub("https://mirrors.ocf.berkeley.edu/gnu/ncurses/ncurses-${version}.tar.gz", "${version}", NCURSES_VERSION),
            "355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11"
        )
    },
    env = {
        TARGET_TRIPLE = helpers.targetTriple[chariot.target_arch]
    },
    dependencies = {
        "base-devel", "clang", "lld", "llvm", "compiler-rt",
        helpers.require_target("musl")
    },
    configure = [[
        "${SOURCE_DIR}"/configure                                                                       \
        CC="clang --target=${TARGET_TRIPLE} --sysroot=${SYSROOT_DIR} -fuse-ld=lld --rtlib=compiler-rt"  \
        --host="${TARGET_TRIPLE}"                                                                       \
        --prefix="${PREFIX}"                                                                            \
        --with-build-cc=clang                                                                           \
        --with-shared                                                                                   \
        --without-cxx-binding                                                                           \
        --enable-pc-files                                                                               \
        --with-pkg-config-libdir="${PREFIX}/lib/pkgconfig"
    ]],
    build = [[
        make -j"${PARALLELISM}"
    ]],
    install = [[
        make DESTDIR="${INSTALL_DIR}" install
        find "${INSTALL_DIR}" -type f ! -name '*.o' ! -name '*.a' -exec strip {} + || true
    ]]
}

return pkg
