local math = require("util.math")

local M = {}

function M.price_for(sku)
    if sku == "WATER" then
        return math.round2(2.5)
    end
    return 0
end

return M
