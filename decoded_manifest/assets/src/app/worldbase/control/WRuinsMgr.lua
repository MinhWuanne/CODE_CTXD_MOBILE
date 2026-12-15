--季节变化(冬季)
WRuinsMgr = WRuinsMgr or {}
WRuinsMgr.__name = "WRuinsMgr"

function WRuinsMgr.Init()
end

function WRuinsMgr.Free()
    WRuinsMgr.ClearGarBage()
end

function WRuinsMgr.Start()
    WRuinsMgr.ruinslist = {}
end

function WRuinsMgr.Over()
    WRuinsMgr.ClearGarBage()
end

function WRuinsMgr.PushArea(areaId,type,pos)
    print("Ruins:"..areaId.." "..type)
    if WGroupMgr.IsInWldOrEpt() == true then
        if WRuinsMgr.ruinslist[areaId] == nil then
            WRuinsMgr.ruinslist[areaId] = WRuinsModel.new(areaId,type,pos)
            WRuinsMgr.ruinslist[areaId]:BorrowRuins()
        end
    end
end

function WRuinsMgr.DelArea(areaId)
    if WGroupMgr.IsInWldOrEpt() == true then
        local ruin = WRuinsMgr.ruinslist[areaId];
        if ruin ~= nil then
            ruin:ReturnRuins()
        end
        WRuinsMgr.ruinslist[areaId] = nil
    end
end

function WRuinsMgr.HandRuinsLive(borrows,returns)
    if WGroupMgr.IsInWldOrEpt() == true then
        for k,areaId in pairs(borrows) do
            if WRuinsMgr.ruinslist[areaId] ~= nil then
                WRuinsMgr.ruinslist[areaId]:BorrowRuins()
            end
        end
        for k,areaId in pairs(returns) do
            if WRuinsMgr.ruinslist[areaId] ~= nil then
                WRuinsMgr.ruinslist[areaId]:ReturnRuins()
            end
        end
    end
end

function WRuinsMgr.ClearGarBage()
    if WRuinsMgr.ruinslist ~= nil then
        for k,model in pairs(WRuinsMgr.ruinslist) do
            model:Free()
        end
    end
    WRuinsMgr.ruinslist = {}
    WRuinsMgr.state = false
end

