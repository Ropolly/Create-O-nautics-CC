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
