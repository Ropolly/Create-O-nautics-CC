local strings = require("util.strings")

local M = {}

function M.sku_for(item)
    return strings.upper(item)
end

return M
