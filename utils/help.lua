local function assert(condition, message)
    if not condition then
        error(message)
    end
end

return {
    assert = assert
}