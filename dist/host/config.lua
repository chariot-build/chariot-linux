local function host_package(package)
    require(string.gsub("dist.host.${pkg}.${pkg}", "${pkg}", package))
end

host_package("xorriso")
host_package("limine")
