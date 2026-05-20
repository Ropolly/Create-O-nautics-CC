local beta = require("real.beta")

local M = {}

function M.message()
    return "Alpha->" .. beta.value()
end

return M
