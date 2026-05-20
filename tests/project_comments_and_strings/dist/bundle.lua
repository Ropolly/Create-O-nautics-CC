-- bundled by bundle

local __native_require = require
local __modules = {}
local __cache = {}

local function require(name)
    if __cache[name] ~= nil then
        return __cache[name]
    end

    local loader = __modules[name]
    if loader then
        local placeholder = {}
        __cache[name] = placeholder
        local result = loader()
        if result == nil then
            result = true
        end
        __cache[name] = result
        return result
    end

    if __native_require then
        return __native_require(name)
    end

    error("module not found: " .. tostring(name))
end

-- BEGIN MODULE: real.beta
--# source: real/beta.lua
__modules["real.beta"] = function()
    local M = {}

    function M.value()
        return "Beta"
    end

    return M
end

-- END MODULE: real.beta

-- BEGIN MODULE: real.alpha
--# source: real/alpha.lua
__modules["real.alpha"] = function()
    local beta = require("real.beta")

    local M = {}

    function M.message()
        return "Alpha->" .. beta.value()
    end

    return M
end

-- END MODULE: real.alpha

-- BEGIN MODULE: helpers.formatter
--# source: helpers/formatter.lua
__modules["helpers.formatter"] = function()
    local M = {}

    function M.wrap(s)
        return "CS: " .. s
    end

    return M
end

-- END MODULE: helpers.formatter

-- BEGIN ENTRY: main.lua
--# source: main.lua
-- local fake = require("missing.comment")
local text = "require('missing.string') should not be bundled"
--[[
local fake2 = require("missing.block")
]]

local alpha = require("real.alpha")
local fmt = require("helpers.formatter")

print(fmt.wrap(alpha.message()))
-- END ENTRY: main.lua
