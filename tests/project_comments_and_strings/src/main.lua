-- local fake = require("missing.comment")
local text = "require('missing.string') should not be bundled"
--[[
local fake2 = require("missing.block")
]]

local alpha = require("real.alpha")
local fmt = require("helpers.formatter")

print(fmt.wrap(alpha.message()))
