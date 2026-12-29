local helpers <const> = require("dist.target.helpers")
local FASTFETCH_VERSION <const> = "2.73.1"

Package {
    name = "fastfetch",
    version = FASTFETCH_VERSION,
    revision = 1,
    source = Source {
        name = "fastfetch",
        Archive (
            string.gsub("https://github.com/fastfetch-cli/fastfetch/archive/refs/tags/${version}.tar.gz", "${version}", FASTFETCH_VERSION),
            "56c00419319b5d5ea33c927da7977c08fcbf52e4a330d83cbd146d653482d71e"
        )
    },
    env = {
        TARGET_TRIPLE = helpers.targetTriple[chariot.target_arch],
        ARCH = chariot.target_arch
    },
    dependencies = {
        "base-devel", "clang", "lld", "llvm", "compiler-rt", "cmake",
        helpers.require_target("linux"),
        helpers.require_target("musl")
    },
    configure = [[
        PKG_CONFIG_LIBDIR="${SYSROOT_DIR}/usr/lib/pkgconfig" \
        PKG_CONFIG_SYSROOT_DIR="${SYSROOT_DIR}"              \
        cmake -S "${SOURCE_DIR}" -B .                        \
            -DCMAKE_BUILD_TYPE=Release                       \
            -DCMAKE_INSTALL_PREFIX="${PREFIX}"               \
            -DCMAKE_SYSTEM_PROCESSOR="${ARCH}"               \
            -DCMAKE_C_COMPILER=clang                         \
            -DCMAKE_C_COMPILER_TARGET="${TARGET_TRIPLE}"     \
            -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY         \
            -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY         \
            -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY         \
            -DCMAKE_SYSROOT="${SYSROOT_DIR}"                 \
            -DIS_MUSL=ON
    ]],
    build = [[
        cmake --build . -j"${PARALLELISM}"
    ]],
    install = [[
        DESTDIR="${INSTALL_DIR}" cmake --install .
        find "${INSTALL_DIR}" -type f ! -name '*.o' ! -name '*.a' -exec strip {} + || true
    ]]
}
