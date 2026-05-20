local help = require("utils.help")

local Bridge = {}
Bridge.__index = Bridge

local Node = {}
Node.__index = Node

function Node:new(main_net, secondary_net, peripheral)
    local self = {
        main_net = main_net,
        secondary_net = secondary_net,
        peripheral = peripheral,
    }
    setmetatable(self, Node)
    return self
end

function Node:set(signal)
    self.peripheral.sendLinkSignal(self.main_net, self.secondary_net, signal)
end

function Node:get()
    return self.peripheral.getLinkSignal(self.main_net, self.secondary_net)
end

function Node:on()
    self:set(15)
end

function Node:off()
    self:set(0)
end

function Bridge:new(main_net)
    local temp_peripheral = peripheral.find("redstone_link_bridge")
    if temp_peripheral == nil then
        error("No redstone link bridge found")
    end
    local self = {
        peripheral = temp_peripheral,
        main_net = main_net,
    }
    setmetatable(self, Bridge)
    return self
end

function Bridge:createNode(secondary_net)
    return Node:new(self.main_net, secondary_net, self.peripheral)
end

-- #Test
local bridge = Bridge:new("minecraft:torch")
local node = bridge:createNode("minecraft:stone")
node:on()
help.assert(node:get() == 15, "Node should be on")
node:off()
help.assert(node:get() == 0, "Node should be off")
node:set(7)
help.assert(node:get() == 7, "Node should be set to 7")
node:set(1)
help.assert(node:get() == 1, "Node should be set to 1")
print("Success!")


return {
    Bridge = Bridge,
    Node = Node
}

