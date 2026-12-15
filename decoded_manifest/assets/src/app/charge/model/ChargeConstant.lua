--声明:functions.lua的扩展

--全局游戏Mgr的引用表
Gmgrmap = {}

--获取table的个数(不区分元素的类型)
function table.GetN(table)
    local cnt = 0
    for k,v in pairs(table) do
        cnt = cnt + 1
    end
    return cnt
end

--table扩展新的通用属性
--(name是页面跳转和新手引导必须要用的属性) 
function tableEx(name,table)
    local table =  table or {__cname = name}
    Gmgrmap[name] = table
    return table
end

function printMgrMap()
     WLog("table",Gmgrmap)
end