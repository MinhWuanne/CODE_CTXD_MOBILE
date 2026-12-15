--------------------------------------------------------------------------
-- chengzhijun 2015
-- for wolf
--------------------------------------------------------------------------

function PrintTrace(info, prefix, suffix)
    if type(prefix) == "string" then
        prefix = ' ' .. prefix .. ' '
    else
        prefix = ''
    end
    if type(suffix) == "string" then
        suffix = ' ' .. suffix .. ' '
    else
        suffix = ''
    end
    --
    if type(info) == "string" then
        if ConstantConfig.enableLog then
            wolf.Utility:Print(os.date("%M:%S ", os.clock()) .. '[lua] -- ' .. prefix .. info .. suffix)
        end
        AppUser.Log(info)
        AppUser.LogToFile(info)
    elseif type(info) == "number" then
        if ConstantConfig.enableLog then
            wolf.Utility:Print(os.date("%M:%S ", os.clock()) .. '[lua] -- ' .. prefix .. tostring(info) .. suffix)
        end
    elseif type(info) == "table" then
        print_table(info, prefix, suffix)
    else
        if ConstantConfig.enableLog then
            old_print(info)
        end
    end
end

function print_table(root, prefix, suffix)
    local tconcat = table.concat
    local tinsert = table.insert
    local srep    = string.rep

    local cache = { [root] = "." }
    local function _dump(t, space, name)
        local temp = {}
        for k, v in pairs(t) do
            local key = tostring(k)
            if cache[v] then
                tinsert(temp, "+" .. key .. " {" .. cache[v] .. "}")
            elseif type(v) == "table" then
                local key_num = tonumber(key)
                if not key_num or key_num < 31 then
                    local new_key = name .. "." .. key
                    cache[v] = new_key
                    tinsert(temp, "+" .. key .. _dump(v, space .. (next(t, k) and "|" or " " ) .. srep(" ", #key), new_key))
                else
                    tinsert(temp, "+" .. key .. "+...")
                end
            else
                tinsert(temp, "+" .. key .. " [" .. tostring(v) .. "]")
            end
        end
        return tconcat(temp, "\n" .. space)
	end
    
	PrintTrace("\n" .. _dump(root, "", ""), prefix, suffix)
end

old_print = print

--------------------------------------------------------------------------

-- 检测当前wolf版本是否高于传入的版本
-- ver 比如 1.0.9
local WolfVer_cur = wolf.Utility:WolfVer()
local WolfVer_cur_arr = string.split(WolfVer_cur, '.')
function HighWolfVer(ver)
    if WolfVer_cur == ver then
        return true
    else
        local ver_arr = string.split(ver, '.')
        for i=1,#WolfVer_cur_arr do
            if tonumber(WolfVer_cur_arr[i]) > tonumber(ver_arr[i]) then
                return true
            end
        end
        return false
    end
end

WolfVerHigh = HighWolfVer

local SnowVer_cur = nil
local SnowVer_cur_arr = nil
function HighSnowVer(ver)
    if not SnowVer_cur then
        if HighWolfVer("1.0.19") then
            SnowVer_cur = wolf.SnowUtility:SnowVer()
        else
            SnowVer_cur = "1.0.0"
        end
        SnowVer_cur_arr = string.split(SnowVer_cur, '.')
    end
    --
    if SnowVer_cur == ver then
        return true
    else
        local ver_arr = string.split(ver, '.')
        for i=1,#SnowVer_cur_arr do
            if tonumber(SnowVer_cur_arr[i]) > tonumber(ver_arr[i]) then
                return true
            end
        end
        return false
    end
end

-- 释放资源、内存
function MakeMoreMemory(force)
    print("MakeMoreMemory")
    --
    if HighWolfVer("1.0.10") then
        wolf.Utility:MakeMoreMemory(force)
    else
        wolf.Utility:MakeMoreMemory()
    end
    --
    CollectGarbageAuto()
end

function CollectGarbageAuto()
    print("CollectGarbageAuto")
    --
    local ret = false
    --
    if collectgarbage("count") > 20000 then
        collectgarbage("collect")
        ret = true
    end
    --
    collectgarbage("restart")
    --
    return ret
end

function CollectGarbageManu()
    print("CollectGarbageManu")
    --
    local ret = false
    --
    if collectgarbage("count") > 20000 then
        collectgarbage("collect")
        ret = true
    end
    --
    collectgarbage("stop")
    --
    return ret
end

--------------------------------------------------------------------------

local print = print
local tconcat = table.concat
local tinsert = table.insert
local srep = string.rep
local type = type
local pairs = pairs
local tostring = tostring
local next = next

function LuaLog(tab, indent)
    if not tab or type(tab) ~= "table" then
        return;
    end
    indent = indent or 0
    for k, v in pairs(tab) do
        if type(k) == "string" then
            k = string.format("%q", k)
        end
        local szSuffix = ""
        if type(v) == "table" then
            szSuffix = "{"
        end
        local szPrefix = string.rep("    ", indent)
        formatting = szPrefix.."["..k.."]".." = "..szSuffix
        if type(v) == "table" then
            wolf.Utility:Print(formatting)
            LuaLog(v, indent + 1)
            wolf.Utility:Print(szPrefix.."},")
        else
            local szValue = ""
            if type(v) == "string" then
                szValue = string.format("%q", v)
            else
                szValue = tostring(v)
            end
            wolf.Utility:Print(formatting..szValue..",")
        end
    end
end

function Tab2String(tab)  
    if not tab or type(tab) ~= "table" then
        return "";
    end
    local szRet = "{"
    local function doTab2String(_i, _v)
        if "number" == type(_i) then
            szRet = szRet .. "[" .. _i .. "] = "
            if "number" == type(_v) then
                szRet = szRet .. _v .. ","
            elseif "string" == type(_v) then
                szRet = szRet .. '"' .. _v .. '"' .. ","
            elseif "table" == type(_v) then
                szRet = szRet .. Tab2String(_v) .. ","
            else
                szRet = szRet .. "nil,"
            end
        elseif "string" == type(_i) then
            szRet = szRet .. '["' .. _i .. '"] = '
            if "number" == type(_v) then
                szRet = szRet .. _v .. ","
            elseif "string" == type(_v) then
                szRet = szRet .. '"' .. _v .. '"' .. ","
            elseif "table" == type(_v) then
                szRet = szRet .. Tab2String(_v) .. ","
            else
                szRet = szRet .. "nil,"
            end
        end
    end
    table.foreach(tab, doTab2String)
    szRet = szRet .. "}"
    return szRet
end

--------------------------------------------------------------------------
