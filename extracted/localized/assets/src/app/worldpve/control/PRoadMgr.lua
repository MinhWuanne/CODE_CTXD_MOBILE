--路线管理
PRoadMgr = PRoadMgr or {}
PRoadMgr.__name = "PRoadMgr"

PRoadMgr.citylist = {}
PRoadMgr.ARMY_NOT_ARRIVE = 0 --部队不可到达
PRoadMgr.ARMY_CAN_ARRIVE = 1 --部队可到达

function PRoadMgr.Allow()
    --道路列表
    PRoadMgr.roadlist  = {}
    --道路点矩形
    PRoadMgr.roadpoint = cc.p(5,5)
    --默认选择部队
    PRoadMgr.selarmyid = -1
    --路线绿圈
    PRoadMgr.greenlist = {}
    --路线红圈
    PRoadMgr.redcircle = nil
    --更新timer
    PRoadMgr.timecursor= 0
    --道路配置
    PRoadMgr.cityroad  = Config.GetData("camp_city_road")
end

function PRoadMgr.Init()
    PRoadMgr.Allow()
    require "src.app.worldpve.config.PRoadCfg"
    PRoadMgr.citylist = PRoadCfg
end

function PRoadMgr.Start() 
end

function PRoadMgr.Over() 
    for k,wroad in pairs(PRoadMgr.roadlist) do
        wroad:Free()
    end
    PRoadMgr.roadlist  = {}
end

function PRoadMgr.Free() 
    PRoadMgr.Over()
end 

function PRoadMgr.Update(delta)
    PRoadMgr.timecursor = PRoadMgr.timecursor + delta
    if PRoadMgr.timecursor > 0.2 then
        for k,wroad in pairs(PRoadMgr.roadlist) do
            wroad:Update(delta)
        end
        PRoadMgr.timecursor = 0
    end
end

--地图移动更新路线点
function PRoadMgr.UpdatePos()
    for k,wroad in pairs(PRoadMgr.roadlist) do
        wroad:UpdatePos()
    end
end

--获取据点坐标位置
function PRoadMgr.GetCityPos(cityid)
    local city = PRoadMgr.citylist[tostring(cityid)]
    if city then
        return city.pos
    else
        return cc.p(0,0)
    end
end

--获取路线中间点
function PRoadMgr.GetRoadMP(roadid)
    local rid = tostring(roadid)
    for k,v in pairs(PRoadMgr.cityroad) do
        if v.id == rid then
            local pos = PRoadMgr.GetRoadPos(v.from_city_id,v.to_city_id)
            return pos[math.floor(table.GetN(pos)/2)]
        end
    end 
end

--获取路线的配置表 roadname:A-B 且 A != B
--1.如果A-B & A < B 则直接读取配置表
--2.如果A-B & A > B 则读取数据表需要转化为：A B-A
function PRoadMgr.GetRoadPos(fmcity,tocity)
    local cfg,xlist,ylist = nil,nil,nil
    if tonumber(fmcity) < tonumber(tocity) then
        cfg = PRoadMgr.citylist[fmcity..""][fmcity.."-"..tocity]
        if cfg then  
            xlist = string.split(cfg.xs,",")
            ylist = string.split(cfg.ys,",")
        end
    else 
        cfg = PRoadMgr.citylist[tocity..""][tocity.."-"..fmcity]  
        if cfg then  
            xlist = table.Reverse(string.split(cfg.xs,","))
            ylist = table.Reverse(string.split(cfg.ys,","))
        end
    end

    if xlist == nil or ylist == nil then
        print("please check road is right:fmcity-tocity="..fmcity.."-"..tocity)
        return {}
    end

    local cnt = table.GetN(xlist)
    local pos = {}
    for i=1,cnt do
        pos[i] = cc.p(tonumber(xlist[i]),tonumber(ylist[i]))
    end
    return pos
end


--获取据点之间的路线
function PRoadMgr.GetRoad(fmcity,tocity)
    if fmcity == nil or tocity == nil then return {} end
    return PRoadMgr.GetRoadPos(fmcity,tocity)
end

--获取暗道路线
function PRoadMgr.GetChnlList()
    local list = {}
    for k,line in pairs(WChnlList) do
        local citylist = string.split(line,"-")
        local a,b      = citylist[1],citylist[2]
        local roadpos  = PRoadMgr.GetRoadPos(a,b)
        local roadid   = a > b and b.."-"..a  or a.."-"..b 
        list[roadid]   = roadpos
    end
    return list
end

--部队到达路线目标据点
function PRoadMgr.ArmyArrived(armyid,cityid)
    local wroad = PRoadMgr.roadlist[armyid]
    if wroad then
        local new_road = {}
        local find = false
        local old_road = wroad:GetRoad()
        if old_road then
            for idx, city in pairs(old_road) do
                if city == cityid then
                    find = true
                end
                if find then
                    table.insert(new_road, city)
                end
            end
            wroad:SetArrive(true,cityid)
            wroad:SetRoad(new_road)
            wroad:UpdateRoad()
        end
    end
end

--部队可以到达
function PRoadMgr.SetArmyRoad(armyid,armyroad,areaId)
     --处理没有通路的显示
    local wroad = PRoadMgr.roadlist[armyid]
    if not wroad then
        wroad = PRoadModel.new(armyid,armyroad)
        PRoadMgr.roadlist[armyid] = wroad
    end

    if not armyroad then
        wroad:SetArrive(false,areaId)
        wroad:UpdateRoad(areaId)
    else
        wroad:SetArrive(true,areaId)
        wroad:SetRoad(armyroad)
        wroad:UpdateRoad()
    end
end

--停止军队移动
function PRoadMgr.StopArmyRoad(armyid)
    local wroad = PRoadMgr.roadlist[armyid]
    if wroad then
        wroad:StopRoad()
    end
end

function PRoadMgr.ClearRCicle(armyid)
    local wroad = PRoadMgr.roadlist[armyid]
    if wroad then
        wroad:ClearRCircle()
    end
end

function PRoadMgr.ClearRoad(armyid)
    local wroad = PRoadMgr.roadlist[armyid]
    if wroad then
        wroad:ClearRoad()
    end
end

return PRoadMgr