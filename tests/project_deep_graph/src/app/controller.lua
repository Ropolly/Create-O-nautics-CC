local service = require("app.service")
local receipt = require("domain.receipt")

local M = {}

function M.run()
    local item = "water"
    local qty = 3
    local total = service.total_for(item, qty)
    local r = receipt.make(item, qty, total)
    return service.format(item, qty, total, r)
end

return M
