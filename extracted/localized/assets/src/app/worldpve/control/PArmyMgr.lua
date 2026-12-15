--部队管理
--Army:Army模型 ArmyData:是Army的数据源

PArmyMgr = PArmyMgr or {}
PArmyMgr.__name = "PArmyMgr"

function PArmyMgr.Init()
    --我的部队列表<PArmyModel>
    PArmyMgr.armylist = {}
    --其他移动的部队<PArmyModel>
    PArmyMgr.movelist = {}
    --选中军团
    PArmyMgr.selarmy  = nil
    --soldier
    PArmyMgr.soldiers = Config.GetData("soldier")
end

function PArmyMgr.Free()
    PArmyMgr.FreeArmyList()
    PArmyMgr.soldiers = nil
end

function PArmyMgr.Start()
end

function PArmyMgr.Over()
    PArmyMgr.FreeArmyList()
end

--时间更新
function PArmyMgr.Update(delta)
    local function ArmyMoving(army,delta)
        army.data.delta = army.data.delta + delta
        local cur, time = 0, 0
        for i=1,#(army.data.road)-1 do
            time = time + army.data.timeper
            if army.data.delta < time then
                cur = i
                break
            end
        end
        if cur == 0 then return false end

        local per = 1 - (time-army.data.delta)/army.data.timeper
        local pos = cc.pSub(army.data.road[cur+1], army.data.road[cur])
        local dir = Utils.GetDir(pos.x, pos.y)
        pos = cc.pAdd(army.data.road[cur], cc.pMul(pos, per))
        army:UpdatePos(pos,true)
        if dir ~= army.data.dir then
            army.data.dir = dir
            army:SetArmyState(dir, PArmyModel.MOVE)
        end
        return true
    end
    for key, army in pairs(PArmyMgr.armylist) do
        if army.data.time > 0 then
            if army.data.way == "DART" then
                PArmyMgr.DartArmy(army)
            else
                if not ArmyMoving(army, delta) then
                    army:UpdatePos(army.data.road[#army.data.road],true)
                    army.data.time    = 0
                    army.data.timeper = 0
                    army.data.dir     = 5
                    PRoadMgr.ArmyArrived(army.data.id, army.data.tcity)
                end
            end
        end
    end

    local templist = {}
    for key, army in pairs(PArmyMgr.movelist) do
        if not ArmyMoving(army ,delta) then
           table.insert(templist,key)
        end
    end

    for idx,key in pairs(templist) do
        local warmy = PArmyMgr.movelist[key] 
        if warmy then
            warmy.timer = warmy.timer + delta
            if warmy.timer > 0.5 then
                warmy:Free()
                warmy.timer = 0
                PArmyMgr.movelist[key] = nil
            end
        end
    end
end

--移动地图
function PArmyMgr.UpdatePos()
    for key, army in pairs(PArmyMgr.armylist) do
        army:UpdatePos(nil,false)
    end
    for key, army in pairs(PArmyMgr.movelist) do
        army:UpdatePos(nil,false)
    end
end

--玩家部队初始化
function PArmyMgr.InitArmyList(armylist)
    PArmyMgr.FreeArmyList()
    local lastarmy = nil
    for var, armydata in pairs(armylist) do
        armydata.isplayer = true
        local army = PArmyModel.new(armydata)
        army:UpdatePos(nil,false)
        PArmyMgr.armylist[armydata.id] = army
        if army.data.state == WTag.UNIT_MOVE then
           PArmyMgr.MoveArmy(armydata)
        end
        lastarmy = armydata
    end
    if lastarmy then
        PArmyMgr.UpdateMeetArmysName(lastarmy.id)
    end
end

function PArmyMgr.FreeArmyList()
    if PArmyMgr.armylist then
        for k,warmy in pairs(PArmyMgr.armylist) do
            warmy:Free()
        end
    end
    PArmyMgr.armylist = {}

    if PArmyMgr.movelist then
        for k,army in pairs(PArmyMgr.movelist) do
            army:Free()
        end
    end
    PArmyMgr.movelist = {}
end

--更新部队状态
function PArmyMgr.UpdateArmysState(pushmsg)
    local state,armydata = pushmsg.state,pushmsg.data

    --非世界页面NPC和其他玩家UI不显示
    if PageMgr.IsInWorldPveMgr() == false then
        if armydata.type == WTag.UNIT_NPC or armydata.playerId ~= PlayerData.id then
            return
        end
    end

    --如果是玩家部队
    if armydata.type == 101 then
        local army = PArmyMgr.GetArmyById(armydata.id)
        if army then
            army:PushArmyData(armydata)
            army:CheckFriendTip()
            army:CheckDragView()
            army:CheckSpeedEffect()            
        end
        PArmyMgr.UpdateMeetArmysName(armydata.id)

        if WTag.UNIT_MOVE ~= armydata.state then
            if army then
                army:SetArmyState(5, PArmyModel.IDLE)
                army.data.way = WTag.WAY_IDLE
                army.data.dir = 5
                army:SelectArmy(army.data.select)

                if WTag.UNIT_IDLE == armydata.state then
                    if 0 ~= armydata.time then
                        PRoadMgr.ArmyArrived(army.data.id, army.data.areaId)
                    end
                else
                    PRoadMgr.ArmyArrived(armydata.id, armydata.areaId)
                end
                army:SetArmyIdle(armydata.areaId)
                army.data.movedart = false
            end
        end
    end

    if armydata.state == WTag.UNIT_MOVE then
        PArmyMgr.MoveArmy(armydata)
    end
end

--更新部队血量
function PArmyMgr.UpdateArmyHP(data)
    local army = PArmyMgr.GetArmyById(data.id)
    if army then
        army:UpdateArmyHP(data.maxHp,data.hp)
        PHandMgr.UpdateArmyHp(data)
    end
end

--获取玩家部队列表
function PArmyMgr.GetArmyList()
    return PArmyMgr.armylist
end

--获取玩家部队狀體(提供攻城戰使用)
function PArmyMgr.GetArmyStates()
    local states = {}
    for k,warmy in pairs(PArmyMgr.armylist) do
        states[warmy.data.id] = {areaId = warmy.data.areaId,state = warmy.data.state}
    end
    return states
end

--是否所有部隊处于空闲状态
function PArmyMgr.IsAllArmyIdel()
    local isidle = true
    for k,warmy in pairs(PArmyMgr.armylist) do
        if not warmy:IsIdle() then
            return false
        end
    end
    return isidle
end

--获取玩家单个部队
function PArmyMgr.GetArmyById(id)
    return PArmyMgr.armylist[id]
end

--获取城市上驻扎的部队
function PArmyMgr.GetArmyIdsByCityId(cityId)
    local idlist = {}
    for key, army in pairs(PArmyMgr.armylist) do
        if cityId == army.data.areaId then
            table.insert(idlist,army.data.id)
        end
    end
    return idlist
end

--获取玩家单个部队数据
function PArmyMgr.GetArmyDataById(id)
    local warmy = PArmyMgr.armylist[id]
    if warmy then
        return warmy.data
    end
    return nil
end

--根据ArmyId获取部队数据
function PArmyMgr.GetArmyByArmyId(armyId)
    for key, warmy in pairs(PArmyMgr.armylist) do
        if armyId == warmy.data.armyId then
            return warmy
        end
    end
    return nil
end

--根据ArmyId获取Id
function PArmyMgr.GetIdByArmyId(armyId)
    for key, warmy in pairs(PArmyMgr.armylist) do
        if armyId == warmy.data.armyId then
            return warmy.data.id
        end
    end
    return nil
end

--根据id获取army的pos
function PArmyMgr.GetLocalPos(armyuid)
    armyuid = armyuid or 1

    local warmy = PArmyMgr.armylist[armyuid]
    if warmy then
        return warmy:GetLocalPos()
    else
        return cc.p(0,0)
    end
end

--移动部队
function PArmyMgr.MoveArmy(armydata)
    local fcity = PCityMgr.GetCityById(armydata.fromAreaId)
    local tcity = PCityMgr.GetCityById(armydata.toAreaId)
    if not fcity or not tcity then return end

    local army = PArmyMgr.movelist[armydata.id]
    if not army then
        army = PArmyMgr.GetArmyById(armydata.id)
        if army then
            army.data.way = armydata.way
            if army.data.time ~= 0 then
                PRoadMgr.ArmyArrived(army.data.id, army.data.fcity)
            end
        else
            army = PArmyModel.new(armydata)
            PArmyMgr.movelist[army.data.id] = army
        end
    end
    army:SetMoveData(armydata)
    army.timer           = 0
end

--选中部队
function PArmyMgr.SelectArmy(id)
    for key, army in pairs(PArmyMgr.armylist) do
        if id ~= army.data.id then
            army.data.select = false
            army:SelectArmy(false)
        else
            army.data.select = true
            army:SelectArmy(true)
            PArmyMgr.selarmy = army
        end
    end
end

--获取选中部队状态
function PArmyMgr.GetSelectArmyState()
    if PArmyMgr.selarmy then
        return PArmyMgr.selarmy:GetState()
    end
    return WTag.IDLE
end

--突进部队
function PArmyMgr.DartArmy(army)
    if not army.data.movedart then
        army.data.movedart = true
        local fcity = PRoadMgr.GetCityPos(army.data.fcity)
        local tcity = PRoadMgr.GetCityPos(army.data.tcity)
        local pos   = cc.pSub(tcity, fcity)
        army.data.dir = Utils.GetDir(pos.x, pos.y)
        army:SetArmyState(army.data.dir,PArmyModel.MOVE)
        army:SetDartEffect()
    end
end

--玩家部队是否经过指定点(如宝箱)
function PArmyMgr.IsMeet(point,call)
    for k,army in pairs(PArmyMgr.armylist) do
        local rect = army:GetLocalRect()
        if rect then
            if cc.rectContainsPoint(rect,point) then call() end
        end
    end
end

--指定部队是否经过指定点(如路线点)
function PArmyMgr.IsMeetByArmyId(armyuid,point,call)
    if armyuid == 0 then return end
    local warmy = PArmyMgr.GetArmyById(armyuid)
    local rect = warmy:GetLocalRect()
    if rect then
        if cc.rectContainsPoint(rect,point) then call() end
    end
end


--获取玩家是否在指定的城池
function PArmyMgr.IsArmyInCity(cityId)
    for key, warmy in pairs(PArmyMgr.armylist) do
        if warmy.data.areaId == cityId then 
            return true
        end
    end
    return false
end

--在该城市的部队是否处于待命状态
function PArmyMgr.IsArmyWait(cityId)
    for key, warmy in pairs(PArmyMgr.armylist) do
        if warmy.data.areaId == cityId then 
            return warmy:IsWait()
        end
    end
    return false
end

--判断部队是否是空闲状态
function PArmyMgr.IsArmyIdle(armyId)
    for key, warmy in pairs(PArmyMgr.armylist) do
        if armyId == warmy.data.armyId then
            return warmy:IsIdle()
        end
    end
    return false
end

--部队在一个城市重叠隐藏名字
function PArmyMgr.UpdateMeetArmysName(armyuid)
    local citys = {}
    for key, warmy in pairs(PArmyMgr.armylist) do
        if warmy.data.areaId or (not warmy:IsMoving()) then
            citys[warmy.data.areaId] = citys[warmy.data.areaId] or {}
            table.insert(citys[warmy.data.areaId],warmy)
        else
            warmy:SetNameVisible(true)
        end
    end

    for cityid,warmys in pairs(citys) do
        local cnt = #(warmys)
        if cnt > 1 then
            for i=1,cnt do
                warmys[i]:SetNameVisible(i == cnt)
            end
        elseif cnt == 1 then
            warmys[1]:SetNameVisible(true)
        end
    end
end

--获取部队主将的类型
function PArmyMgr.GetArmyType(tid)
    for key, item in pairs(PArmyMgr.soldiers) do
        if tonumber(item.name) == tid then 
            return item.type
        end
    end
    return 1
end

--获取为上阵的部队(包含解锁)
function PArmyMgr.GetOffArmyId()
    --未上阵的true
    local list = {[1] = true,[2] = true,[3] = true}
    for key, warmy in pairs(PArmyMgr.armylist) do
        list[warmy.data.armyId] = false
    end
    --解锁的true
    list[1] = list[1] and UnLockMgr.GetUnLockState(UnLock.TEAM)
    list[2] = list[2] and UnLockMgr.GetUnLockState(UnLock.TEAM2)
    list[3] = list[3] and UnLockMgr.GetUnLockState(UnLock.TEAM3)

    local temp = {}
    for armyId,v in ipairs(list) do
        if v == true then
            table.insert(temp,armyId)
        end
    end
    return temp
end

--加载英雄资源
function PArmyMgr.LoadRes()
    if PArmyMgr.armylist then
        for key, warmy in pairs(PArmyMgr.armylist) do
            warmy:LoadRes()
        end
    end
    if PArmyMgr.movelist then
        for key, warmy in pairs(PArmyMgr.movelist) do
            warmy:LoadRes()
        end
    end
    PHandMgr.LoadRes()
    WPoolMgr.LoadRes()
end

--加载英雄资源
function PArmyMgr.FreeRes()
    if PArmyMgr.armylist then
        for key, warmy in pairs(PArmyMgr.armylist) do
            warmy:FreeRes()
        end
    end
    if PArmyMgr.movelist then
        for key, warmy in pairs(PArmyMgr.movelist) do
            warmy:FreeRes()
        end
    end
    PHandMgr.FreeRes()
    WPoolMgr.FreeRes()
end

--召唤第一支部队军团到达指定城池
function PArmyMgr.ConveneFirstArmy(areaId)
    local warmy = PArmyMgr.GetArmyByArmyId(1)
    if warmy ~= nil then
        if warmy.data.areaId == areaId or warmy:IsMoving() == true then
            return 0
        else
            Network.Send_B("campWorld@moveTo", {armyId = 1,areaId = areaId}, function() end)
            return 5
        end 
    end
end

return PArmyMgr
