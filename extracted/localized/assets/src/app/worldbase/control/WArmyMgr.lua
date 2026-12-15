--部队管理
--Army:Army模型 ArmyData:是Army的数据源

WArmyMgr = WArmyMgr or {}
WArmyMgr.__name = "WArmyMgr"

function WArmyMgr.Init()
    --我的部队列表<WArmyModel>
    WArmyMgr.armylist = {}
    --其他移动的部队<WArmyModel>
    WArmyMgr.movelist = {}
    --选中军团
    WArmyMgr.selarmy  = nil
    --当前玩家是否军团长
    WArmyMgr.meLeader = false
    WArmyMgr.leaderId = nil
    --soldier
    WArmyMgr.soldiers = Config.GetData("soldier")
end

function WArmyMgr.Free()
    WArmyMgr.FreeArmyList()
    WNpcMgr.Free()
    WArmyMgr.meLeader = false
    WArmyMgr.leaderId = nil
    WArmyMgr.soldiers = nil
end

function WArmyMgr.Start()
end

function WArmyMgr.Over()
    WArmyMgr.FreeArmyList()
    WNpcMgr.Over()
end

--时间更新
function WArmyMgr.Update(delta)
    local dis = 2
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
        local flashPosInfo = {road = army.data.road,idx = math.max(1,cur - dis),["per"] = per}
        army:UpdatePos(pos,true,flashPosInfo,army.data.time)
        if dir ~= army.data.dir then
            army.data.dir = dir
            army:SetArmyState(dir, WArmyModel.MOVE)
        end
        WZdrwMgr.OnArmyMove(army.data.uuid,pos)
        return true
    end
    for key, army in pairs(WArmyMgr.armylist) do
        if army.data.time > 0 then
            if army.data.way == "DART" then
                WArmyMgr.DartArmy(army)
            else
                if not ArmyMoving(army, delta) then
                    army:UpdatePos(army.data.road[#army.data.road],true,{},-1)
                    army.data.time    = 0
                    army.data.timeper = 0
                    army.data.dir     = 5
                    WRoadMgr.ArmyArrived(army.data.id, army.data.tcity)
                end
            end
        end
    end

    local templist = {}
    for key, army in pairs(WArmyMgr.movelist) do
        if not ArmyMoving(army ,delta) then
           table.insert(templist,key)
        end
    end

    for idx,key in pairs(templist) do
        local warmy = WArmyMgr.movelist[key] 
        if warmy then
            warmy.timer = warmy.timer + delta
            if warmy.timer > 0.5 then
                warmy:Free()
                warmy.timer = 0
                WArmyMgr.movelist[key] = nil
            end
        end
    end
end

--移动地图
function WArmyMgr.UpdatePos()
    for key, army in pairs(WArmyMgr.armylist) do
        army:UpdatePos(nil,false)
    end
    for key, army in pairs(WArmyMgr.movelist) do
        army:UpdatePos(nil,false)
    end
end

--玩家部队初始化
function WArmyMgr.InitArmyList(armylist)
    WArmyMgr.FreeArmyList()
    local lastarmy = nil
    for var, armydata in pairs(armylist) do
        armydata.isplayer = true
        local army = WArmyModel.new(armydata)
        army:UpdatePos(nil,false)
        WArmyMgr.armylist[armydata.id] = army
        if army.data.state == WTag.UNIT_MOVE then
           WArmyMgr.MoveArmy(armydata)
        end
        lastarmy = armydata
    end
    WArmyMgr.UpdateMeetArmysName(lastarmy.id)
    WNpcMgr.Start()
end

function WArmyMgr.FreeArmyList()
    if WArmyMgr.armylist then
        for k,warmy in pairs(WArmyMgr.armylist) do
            warmy:Free()
        end
    end
    WArmyMgr.armylist = {}

    if WArmyMgr.movelist then
        for k,army in pairs(WArmyMgr.movelist) do
            army:Free()
        end
    end
    WArmyMgr.movelist = {}
end

--更新部队状态
function WArmyMgr.UpdateArmysState(pushmsg)
    local state,armydata = pushmsg.state,pushmsg.data

    --非世界页面NPC和其他玩家UI不显示
    if PageMgr.IsInWldOrCrsMgr() == false then
        if armydata.type == WTag.UNIT_NPC or (armydata.playerId ~= nil and armydata.playerId ~= PlayerData.id) then
            return
        end
    end

    --如果是玩家部队
    if armydata.type == 101 then
        local army = WArmyMgr.GetArmyById(armydata.id)
        if army then
            army:PushArmyData(armydata)
            army:CheckFriendTip()
            army:CheckDragView()
            army:CheckSpeedEffect()            
        end
        WArmyMgr.UpdateMeetArmysName(armydata.id)

        if WTag.UNIT_MOVE ~= armydata.state then
            if army then
                army:SetArmyState(5, WArmyModel.IDLE)
                army.data.way = WTag.WAY_IDLE
                army.data.dir = 5
                army:SelectArmy(army.data.select)

                if WTag.UNIT_IDLE == armydata.state then
                    if 0 ~= armydata.time then
                        WRoadMgr.ArmyArrived(army.data.id, army.data.areaId)
                    end
                else
                    WRoadMgr.ArmyArrived(armydata.id, armydata.areaId)
                end
                army:SetArmyIdle(armydata.areaId)
                army.data.movedart = false
            end
        end

        if WArmyMgr.selarmy and WArmyMgr.selarmy.data.id == armydata.id then
            WMiniMgr.UpdateArmyMark(WArmyMgr.selarmy.data.id,WArmyMgr.selarmy:GetLocalPos())
        end

        local pos = WArmyMgr.GetLocalPos(armydata.id)
        WMidMapMgr.UpdateMyArmy(armydata.id,pos)
        WRwjxMgr.CheckRwjx()
    end

    if armydata.state == WTag.UNIT_MOVE then
        WArmyMgr.MoveArmy(armydata)
    end
end

function WArmyMgr.UpdateArmysColiseumRank( datas )
    local rank = datas.rank
    local armys = {}
    for i=1,#datas.armys do
        local army_data =  datas.armys[i]
        local id = army_data.id
        armys[#armys + 1] = WArmyMgr.GetArmyById(id)
    end

    for i=1,#armys do
        local warmy = armys[i]
        warmy:UpdateColiseumRank(rank)
    end
end

--更新部队血量
function WArmyMgr.UpdateArmyHP(data)
    local army = WArmyMgr.GetArmyById(data.id)
    if army then
        army:UpdateArmyHP(data.maxHp,data.hp)
        WHandMgr.UpdateArmyHp(data)
    end
end

--更新部队军团
function WArmyMgr.UpdateLegionUnits(data)
    if table.nums(data.legionUnitList) == 0 then
       return 
    end
    for k,legion in pairs(data.legionUnitList) do
        local army = WArmyMgr.GetArmyById(legion.unitId)
        if army then
            WJtxtMgr.RecordArea(legion)
            army.data:UpdateLegionData(data.isLeader,data)
            army:UpdateLegionName(army.data)
        end
    end
    for key, army in pairs(WArmyMgr.armylist) do
        WArmyMgr.meLeader = army.data.legionLead
        WArmyMgr.leaderId = army.data.legionType
        WJtxtMgr.LegionLeaderChange(WArmyMgr.meLeader)
        return
    end
end

--获取玩家部队列表
function WArmyMgr.GetArmyList()
    return WArmyMgr.armylist
end

--获取玩家部队狀體(提供攻城戰使用)
function WArmyMgr.GetArmyStates()
    local states = {}
    for k,warmy in pairs(WArmyMgr.armylist) do
        states[warmy.data.id] = {areaId = warmy.data.areaId,state = warmy.data.state}
    end
    return states
end

--是否所有部隊处于空闲状态
function WArmyMgr.IsAllArmyIdel()
    local isidle = true
    for k,warmy in pairs(WArmyMgr.armylist) do
        if not warmy:IsIdle() then
            return false
        end
    end
    return isidle
end

--获取玩家单个部队
function WArmyMgr.GetArmyById(id)
    return WArmyMgr.armylist[id]
end

--获取城市上驻扎的部队
function WArmyMgr.GetArmyIdsByCityId(cityId)
    local idlist = {}
    for key, army in pairs(WArmyMgr.armylist) do
        if cityId == army.data.areaId then
            table.insert(idlist,army.data.id)
        end
    end
    return idlist
end

--当前玩家是否是军团长
function WArmyMgr.GetMeLeader()
    return WArmyMgr.meLeader
end

--获取军团令的ID
function WArmyMgr.GetLeaderId()
    return WArmyMgr.leaderId
end

--获取玩家单个部队数据
function WArmyMgr.GetArmyDataById(id)
    local warmy = WArmyMgr.armylist[id]
    if warmy then
        return warmy.data
    end
    return nil
end

--根据ArmyId获取Id
function WArmyMgr.GetIdByArmyId(armyId)
    for key, warmy in pairs(WArmyMgr.armylist) do
        if armyId == warmy.data.armyId then
            return warmy.data.id
        end
    end
    return nil
end

--获取跨服国战分配的势力
function WArmyMgr.GetCrossForce()
    local force = nil
    for key, warmy in pairs(WArmyMgr.armylist) do
        return warmy.data.force
    end
    return nil
end

--根据id获取army的pos
function WArmyMgr.GetLocalPos(armyuid)
    armyuid = armyuid or 1

    local warmy = WArmyMgr.armylist[armyuid]
    if warmy then
        return warmy:GetLocalPos()
    else
        return cc.p(0,0)
    end
end

--移动部队
function WArmyMgr.MoveArmy(armydata)
    local fcity = WCityMgr.GetCityById(armydata.fromAreaId)
    local tcity = WCityMgr.GetCityById(armydata.toAreaId)
    if not fcity or not tcity then return end

    local army = WArmyMgr.movelist[armydata.id]
    if not army then
        army = WArmyMgr.GetArmyById(armydata.id)
        if army then
            army.data.way = armydata.way
            if army.data.time ~= 0 then
                WRoadMgr.ArmyArrived(army.data.id, army.data.fcity)
            end
        else
            army = WArmyModel.new(armydata)
            WArmyMgr.movelist[army.data.id] = army
        end
    end
    army:SetMoveData(armydata)
    army.timer           = 0
end

--选中部队
function WArmyMgr.SelectArmy(id)
    for key, army in pairs(WArmyMgr.armylist) do
        if id ~= army.data.id then
            army.data.select = false
            army:SelectArmy(false)
        else
            army.data.select = true
            army:SelectArmy(true)
            WArmyMgr.selarmy = army
        end
    end
end

--玩家的部队离开Team
function WArmyMgr.OnArmyTeamInOut(state)
    local visible = state == WTag.JOIN_TEAM and true or false
    for k,warmy in pairs(WArmyMgr.armylist) do
        warmy.data:UdpateTeamTp()
        warmy:SetTeamVisible(visible)
    end
end

--获取选中部队状态
function WArmyMgr.GetSelectArmyState()
    if WArmyMgr.selarmy then
        return WArmyMgr.selarmy:GetState()
    end
    return WTag.IDLE
end

--突进部队
function WArmyMgr.DartArmy(army)
    if not army.data.movedart then
        army.data.movedart = true
        local fcity = WRoadMgr.GetCityPos(army.data.fcity)
        local tcity = WRoadMgr.GetCityPos(army.data.tcity)
        local pos   = cc.pSub(tcity, fcity)
        army.data.dir = Utils.GetDir(pos.x, pos.y)
        army:SetArmyState(army.data.dir,WArmyModel.MOVE)
        army:SetDartEffect()
        Utils.Delay(function ()
            WBoxMgr.CheckOpenBox()
        end,1)
    end
end

--玩家部队是否经过指定点(如宝箱)
function WArmyMgr.IsMeet(point,call)
    for k,army in pairs(WArmyMgr.armylist) do
        local rect = army:GetLocalRect()
        if rect then
            if cc.rectContainsPoint(rect,point) then call() end
        end
    end
end

--指定部队是否经过指定点(如路线点)
function WArmyMgr.IsMeetByArmyId(armyuid,point,call)
    if armyuid == 0 then return end
    local warmy = WArmyMgr.GetArmyById(armyuid)
    if warmy ~= nil then
        local rect = warmy:GetLocalRect()
        if rect then
            if cc.rectContainsPoint(rect,point) then call() end
        end
    end
end


--获取玩家是否在指定的城池
function WArmyMgr.IsArmyInCity(cityId)
    for key, warmy in pairs(WArmyMgr.armylist) do
        if warmy.data.areaId == cityId then 
            return true
        end
    end
    return false
end

--在该城市的部队是否处于待命状态
function WArmyMgr.IsArmyWait(cityId)
    for key, warmy in pairs(WArmyMgr.armylist) do
        if warmy.data.areaId == cityId then 
            return warmy:IsWait()
        end
    end
    return false
end

--部队在一个城市重叠隐藏名字
function WArmyMgr.UpdateMeetArmysName(armyuid)
    local citys = {}
    for key, warmy in pairs(WArmyMgr.armylist) do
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
function WArmyMgr.GetArmyType(tid)
    for key, item in pairs(WArmyMgr.soldiers) do
        if tonumber(item.id) == tid then 
            return item.type
        end
    end
    return 1
end

--获取为上阵的部队(包含解锁)
function WArmyMgr.GetOffArmyId()
    --未上阵的true
    local list = {[1] = true,[2] = true,[3] = true}
    for key, warmy in pairs(WArmyMgr.armylist) do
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

function WArmyMgr.RefreshBuff( force_arr )
    if not WArmyMgr.armylist then
        return
    end

    for id,warmy in pairs(WArmyMgr.armylist) do
        if force_arr[warmy.data.force] then
            local data = WBuffMgr.GetBuffByForceId(warmy.data.force)
            warmy:SetBuff(data)
        end
    end
end

--加载英雄资源
function WArmyMgr.LoadRes()
    if WArmyMgr.armylist then
        for key, warmy in pairs(WArmyMgr.armylist) do
            warmy:LoadRes()
        end
    end
    if WArmyMgr.movelist then
        for key, warmy in pairs(WArmyMgr.movelist) do
            warmy:LoadRes()
        end
    end
    WHandMgr.LoadRes()
    WPoolMgr.LoadRes()
end

--加载英雄资源
function WArmyMgr.FreeRes()
    if WArmyMgr.armylist then
        for key, warmy in pairs(WArmyMgr.armylist) do
            warmy:FreeRes()
        end
    end
    if WArmyMgr.movelist then
        for key, warmy in pairs(WArmyMgr.movelist) do
            warmy:FreeRes()
        end
    end
    WHandMgr.FreeRes()
    WPoolMgr.FreeRes()
end
return WArmyMgr
