local inventory = require("domain.inventory")
local pricing = require("domain.pricing")
local strings = require("util.strings")

local M = {}

function M.total_for(item, qty)
    local sku = inventory.sku_for(item)
    local price = pricing.price_for(sku)
    return price * qty
end

function M.format(item, qty, total, receipt)
    return strings.upper(item) .. " x" .. tostring(qty) .. " total=" .. string.format("%.2f", total) .. " receipt=" .. receipt
end

return M
