--声明:functions.lua的扩展

--全局游戏Mgr的引用表
GPageMap = {}

--获取table的个数(不区分元素的类型)
function table.GetN(table)
    local cnt = 0
    for k,v in pairs(table) do
        cnt = cnt + 1
    end
    return cnt
end

--是否有指定Value
function table.Container(table,value)
    for k,v in pairs(table) do
        if v == value then
            return true
        end
    end
    return false
end

--两个table是否拥有相同元素
function table.Same(table1,table2)
    local cnt1 = table.GetN(table1)
    local cnt2 = table.GetN(table2)
    if cnt1 ~= cnt2 then return false end

    for k,v1 in pairs(table1) do
        if not table.Container(table2,v1) then
            return false
        end
    end

    for k,v2 in pairs(table2) do
        if not table.Container(table1,v2) then
            return false
        end
    end
    return true
end

--table元素倒序
function table.Reverse(tab)
    if tab == nil or type(tab) ~="table" then
        print("warn:please check tab type!")
        return tab
    end

    local temp = {}
    local cnt = table.GetN(tab)
    for index=cnt,1,-1 do
        temp[#temp+1] = tab[index]
    end

    return temp
end

--将表中的数据保存在lua配置表中
function table.WriteFile(tab, path, tabname)
    local file,err = io.open(path, "wb" )
    if err then return err end

    local function LuaLog(tab, indent)
        if not tab or type(tab) ~= "table" then
            return;
        end
        indent = indent or 1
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
                file:write(formatting.."\n")
                LuaLog(v, indent + 1)
                file:write(szPrefix.."},\n")
            else
                local szValue = ""
                if type(v) == "string" then
                    szValue = string.format("%q", v)
                else
                    szValue = tostring(v)
                end
                file:write(formatting..szValue..",\n")
            end
        end
    end
    file:write(tabname.." = {\n")
    LuaLog(tab)
    file:write("}")
    file:close()
end 

--table扩展新的通用属性
--(name是页面跳转和新手引导必须要用的属性) 
function tableEx(name,table,active)
    local table =  table or {__cname = name,__active = active}
    table.GetMgrName = function () return table.__cname end
    GPageMap[name] = table
    return table
end

--class扩展新的通用属性
--(name是页面跳转和新手引导必须要用的属性) 
function classEx(path,super)
    local list = string.split(path,".")    
    local name = list[#path]
    GPageMap[name] = path
    return class(name, super)
end

function printMgrMap()
     WLog("table",GPageMap)
end