local function require_host(package)
    local v = require(string.gsub("dist.host.${pkg}.${pkg}", "${pkg}", package))
    return v
end

local function require_target(package)
    local v = require(string.gsub("dist.target.${pkg}.${pkg}", "${pkg}", package))
    return v
end


local targetTriple <const> = {
    x86_64 = "x86_64-linux-musl",
}

return {
    targetTriple = targetTriple,
    require_host = require_host,
    require_target = require_target,
}
