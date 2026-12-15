local CityBattleScheduler = class("CityBattleScheduler", BattleCls.CBMScheduler)

function CityBattleScheduler:Start(data, cityId)
    BMPlayerFactory.RegisterAct(BattleConstants.BMActType.CITY_BATTLE_END, BattleCls.CCityBattlePlayerBattleEnd)
    BMPlayerFactory.RegisterAct(BattleConstants.BMActType.CITY_BATTLE_OCCUPY_CD, BattleCls.CCityBattlePlayerOccupyCD)

    BattleCls.CBMScheduler.Start(self, data)
    
    self.cityId = cityId
    self.cityName = WCityMgr.citylist[self.cityId].data.name
    self.cityForce = data["defForceId"]

    self.battleId = data["battleId"]

    self.queues = {}
    self.queues[BattleConstants.Side.ATT] = {}
    self.queues[BattleConstants.Side.ATT].pageTotal = 0
    self.queues[BattleConstants.Side.ATT].armies = {}
    self.queues[BattleConstants.Side.DEF] = {}
    self.queues[BattleConstants.Side.DEF].pageTotal = 0
    self.queues[BattleConstants.Side.DEF].armies = {}

    self.forceMap = {}
    self.forceMap[BattleConstants.Side.ATT] = {}
    self.forceMap[BattleConstants.Side.ATT].num = data["attUnitCount"] or 0
    self.forceMap[BattleConstants.Side.ATT].forces = {}
    for force, num in pairs(data["attForceMap"] or {}) do
        self.forceMap[BattleConstants.Side.ATT].forces[tonumber(force)] = num
    end
    self.forceMap[BattleConstants.Side.DEF] = {}
    self.forceMap[BattleConstants.Side.DEF].num = data["defUnitCount"] or 0
    self.forceMap[BattleConstants.Side.DEF].forces = {}
    if self.forceMap[BattleConstants.Side.DEF].num > 0 then
        self.forceMap[BattleConstants.Side.DEF].forces[self.cityForce] = self.forceMap[BattleConstants.Side.DEF].num
    end

    local bg = display.newModule()
    bg:SetFileInfo("Data/Art/UI_new/bg/city_battle_terrains.module")
    bg:SetModule(tostring(WCityMgr.citylist[self.cityId].data.terrain))
    bg:SetAnchorPoint(cc.p(0.5, 0.5))

    BattleStage.SetBG(bg, 1.06, true)

    if self.forceMap[BattleConstants.Side.ATT].num > 0 then
        self.cityState = BattleConstants.BMCityState.FIGHT
        self.autoFixPushMessageEnabled = true
        
        AudioMgr.PlayMusic(AudioMgr.MusicType.BattleBg)

        if ValueModify.GetValue(ValueModify.type.player_lv) <= UnLockMgr.FTIP_LEVEL and self.forceMap[BattleConstants.Side.DEF].num > 0 then
            if self.cityForce ~= PlayerData.force then
                CityBattleUI.ShowBattleTip(BattleConstants.Side.DEF)
            else
                CityBattleUI.ShowBattleTip(BattleConstants.Side.ATT)
            end
        end

    else
        self.cityState = BattleConstants.BMCityState.NONE
        self.autoFixPushMessageEnabled = false
    end

    self.heroStates = {}

    CityBattleUI.UpdateBattleInfo()

    CityBattleUI.UpdateQueueNum(BattleConstants.Side.ATT)
    CityBattleUI.UpdateQueueNum(BattleConstants.Side.DEF)

    if data["occupyCd"] and data["occupyCd"] > 0 then
        local act = BattleCls.CCityBattleActOccupyCD.new()
        act:Init({
            ["type"] = "OCCUPY_CD", ["occupyCd"] = data["occupyCd"],
            ["attName"] = data["attName"], ["attPic"] = data["attPic"], ["attForceId"] = data["attForceId"]
        })
        self:PushAct(act)
    end

    self.troopFriendDelaycalls = {}
end

function CityBattleScheduler:End()
    BattleMacroMgr.StopWatchCityBattle()

    self.cityState = nil
    self.heroStates = nil

    self.queues = nil
    self.forceMap = nil
    self.cityForce = nil

    self.cityId = nil
    self.battleId = nil

    for armyId, delayCall in pairs(self.troopFriendDelaycalls) do
        DelayCallMgr.CancelDelayCall(delayCall)
    end
    self.troopFriendDelaycalls = nil

    BattleCls.CBMScheduler.End(self)
end

function CityBattleScheduler:OnHeroStateChanged(heroStates)
    for id, hero in pairs(heroStates) do
        self.heroStates[id] = hero
    end

    if BattleConstants.BMCityState.FIGHT ~= self.cityState then
        local cityState
        for id, hero in pairs(self.heroStates) do
            if hero.areaId == self.cityId then
                if WTag.UNIT_WAIT == hero.state then
                    cityState = BattleConstants.BMCityState.WAIT
                    break
                end
            end
        end

        if BattleConstants.BMCityState.WAIT ~= cityState then
            cityState = BattleConstants.BMCityState.PEACE
        end

        if self.cityState ~= cityState then
            self.cityState = cityState
            if BattleConstants.BMCityState.PEACE == self.cityState then
                self:HideDefTroops_()
            elseif BattleConstants.BMCityState.WAIT == self.cityState then
                self:ShowDefTroops_()
            end

            CityBattleUI.UpdateBattleInfo()

            CityBattleUI.UpdateQueueNum(BattleConstants.Side.ATT)
            CityBattleUI.UpdateQueueNum(BattleConstants.Side.DEF)
        end
    end
end

function CityBattleScheduler:OnBattleStarted(data)
    if BattleConstants.BMCityState.PEACE == self.cityState then
        self:ShowDefTroops_()
    end

    self.cityState = BattleConstants.BMCityState.FIGHT
    self.autoFixPushMessageEnabled = true

    AudioMgr.PlayMusic(AudioMgr.MusicType.BattleBg)

    CityBattleUI.UpdateBattleInfo()

    if ValueModify.GetValue(ValueModify.type.player_lv) <= UnLockMgr.FTIP_LEVEL then
        if self.cityForce ~= PlayerData.force then
            CityBattleUI.ShowBattleTip(BattleConstants.Side.DEF)
        else
            CityBattleUI.ShowBattleTip(BattleConstants.Side.ATT)
        end
    end

    self.forceMap[BattleConstants.Side.ATT].num = data["attUnitCount"]
    self.forceMap[BattleConstants.Side.ATT].forces = {}
    for force, num in pairs(data["attForceMap"] or {}) do
        self.forceMap[BattleConstants.Side.ATT].forces[tonumber(force)] = num
    end

    BattleMacroMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, {BattleConstants.Side.ATT})

    BattleMacroMgr.troopMgr:OnBattleStarted(data)
end

function CityBattleScheduler:OnTroopFriendTip(armyData, tipType)
    if nil ~= self.troopFriendDelaycalls[armyData.armyId] then
        DelayCallMgr.CancelDelayCall(self.troopFriendDelaycalls[armyData.armyId])
        self.troopFriendDelaycalls[armyData.armyId] = nil
    end

    local targetTroopEntity
    local function FindTroop()
        for _, troopEntity in pairs(BattleMacroMgr.troopMgr.troopEntities) do
            if troopEntity:GetData().uniqueId == PlayerData.uniqueId and troopEntity:GetData().armyId == armyData.armyId then
                targetTroopEntity = troopEntity
                break
            end
        end
    end

    if WTag.BATTLE_FIGHT ~= tipType then
        self.troopFriendDelaycalls[armyData.armyId] = DelayCallMgr.DelayCall(function()
            self.troopFriendDelaycalls[armyData.armyId] = nil

            local tip = wolf.TranslateMgr:GetInstance():GetText("city_battle_troop_tip_" .. tipType)

            FindTroop()
            if targetTroopEntity then
                targetTroopEntity:GetDisplay():HeroDialog(tip)
            else
                if armyData.force == self.cityForce then
                    CityBattleUI.ShowTroopFriendTip(BattleConstants.Side.DEF, armyData.mainGeneralName, tip)
                else
                    CityBattleUI.ShowTroopFriendTip(BattleConstants.Side.ATT, armyData.mainGeneralName, tip)
                end
            end
        end, 1)

    else
        FindTroop()
        if targetTroopEntity then
            targetTroopEntity:GetDisplay():HeroShutUp()
        end
    end
end

function CityBattleScheduler:PushAct(act)
    local i = 1
    while nil ~= self.acts[i] and BattleConstants.BMActType.CITY_BATTLE_END == self.acts[i].type do
        i = i + 1
    end

    table.insert(self.acts, i, act)

    self.ratioLvCur = self.ratioLvCur + 1
    BattleMgrCur.SetBattleRatio(BattleConfig.DEFAULT_RATIO * (self.ratioLvTable[self.ratioLvCur] or self.ratioLvTable[#self.ratioLvTable]))
end

function CityBattleScheduler:CheckRunable_(act)
    if BattleConstants.BMActType.CITY_BATTLE_END == act.type then
        local fightPerformer = BattleMacroMgr.GetTroopMgr():GetFightPerformer(act.battleId)
        if 1 == act.resultData["battleResult"] then
            return nil == fightPerformer.troopEntities[BattleConstants.Side.DEF]
        elseif 2 == act.resultData["battleResult"] then
            return nil == fightPerformer.troopEntities[BattleConstants.Side.ATT]
        else
            return false
        end
    
    else
        return BattleCls.CBMScheduler.CheckRunable_(self, act)
    end
end

function CityBattleScheduler:CheckPushData(data)
    return data["battleId"] == self.battleId
end

function CityBattleScheduler:FixPushMessage()
    self.pushFixingCallingsNum = self.pushFixingCallingsNum + 1

    BattleMacroMgr.FixCityBattlePushMessage(self.battleId, self.pushIdxCur,
        function(data)
            self.pushFixingCallingsNum = self.pushFixingCallingsNum - 1
    
            if nil == data["battleState"] then
    
            elseif "PROCESS" == data["battleState"] then
                if 0 == data["messageFixedNum"] then
                else
                end
            
            elseif "MAX" == data["battleState"] then
                BattleMacroMgr.Restart()
            
            elseif "END" == data["battleState"] then
                if nil ~= data["battleEndMessage"] then
                    self.finishingImmediately = true
                    self:HandleBattleEndData(data["battleEndMessage"][1])
                else
                    PageMgr.CloseMgr()
                end
            end
        end)
end

function CityBattleScheduler:HandleWaitCountData(data)
    self:CheckPushMessageIdxAndHandleData_(data, function(data)
        local sides = {}
    
        if nil ~= data["attCount"] then
            self.forceMap[BattleConstants.Side.ATT].num = data["attCount"]
            self.forceMap[BattleConstants.Side.ATT].forces = {}
            for force, num in pairs(data["attForceMap"]) do
                self.forceMap[BattleConstants.Side.ATT].forces[tonumber(force)] = num
            end
    
            table.insert(sides, BattleConstants.Side.ATT)
        end
    
        if nil ~= data["defCount"] then
            self.forceMap[BattleConstants.Side.DEF].num = data["defCount"]
            if self.forceMap[BattleConstants.Side.DEF].num <= 0 then
                self.forceMap[BattleConstants.Side.DEF].forces = {}
            else
                if data["defCount"] > 0 then
                    self.forceMap[BattleConstants.Side.DEF].forces[self.cityForce] = data["defCount"]
                else
                    self.forceMap[BattleConstants.Side.DEF].forces[self.cityForce] = nil
                end
            end
    
            table.insert(sides, BattleConstants.Side.DEF)
        end
    
        BattleMacroMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, sides)
    end)
end

function CityBattleScheduler:HandleBattleEndData(data)
    local function DoHandleBattleEndData(data)
        local act = BattleCls.CCityBattleActBattleEnd.new()
        act:Init(data)
        self:PushAct(act)
    end
    
    if true == finishingImmediately then
        DoHandleBattleEndData(data)
    else
        self:CheckPushMessageIdxAndHandleData_(data, DoHandleBattleEndData)
    end

    BattleCls.CBMScheduler.HandleBattleEndData(self, data)
end

------------------------------------------------------------------

function CityBattleScheduler:HandleBattleQueueData(side, pageNo, data)
    local armyInQueue = nil
    
    self.queues[side].pageTotal = data["allPage"]
    
    local idx = data["allPage"] * BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE + 1
    local len = #self.queues[side].armies
    for i = idx, len do
         self.queues[side].armies[i] = nil
    end
    
    idx = (data["pageNo"] - 1) * BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE + 1
    for i = idx, idx + BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE do
        self.queues[side].armies[i] = nil
    end
    
    idx = (data["pageNo"] - 1) * BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE + 1
    for _, armyInfo in pairs(data["unitList"]) do
        armyInQueue = BattleCls.CArmyInQueue.new()
        armyInQueue:Init(armyInfo)
        self.queues[side].armies[idx] = armyInQueue
        idx = idx + 1
    end
end

function CityBattleScheduler:HandleOccupyCDData(data)
    self:CheckPushMessageIdxAndHandleData_(data, function(data)
        local act = BattleCls.CCityBattleActOccupyCD.new()
        act:Init(data)
        self:PushAct(act)
    end)
end

function CityBattleScheduler:GetOccupierInfo()
    local fightPerformer = BattleMacroMgr.GetTroopMgr():GetFightPerformer(self.battleId)
    local troopEntity = nil
    if nil == fightPerformer then
        troopEntity = self.queues[BattleConstants.Side.ATT][1]
    else
        troopEntity = fightPerformer.attTroopEntity
    end

    assert(nil ~= troopEntity)

    local troop = troopEntity:GetData()
    return {
        playerName = troop.troopName,
        playerPic = "",
        forceId = troop.forceId,
    }
end

function CityBattleScheduler:HandleOccupyCDRemoveData(data)
    self:CheckPushMessageIdxAndHandleData_(data, function(data)
        local act = nil
        for i = #self.acts, 1, -1 do
            act = self.acts[i]
            if BattleConstants.BMActType.CITY_BATTLE_OCCUPY_CD == act.type then
                table.remove(self.acts, i)
            end
        end
    
        local occupyCDPlayers = {}
        for act, player in pairs(self.players) do
            if iskindof(player, "CityBattlePlayerOccupyCD") then
                table.insert(occupyCDPlayers, player)
            end
        end
        for _, player in pairs(occupyCDPlayers) do
            player:RemoveCD()
        end
    end)
end

function CityBattleScheduler:HideDefTroops_()
    for _, troopEntity in pairs(BattleMacroMgr.troopMgr:GetAllTroopEntities()) do
        if BattleConstants.Side.DEF == troopEntity:GetSide() then
            troopEntity:GetDisplay():Hide()
            troopEntity:GetUI():Hide()
        end
    end
end

function CityBattleScheduler:ShowDefTroops_()
   for _, troopEntity in pairs(BattleMacroMgr.troopMgr:GetAllTroopEntities()) do
        if BattleConstants.Side.DEF == troopEntity:GetSide() then
            troopEntity:GetDisplay():Show()
            troopEntity:GetUI():Show()

            troopEntity:JoinBattle(BattleConstants.BMTroopInOutWay.MOVE)
        end
    end
end

return CityBattleScheduler