local helpers <const> = require("dist.target.helpers")
local COREUTILS_VERSION <const> = "9.13"

Package {
    name = "coreutils",
    version = COREUTILS_VERSION,
    revision = 1,
    source = Source {
        name = "coreutils",
        Archive (
            string.gsub("https://mirrors.ocf.berkeley.edu/gnu/coreutils/coreutils-${version}.tar.xz", "${version}", COREUTILS_VERSION),
            "10eecd69e248a3c78c8103acbedb28eaa40e8d411f0f2bc779ba1c016daa78f9"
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
        "${SOURCE_DIR}"/configure                                     \
        CC="clang --target=${TARGET_TRIPLE} --sysroot=${SYSROOT_DIR}" \
        --host="${TARGET_TRIPLE}"                                     \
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
