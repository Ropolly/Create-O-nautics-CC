local M = {}

function M.report()
    local state = { fuel = 100, label = "demo" }
    if textutils and textutils.serialize then
        return textutils.serialize(state)
    end
    return "fuel=" .. tostring(state.fuel)
end

return M
