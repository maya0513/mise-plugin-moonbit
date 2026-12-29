function PLUGIN:PreInstall(ctx)
    local Manifest = require("moonbit_manifest")
    local Runtime = require("moonbit_runtime")
    local manifest = Manifest.new()
    local version = manifest:resolve(ctx.version)
    local document = ctx.version == "nightly" and manifest:nightly() or manifest:exact(version)
    local platform = Runtime.platform(rawget(_G, "RUNTIME"))
    local artifact = document.platforms[platform].toolchain

    return {
        version = (ctx.version == "rc" or ctx.version == "nightly") and ctx.version or version,
        url = artifact.url,
        sha256 = artifact.sha256,
        note = "MoonBit " .. version .. " (official toolchain)",
    }
end
