Package {
    name = "basefs",
    version = "0.0.1",
    revision = 1,
    source = Source { name = "basefs", Local("dist/sources/basefs") },
    install = [[
        cp -a ${SOURCE_DIR}/. ${INSTALL_DIR}
        chmod +x ${INSTALL_DIR}/bin/init
    ]],
}
