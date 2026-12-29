local helpers <const> = require("dist.target.helpers")
local MUSL_VERSION <const> = "1.2.6"

local pkg = Package {
    name = "musl",
    version = MUSL_VERSION,
    revision = 1,
    source = Source {
        name = "musl",
        Archive (
            string.gsub("https://musl.libc.org/releases/musl-${version}.tar.gz", "${version}", MUSL_VERSION),
            "d585fd3b613c66151fc3249e8ed44f77020cb5e6c1e635a616d3f9f82460512a"
        )
    },
    env = {
        TARGET_TRIPLE = helpers.targetTriple[chariot.target_arch]
    },
    dependencies = {
        "base-devel", "clang", "lld", "llvm"
    },
    configure = [[
        "${SOURCE_DIR}"/configure --target=${TARGET_TRIPLE} --prefix="${PREFIX}" CC="clang --target=${TARGET_TRIPLE}" AR=llvm-ar RANLIB=llvm-ranlib LDFLAGS="-fuse-ld=lld"
    ]],
    build = [[
        make -j"${PARALLELISM}"
    ]],
    install = [[
        DESTDIR="${INSTALL_DIR}" make install
        find "${INSTALL_DIR}" -type f ! -name '*.o' ! -name '*.a' -exec strip {} + || true
    ]]
}

return pkg
