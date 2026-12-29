local helpers <const> = require("dist.target.helpers")
local SHADOW_VERSION <const> = "4.21.1"

Package {
    name = "shadow",
    version = SHADOW_VERSION,
    revision = 1,
    source = Source {
        name = "shadow",
        Archive (
            string.gsub("https://github.com/shadow-maint/shadow/releases/download/${version}/shadow-${version}.tar.xz", "${version}", SHADOW_VERSION),
            "152995040083fff50aab77be76e674efe1dab32958e03deb37f8cbd06efb0e5a"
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
        --sysconfdir=/etc                                                                              \
        --disable-logind                                                                               \
        --without-libbsd
    ]],
    build = [[
        make -j"${PARALLELISM}"
    ]],
    install = [[
        make DESTDIR="${INSTALL_DIR}" install
        echo 'MAIL_CHECK_ENAB no' >> "${INSTALL_DIR}/etc/login.defs"
        find "${INSTALL_DIR}" -type f ! -name '*.o' ! -name '*.a' -exec strip {} + || true
    ]]
}
