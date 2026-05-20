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
