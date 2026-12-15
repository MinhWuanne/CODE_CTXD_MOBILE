
Touch = Touch or {}

Touch.press   = 0
Touch.release = 1
Touch.move    = 2
Touch.cancel  = 3

local touch_data = {
    id    = -1,
    state = -1,
    x     = 0,
    y     = 0,
    old_x = 0,
    old_y = 0,
}
local function _TouchData()
    return clone(touch_data)
end
local touch_list = {}

function Touch.Init()
    wolf.TouchLua:GetInstance():LuaTouch(Touch.Touch)
end

function Touch.Touch(id, state, x, y, old_x, old_y)
    if 0 == id then
        local data = _TouchData()
        data.id    = id
        data.state = state
        data.x     = x
        data.y     = y
        data.old_x = old_x
        data.old_y = old_y
        table.insert(touch_list, data)
    end
end

local single_touch_state = Touch.release

function Touch.SingleTouch()
    local list = touch_list
    touch_list = {}
    --
    local touch = {}
    local state = -1
    for __, data in pairs(list) do
        if Touch.press == data.state then
            table.insert(touch, data)
        elseif Touch.release == data.state then
            table.insert(touch, data)
        elseif Touch.move == data.state then
            if Touch.move == state then
                touch[#touch] = data
            else
                table.insert(touch, data)
            end
        elseif Touch.cancel == data.state then
            data.state = Touch.release
            table.insert(touch, data)
        end
        --
        state = data.state
    end
    list = touch
    --
    for __, data in pairs(list) do
        AppUser.TouchEffect(data.state, data.x, data.y)
        --
        local ret = wolf.UnitUIMgr:GetInstance():OnTouchS(
            data.id, data.state, data.x, data.y, data.old_x, data.old_y)
        if ret then
            --
        else
            if single_touch_state == Touch.press then
                if data.state == Touch.release or data.state == Touch.move then
                    single_touch_state = data.state
                    AppUser.SingleTouch(data.state, data.x, data.y)
                end
            elseif single_touch_state == Touch.release then
                if data.state == Touch.press then
                    single_touch_state = data.state
                    AppUser.SingleTouch(data.state, data.x, data.y)
                end
            elseif single_touch_state == Touch.move then
                if data.state == Touch.release or data.state == Touch.move then
                    single_touch_state = data.state
                    AppUser.SingleTouch(data.state, data.x, data.y)
                end
            end
        end
    end
    --
    list = {}
end

function Touch.MultiTouch()
    --
end

function Touch.Process()
    Touch.SingleTouch()
end
