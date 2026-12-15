--------------------------------------------------------------------------
-- chengzhijun 2017
-- for simple table to url data
--------------------------------------------------------------------------

function URL_encode(t)
    local ret = ""
    --
    if not t then
        return ret
    end
    --
    if "table" ~= type(t) then
        return ret
    end
    --
    local function ToURL(k, v)
        if k and v and ("string" == type(k) or "number" == type(k)) and ("string" == type(v) or "number" == type(v)) then
            return string.urlencode(tostring(k)) .. "=" .. string.urlencode(tostring(v))
        else
            return ""
        end
    end
    local data = ""
    for k,v in pairs(t) do
        data = ToURL(k,v)
        if "" ~= data then
            if "" == ret then
                ret = data
            else
                ret = ret .. "&" .. data
            end
        end
    end
    --
    return ret
end
