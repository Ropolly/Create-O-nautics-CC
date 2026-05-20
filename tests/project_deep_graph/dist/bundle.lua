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

-- BEGIN MODULE: util.strings
--# source: util/strings.lua
__modules["util.strings"] = function()
    local M = {}

    function M.upper(s)
        return string.upper(s)
    end

    return M
end

-- END MODULE: util.strings

-- BEGIN MODULE: domain.inventory
--# source: domain/inventory.lua
__modules["domain.inventory"] = function()
    local strings = require("util.strings")

    local M = {}

    function M.sku_for(item)
        return strings.upper(item)
    end

    return M
end

-- END MODULE: domain.inventory

-- BEGIN MODULE: util.math
--# source: util/math.lua
__modules["util.math"] = function()
    local M = {}

    function M.round2(x)
        return math.floor(x * 100 + 0.5) / 100
    end

    return M
end

-- END MODULE: util.math

-- BEGIN MODULE: domain.pricing
--# source: domain/pricing.lua
__modules["domain.pricing"] = function()
    local math = require("util.math")

    local M = {}

    function M.price_for(sku)
        if sku == "WATER" then
            return math.round2(2.5)
        end
        return 0
    end

    return M
end

-- END MODULE: domain.pricing

-- BEGIN MODULE: app.service
--# source: app/service.lua
__modules["app.service"] = function()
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
end

-- END MODULE: app.service

-- BEGIN MODULE: util.table
--# source: util/table.lua
__modules["util.table"] = function()
    local M = {}

    function M.join(parts, sep)
        local out = ""
        for i = 1, #parts do
            if i > 1 then
                out = out .. sep
            end
            out = out .. parts[i]
        end
        return out
    end

    return M
end

-- END MODULE: util.table

-- BEGIN MODULE: domain.receipt
--# source: domain/receipt.lua
__modules["domain.receipt"] = function()
    local strings = require("util.strings")
    local tablex = require("util.table")

    local M = {}

    function M.make(item, qty, total)
        local parts = { strings.upper(item), tostring(qty), string.format("%.2f", total) }
        return tablex.join(parts, "|")
    end

    return M
end

-- END MODULE: domain.receipt

-- BEGIN MODULE: app.controller
--# source: app/controller.lua
__modules["app.controller"] = function()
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
end

-- END MODULE: app.controller

-- BEGIN ENTRY: main.lua
--# source: main.lua
local controller = require("app.controller")
local result = controller.run()
print("DeepGraph: " .. result)
-- END ENTRY: main.lua
