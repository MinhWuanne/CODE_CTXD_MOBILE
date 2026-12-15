--拦截世界关键点(废弃)
WFilterMgr = WFilterMgr or {}


--指定部队的目标城市旗子隐藏
local function HideArmyCityFlag(armyid)
    local target = WFilterMgr.armyflag[armyid]
    if target then
        local wcity = WCityMgr.GetCityById(target)
        wcity:HideFlag()
        WFilterMgr.armyflag[armyid] = nil
    end
end

function WFilterMgr.Init()
    --部队移动插旗
    WFilterMgr.armyflag = {}
end
function WFilterMgr.Start()
end

function WFilterMgr.Over()
    
end

function WFilterMgr.Free()
    WFilterMgr.armyflag = {}
end

--指定部队到达指定城市
function WFilterMgr.OnArmyArrived(armyid,cityid)
    --1.部队的引导插旗隐藏
    if WFilterMgr.armyflag[armyid] and WFilterMgr.armyflag[armyid] == cityid then
        local wcity = WCityMgr.GetCityById(cityid)
        wcity:HideFlag()
        WFilterMgr.armyflag[armyid] = nil
    end
end

--指定部队准备出发到指定城市
function WFilterMgr.OnArmyStart(armyid,cityid)
    --1.部队更换方向
    HideArmyCityFlag(armyid)
    --2.部队的引导插旗
    WFilterMgr.armyflag[armyid] = cityid
    local wcity = WCityMgr.GetCityById(cityid)
    local army = WArmyMgr.GetArmyById(armyid)
    wcity:ShowFlagAmr(army.data.mainGeneralPic,army.data.mainGeneralName)
end

--指定部队停止
function WFilterMgr.OnArmyStop(armyid)
    HideArmyCityFlag(armyid)
end