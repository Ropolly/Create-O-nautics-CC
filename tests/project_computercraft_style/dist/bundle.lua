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

-- BEGIN MODULE: cc.turtle
--# source: cc/turtle.lua
__modules["cc.turtle"] = function()
    local M = {}

    function M.report()
        local state = { fuel = 100, label = "demo" }
        if textutils and textutils.serialize then
            return textutils.serialize(state)
        end
        return "fuel=" .. tostring(state.fuel)
    end

    return M
end

-- END MODULE: cc.turtle

-- BEGIN ENTRY: main.lua
--# source: main.lua
-- Minimal CC:Tweaked-style project, but runnable in plain Lua.
-- Provide a tiny 'textutils' stub so code doesn't depend on ComputerCraft.

textutils = textutils or {}
function textutils.serialize(t)
    local parts = {}
    for k, v in pairs(t) do
        parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
    end
    table.sort(parts)
    return "{" .. table.concat(parts, ",") .. "}"
end

local turtle = require("cc.turtle")
print("CCStyle: " .. turtle.report())
-- END ENTRY: main.lua
