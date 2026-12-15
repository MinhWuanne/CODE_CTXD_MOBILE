
DoEvent = DoEvent or {}

local event_error = -1
local event_id    = 0

local event_func  = {}
local listen_func = {}

function DoEvent.RequestEvent(evt, func, args)
    if type(func) ~= "function" then
        print("error: DoEvent.RequestEvent not func!!")
        return event_error
    end
    if not listen_func[evt] then
        print("warning: DoEvent.RequestEvent no listen!!")
        return event_error
    end
    if not event_func[evt] then
        event_func[evt] = {}
    end
    --
    event_id = event_id+1
    --
    event_func[evt][event_id] = func
    listen_func[evt](args)
    --
    return event_id
end

function DoEvent.RemoveEvent(evt, id)
    if event_func[evt] then
        if event_func[evt][id] then
            event_func[evt][id] = nil
        end
    end
end

function DoEvent.ResponseEvent(evt, args)
    if event_func[evt] then
        local id = event_error
        --
        for var, func in pairs(event_func[evt]) do
            if event_error == id then
                id = var
            else
                if var < id then
                    id = var
                end
            end
        end
        --
        if event_error ~= id then
            local func = event_func[evt][id]
            event_func[evt][id] = nil
            func(args)
        end
    end
end

function DoEvent.AddListenEvent(evt, func)
    if type(func) ~= "function" then
        print("error: DoEvent.AddListenEvent not func!!")
        return false
    end
    if listen_func[evt] then
        print("warning: DoEvent.AddListenEvent repeat!!")
    end
    listen_func[evt] = func
    return true
end

function DoEvent.RemoveListenEvent(evt)
    listen_func[evt] = nil
end
