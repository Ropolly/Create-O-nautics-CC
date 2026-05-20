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

-- BEGIN MODULE: utils.math
--# source: utils/math.lua
__modules["utils.math"] = function()
    local M = {}

    function M.add(a, b)
        return a + b
    end

    return M
end

-- END MODULE: utils.math

-- BEGIN ENTRY: main.lua
--# source: main.lua
local math_utils = require("utils.math")
print(math_utils.add(2, 3))
-- END ENTRY: main.lua
