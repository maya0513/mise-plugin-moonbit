function PLUGIN:Available(_)
    local manifest_module = require("moonbit_manifest")
    local Runtime = require("moonbit_runtime")
    local manifest = manifest_module.new()
    local latest = manifest:latest()
    local versions = {
        {
            version = latest.version,
            note = "latest stable",
        },
    }
    local prerelease = manifest:prerelease()
    local channel = latest.version
    if prerelease ~= nil and manifest_module.core_is_newer(prerelease.version, latest.version) then
        versions[#versions + 1] = {
            version = prerelease.version,
            note = "prerelease",
        }
        channel = prerelease.version
    end
    -- The rc channel tracks the newest prerelease while one is ahead of the
    -- stable release, and the stable release otherwise, so a configuration
    -- naming rc keeps working after the prerelease line ends. The checksum
    -- lets mise detect that the channel moved. Unsupported platforms get no
    -- checksum: they cannot install the channel anyway.
    local supported, platform = pcall(Runtime.platform, rawget(_G, "RUNTIME"))
    local checksum
    if supported then
        checksum = manifest:exact(channel).platforms[platform].toolchain.sha256
    end
    versions[#versions + 1] = {
        version = "rc",
        note = "release candidate channel",
        rolling = true,
        checksum = checksum,
    }
    local nightly = manifest:nightly()
    if nightly ~= nil then
        local nightly_checksum
        if supported then
            nightly_checksum = nightly.platforms[platform].toolchain.sha256
        end
        versions[#versions + 1] = {
            version = "nightly",
            note = "nightly channel",
            rolling = true,
            checksum = nightly_checksum,
        }
    end
    return versions
end
