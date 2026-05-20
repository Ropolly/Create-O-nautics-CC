local link_bridge = require("utils.link_bridge")

Plane = {}
Plane.__index = Plane

POSITION = {
    UP = 1,
    DOWN = -1,
    NEUTRAL = 0,
    LEFT = 1,
    RIGHT = -1
}

function Plane:new(main_net, throttle, elevator_up, elevator_down, aileron_left, aileron_right, rudder_left, rudder_right, gyro_left, gyro_right, gyro_forward, gyro_backward)
    local bridge = link_bridge.Bridge:new(main_net)

    local self = {
        throttle = bridge:createNode(throttle),

        elevator_up = bridge:createNode(elevator_up),
        elevator_down = bridge:createNode(elevator_down),

        aileron_left = bridge:createNode(aileron_left),
        aileron_right = bridge:createNode(aileron_right),

        rudder_left = bridge:createNode(rudder_left),
        rudder_right = bridge:createNode(rudder_right),

        gyro_left = bridge:createNode(gyro_left),
        gyro_right = bridge:createNode(gyro_right),
        gyro_forward = bridge:createNode(gyro_forward),
        gyro_backward = bridge:createNode(gyro_backward)
    }

    setmetatable(self, Plane)
    return self
end

function Plane:set_throttle(value)
    self.throttle:set(value)
end

function Plane:set_elevator(position)
    if position == POSITION.UP then
        self.elevator_up:on()
        self.elevator_down:off()
    elseif position == POSITION.DOWN then
        self.elevator_up:off()
        self.elevator_down:on()
    else
        self.elevator_up:off()
        self.elevator_down:off()
    end
end

function Plane:set_aileron(position)
    if position == POSITION.LEFT then
        self.aileron_left:on()
        self.aileron_right:off()
    elseif position == POSITION.RIGHT then
        self.aileron_left:off()
        self.aileron_right:on()
    else
        self.aileron_left:off()
        self.aileron_right:off()
    end
end

function Plane:set_rudder(position)
    if position == POSITION.LEFT then
        self.rudder_left:on()
        self.rudder_right:off()
    elseif position == POSITION.RIGHT then
        self.rudder_left:off()
        self.rudder_right:on()
    else
        self.rudder_left:off()
        self.rudder_right:off()
    end
end

function Plane:reset()
    self:set_throttle(15)
    self:set_elevator(POSITION.NEUTRAL)
    self:set_aileron(POSITION.NEUTRAL)
    self:set_rudder(POSITION.NEUTRAL)
end

function Plane:read_gyro(direction)
    if direction == nil then
        return {
            left = self.gyro_left:get(),
            right = self.gyro_right:get(),
            forward = self.gyro_forward:get(),
            backward = self.gyro_backward:get()
        }
    elseif direction == POSITION.LEFT then
        return self.gyro_left:get()
    elseif direction == POSITION.RIGHT then
        return self.gyro_right:get()
    elseif direction == POSITION.UP then
        return self.gyro_forward:get()
    elseif direction == POSITION.DOWN then
        return self.gyro_backward:get()
    end
end


-- # Test
local tag = "minecraft:"
local main_net = tag .. "birch_wood"

local gyro_fw = tag .. "light_blue_wool"
local gyro_bw = tag .. "purple_wool"
local gyro_l = tag .. "cyan_wool"
local gyro_r = tag .. "blue_wool"

local engine_throttle = tag .. "yellow_wool"

local aileron_left = tag .. "orange_wool"
local aileron_right = tag .. "red_wool"

local rudder_left = tag .. "white_wool"
local rudder_right = tag .. "black_wool"

local elevator_up = tag .. "green_wool"
local elevator_down = tag .. "lime_wool"

local plane = Plane:new(
    main_net,
    engine_throttle,
    elevator_up,
    elevator_down,
    aileron_left,
    aileron_right,
    rudder_left,
    rudder_right,
    gyro_l,
    gyro_r,
    gyro_fw,
    gyro_bw
)



plane:reset()
plane:set_throttle(5)
sleep(2)
plane:set_throttle(15)
plane:set_aileron(POSITION.LEFT)
sleep(0.5)
plane:set_aileron(POSITION.NEUTRAL)
sleep(0.5)
plane:set_aileron(POSITION.RIGHT)
sleep(0.5)
plane:set_aileron(POSITION.NEUTRAL)
sleep(2)
plane:set_rudder(POSITION.LEFT)
sleep(0.5)
plane:set_rudder(POSITION.NEUTRAL)
sleep(0.5)
plane:set_rudder(POSITION.RIGHT)
sleep(0.5)
plane:set_rudder(POSITION.NEUTRAL)
sleep(2)
plane:set_elevator(POSITION.UP)
sleep(0.5)
plane:set_elevator(POSITION.NEUTRAL)
sleep(0.5)
plane:set_elevator(POSITION.DOWN)
sleep(0.5)
plane:set_elevator(POSITION.NEUTRAL)
print(plane:read_gyro())


print("Plane tests completed")

return {
    Plane = Plane,
    POSITION = POSITION
}