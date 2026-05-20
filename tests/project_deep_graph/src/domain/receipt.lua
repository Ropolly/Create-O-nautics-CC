local strings = require("util.strings")
local tablex = require("util.table")

local M = {}

function M.make(item, qty, total)
    local parts = { strings.upper(item), tostring(qty), string.format("%.2f", total) }
    return tablex.join(parts, "|")
end

return M
