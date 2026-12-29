local helpers <const> = require("dist.target.helpers")
local BASH_VERSION <const> = "5.3"

Package {
    name = "bash",
    version = BASH_VERSION,
    revision = 1,
    source = Source {
        name = "bash",
        Archive (
            string.gsub("https://mirrors.ocf.berkeley.edu/gnu/bash/bash-${version}.tar.gz", "${version}", BASH_VERSION),
            "0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba"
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
        "${SOURCE_DIR}"/configure                                         \
            CC="clang --target=${TARGET_TRIPLE} --sysroot=${SYSROOT_DIR}" \
            CC_FOR_BUILD="clang -std=gnu89"                               \
            --host="${TARGET_TRIPLE}"                                     \
            --prefix="${PREFIX}"                                          \
            --without-bash-malloc                                         \
            bash_cv_termcap_lib=gnutermcap
    ]],
    build = [[
        make -j"${PARALLELISM}"
    ]],
    install = [[
        make DESTDIR="${INSTALL_DIR}" install
        mkdir -p ${INSTALL_DIR}/bin
        ln -sr ${INSTALL_DIR}/usr/bin/bash ${INSTALL_DIR}/bin/sh
        find "${INSTALL_DIR}" -type f ! -name '*.o' ! -name '*.a' -exec strip {} + || true
    ]]
}
