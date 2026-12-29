local function target_package(package)
    require(string.gsub("dist.target.${pkg}.${pkg}", "${pkg}", package))
end

target_package("linux")
target_package("musl")
target_package("bash")
target_package("coreutils")
target_package("util-linux")
target_package("basefs")
target_package("shadow")
target_package("fastfetch")
target_package("ncurses")
target_package("nano")
