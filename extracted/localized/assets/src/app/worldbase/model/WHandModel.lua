WHandModel = class("WHandModel")
function WHandModel:ctor(armydata)
    --部队数据
    self.data    = armydata
    --部队Id
    self.id      = armydata.id
    --部队ArmyId
    self.armyId  = armydata.armyId
    --部队状态
    self.state   = armydata.state
    --部队头像
    self.mainGeneralPic = armydata.mainGeneralPic
    --部队名字
    self.mainGeneralName= armydata.mainGeneralName
    --拖动
    self.isdrag  = false
    --生死
    self.islive  = false
    --是否调兵
    self.iscall  = false
    --预览移动
    self.premove = nil
    --预览策略
    self.prestg  = false
    --菜单状态
    self.isopen  = false
    --菜单点击
    self.isclick = false
    --攻城战城市Id
    self.bmcity  = nil

    --撤退的城市
    self.retreat_citys    = {}
    --突进的城市
    self.dart_citys       = {}
    --不可突进的据点
    self.disdart_citys    = {}
    --不可撤退的据点
    self.disretreat_citys = {}
     --策略统计
    self.strategy         = {}

    --移动到上一个城市
    self.lastcity         = nil
    --菜单状态
    self.mainuistate      = true


    self.view = WPoolMgr.BorrowHand()
    self:InitPos()
    self:InitArmy()
    self:InitEvt()
end

function WHandModel:Start()
end

function WHandModel:Over()
    self.retreat_citys    = nil
    self.dart_citys       = nil
    self.disdart_citys    = nil
    self.disretreat_citys = nil
    self.strategy         = nil
    self.data             = nil
    self.id               = nil
    self.armyId           = nil
    self.state            = nil
    self.mainGeneralPic   = nil
    self.isdrag           = nil
    self.iscall           = nil
    self.premove          = nil
    self.prestg           = nil
    self.isopen           = nil
    self.isclick          = nil
    self.drawline         = nil
end

function WHandModel:Free()
    self:Over()
    -- if self.warmy then
    --     self.warmy = nil
    -- end
    if self.warmyTemp then
        self.warmyTemp:Free(true)
        self.warmyTemp = nil
    end
    if self.view then
        self.view:FreeLine()
        WPoolMgr.ReturnHand(self.view)
        self.view = nil
    end
end

function WHandModel:InitPos()
    self.view:SetLocalPos(WHandPos[self.armyId]) 
end

--初始化事件
function WHandModel:InitEvt()
    self.maparmy = WArmyMgr.GetArmyById(self.id)
    local function OnTouchArmy()
        if GuideMgr.IsCompleteSSDC() == true then
            self:OnTouchArmy()
        end
    end
    local function OnDragStart(event)
        self.isdrag = true
        if self.mainuistate then
            self.mainuistate = false
            WorldMgr.SetUIVisible(false)
        end
        self:OnSelectArmy(self.id)
        self.warmyTemp:SetVisible(true)
        WMenuMgr.SetVisible(false)
        self:ShowLine(self.maparmy:GetLocalPos())
        
        if self.isdrag and self.warmy:IsLevying() then
            MessageInfo.ShowMsgNormal("world_info_mubingzhong")
            return
        end
        if not self.warmy:IsLive() then
            MessageInfo.ShowMsgError("world_hint_nohp")
            return
        end

        self:MeetCity(event,self.warmy.data.id)
        self:ShowStrategy()
    end 

    local function OnDragOver(event)
        self.mainuistate = true
        self:CloseLine()
        -- WViewMgr.MindNd:Show()
        self.warmyTemp:SetVisible(false)
        self.prestg = false
        
        if self.premove and not self.iscall then
            self.iscall = true
            WHandMgr.ConveneUnit(self.warmy,self.premove,function()
                self.iscall = false
                self.premove = nil
            end)
        end

        --策略执行
        if self.isdrag then 
            self.isdrag = false
            WCityMgr.ClearStrategy()
            WDragMgr.CloseDrag(true) 
            WorldMgr.SetUIVisible(true)
        end

        if self.strategy and self.strategy.action then
            WHandMgr.StrategyUnit(self.strategy.action,self.warmy,self.strategy.areaId)
        end
        self.strategy = {}
        WRoadMgr.ClearRCicle(self.warmy.data.id)
    end 
    self.view:AddIconEvt(OnTouchArmy,OnDragStart,OnDragOver)

    --召集
    local function OnCall(evt)
        WHandMgr.ConveneUnit(self.warmy,{armyId = self.warmy.data.armyId, areaId = self.bmcity},function()
            self:CloseMenu()
        end)
    end 
    --停止
    local function OnStop(evt)
        WHandMgr.StopUnit(self.id,self.warmy.data.armyId,function ()
            self:CloseMenu()
        end)
    end 
    --上阵
    local function OnLine(evt)
        WHandMgr.OnLine(self.warmy.data.armyId,function ()
            self:CloseMenu()
        end)
    end 
    --观战
    local function OnWatch(evt)
        --战斗内友情提示需要
        local tp = nil
        if self.warmy:IsDueling() then
            if WGroupMgr.IsInWld() == true then
                tp = BattleConstants.BattleType.WorldDuel
            elseif WGroupMgr.IsInCrs() == true then
                tp = BattleConstants.BattleType.CrossWorldDuel
            elseif WGroupMgr.IsInEpt() == true then
                tp = BattleConstants.BattleType.CrossExpeditionWorldDuel
            elseif WGroupMgr.IsInCFT() == true then
                tp = BattleConstants.BattleType.CrossConfrontationWorldDuel
                CFTMsgMgr.AddHoldGroup()
            end
            local battleId = self.warmy.data.battleId
            WGroupMgr.LeaveWldGroup()
            PageMgr.EnterScene("BattleScene", Common.Pack(battleId, nil, nil, tp))
        else
            local battleId = self.warmy.data.battleId
            if WGroupMgr.IsInWld() == true then
                tp = BattleConstants.BattleType.World
            elseif WGroupMgr.IsInCrs() == true then
                tp = BattleConstants.BattleType.CrossWorld
            elseif WGroupMgr.IsInEpt() == true then
                tp = BattleConstants.BattleType.CrossExpeditionWorld
            elseif WGroupMgr.IsInCFT() == true then
                tp = BattleConstants.BattleType.CrossConfrontationWorld
                CFTMsgMgr.AddHoldGroup()
            end
            
            WGroupMgr.LeaveWldGroup()
            PageMgr.EnterScene("BattleScene", Common.Pack(battleId, nil, nil, tp))
        end
    end 
    --出击
    local function OnAtk(evt)
        self:OnTipEvt(WTag.TIP_ATK,self.warmy.data.id,false)
        if self.view.atkbtn:IsUIForbid() then
            MessageInfo.ShowMsgError("world_info_wufachuji")
            return 
        end
        WHandMgr.AtkArmy(self.warmy.data.armyId,function()
            self:CloseMenu()
        end)
    end 
    --幻影
    local function OnDupl(evt)
        if self.view.duplbtn:IsUIForbid() then
            MessageInfo.ShowMsgError("world_info_wufahuanying")
            return 
        end
        local freetime = tonumber(ValueModify.GetValue(ValueModify.type.free_jiebing))
        if freetime == 0 then
            local usertimes = ValueModify.GetValue(ValueModify.type.use_jiebing_timers)
            local maxtimers = ValueModify.GetValue(ValueModify.type.max_jiebing_timers)
            print("dupl:"..freetime.." "..usertimes.." "..maxtimers)
            if usertimes < maxtimers then
                print("dupl:show cost diamond")
                CostLimitMgr.CostDiamond(CostLimitMgr.Type.HeroGhost, 40, function()
                    WHandMgr.DuplAmry(self.warmy)
                end)
            else
                WHandMgr.DuplAmry(self.warmy)
            end
        else
            WHandMgr.DuplAmry(self.warmy)
        end
    end 
    --进城
    local function OnInto(evt)
        if PageMgr.IsInWldOrCrsMgr() == false then return end
        local tp = nil
        if WGroupMgr.IsInWld() == true then
            tp = BattleConstants.BattleType.WorldMacro
        elseif WGroupMgr.IsInCrs() == true then
            tp = BattleConstants.BattleType.CrossWorldMacro
        elseif WGroupMgr.IsInEpt() == true then
            tp = BattleConstants.BattleType.CrossExpeditionWorldMacro
        elseif WGroupMgr.IsInCFT() == true then
            tp = BattleConstants.BattleType.CrossConfrontationWorldMacro
        end
        WTokenMgr.CloseTokenMenu1()
        WJtxtMgr.FreeMeLegionMark()
        PageMgr.OpenMgr("BattleMgr", Common.Pack(self.warmy.data.areaId, nil, nil, tp))
    end 

    self.view:AddMenuEvt(OnCall,OnStop,OnWatch,OnAtk,OnDupl,OnLine,OnInto)
end

--初始化部队
function WHandModel:InitArmy()
    self.warmy     = WArmyMgr.GetArmyById(self.data.id)
    self.warmyTemp = WArmyModel.new(self.data,true)
    self.warmyTemp.data.type = WTag.UNIT_PLAYER 
    self.warmyTemp:SetArmyPos(cc.p(30,30))
    self.warmyTemp:SetParent(self.view.mvdrag)
    self.view:UpdateArmyIcon(self.mainGeneralPic)
    self:UpdateArmyHp(self.warmy.data.hp, self.warmy.data.maxHp)
    self:UpdateArmyState(self.warmy.data)
    self.warmyTemp:SetVisible(false)
end

function WHandModel:OnSelectArmy(armyuid)
    WArmyMgr.SelectArmy(armyuid)
    WMiniMgr.SelectArmy(armyuid)
end

--点击部队头像
function WHandModel:OnTouchArmy()
    if self.isclick then return end
    local islimit = PageMgr.IsInWldOrCrsMgr()
    WDragMgr.CloseDrag(true)
    WCityMgr.ClearStrategy()
    if islimit == true then
        WMenuMgr.SetVisible(false)
    end
    self.isclick = true
    self:OnSelectArmy(self.warmy.data.id)
    --打开状态
    if self.view:IsMenuOpen() then
        if islimit == true then
            WMenuMgr.SetVisible(false)
        end
        WCityMgr.ClearStrategy()
        self:CloseMenu()
    else
        local function BtlHand()
            --2.部队移动状态
            if self.warmy:IsMoving() then
                self.view:ShowMenu(WTag.ARMY_MOVE,nil,self.warmy.data.areaId)
            end
            --3.部队战斗状态
            if self.warmy:IsAtk() then
                self.view:UpdateDuplTimes() 
                self.view:ShowMenu(WTag.ARMY_FIGHT,self.warmy.data.state,self.warmy.data.areaId)
                self:ShowStrategy()
                if self.warmy:IsBattle() then
                    self:OnTipEvt(WTag.TIP_ATK,self.warmy.data.id,true,"world_ryd_atk")
                end
            end
            --4.部队等待上阵
            if self.warmy:IsWait() then
                self.view:ShowMenu(WTag.ARMY_LINE,self.warmy.data.state,self.warmy.data.areaId)
            end
        end

        local function WldHand()
            if self.warmy:IsIntoCity() == true then
                self.view:ShowMenu(WTag.ARMY_INTO,self.warmy.data.state,self.warmy.data.areaId)
            end
        end

        if PageMgr.IsInBtlMacro() then
            --1.部队空闲状态 
            if self.warmy:IsIdle() then
                self.view:ShowMenu(WTag.ARMY_CALL,WTag.UNIT_IDLE,self.warmy.data.areaId == self.bmcity,self.warmy.data.areaId)
            end
            BtlHand()
        else
            WldHand()
        end
        self:OnTipEvt(WTag.TIP_WAIT,self.warmy.data.id,false)
    end

    if self.warmy:IsAtk() then
        -- WorldMgr.SetUIVisible(PageMgr.IsInBtlMacro() and true or false)
        if islimit == true then
            WMenuMgr.OnTouchCity(self.warmy.data.areaId,function()
                self:ShowStrategy()
            end)
        end
        WMenuMgr.HandleWatchTip(true)
    else
        if islimit == true then
            WViewMgr.MoveTo(self.warmy:GetLocalPos(),false,function ()
                WMenuMgr.HandleWatchTip(false)
            end)
        end
    end
    self.isclick = false
end

--移动到某一个城市
function WHandModel:MeetCity(event,armyuid)
    local evt_pos = event:GetData_pos()
    local map_pos = TouchMgr.GetOffSet()
    local mov_pos = cc.pAdd(cc.p(-map_pos.x,-map_pos.y),evt_pos)

    local cityId =  WCityMgr.GetCityByPos(mov_pos)
    if cityId then
        if self.lastcity ~= cityId then
            self.lastcity = cityId
            self:ShowCity(cityId)
        end
    else
        self.premove  = nil
        self.lastcity = nil
        self.warmy:SetHeroLight(false)
        WMiniMgr.ReturnLineById(armyuid)
        WRoadMgr.ClearRoad(armyuid)
    end
end

--拉英雄操作
function WHandModel:ShowCity(areaId)
    --根据task加载策略
    local function LoadStrategy(citys, task)
        if #citys > 0 then
            for i,v in ipairs(citys) do
                if areaId == v.areaId then
                    self.strategy = {action = task,areaId = areaId}
                    return true
                else
                    self.strategy = {}
                end
            end
        else
            return false
        end
    end

    --点击城市是否是临边城市
    local function IsNeibCitys(citys, areaId)
        if #citys > 0 then
            for i,v in ipairs(citys) do
                if areaId == v.areaId then
                    return true
                end
            end
            return false
        else
            return false
        end
    end

    --避免预览的部队和城市,同一个时间内多次请求
    local function IsCanPreView()
        if self.premove then
            if self.premove.armyId == self.warmy.data.armyId and self.premove.areaId == areaId then
                return false
            end
        end
        return true
    end

    --等待 
    if self.state == WTag.UNIT_IDLE or self.state == WTag.UNIT_MOVE then
        if self.warmy.data.areaId ~= areaId then
            if IsCanPreView() then
                self.premove = {armyId = self.warmy.data.armyId, areaId = areaId} 
                WHandMgr.MoveToPreview(self.warmy.data.armyId,areaId,function (result)
                    if UserDefine.MsgRecvOK == result.state then
                        local road = {}
                        for var, data in pairs(result["data"]["path"]) do
                            table.insert(road, data.areaId)
                        end
                        WRoadMgr.SetArmyRoad(self.warmy.data.id, road)
                        self.warmy:SetHeroLight(false)
                    else
                        if self.isdrag then
                            WRoadMgr.SetArmyRoad(self.warmy.data.id, nil, areaId)
                            self.warmy:SetHeroLight(true)
                        end
                        self.premove = nil
                    end
                end)
            end
        end
    end

    -- 排队|待命
    if WTag.UNIT_BATTLE == self.state or self.state == WTag.UNIT_WAIT then
        --突进
        if LoadStrategy(self.dart_citys,"dart") then return end
        --撤退
        if LoadStrategy(self.retreat_citys,"retreat") then return end
        --不可突进
        if LoadStrategy(self.disretreat_citys,"dis_retreat") then return end
        --不可撤退
        if LoadStrategy(self.disdart_citys,"dis_dart") then return end
    end

    --单挑|群挑
    if WTag.UNIT_FIGHT == self.state or WTag.UNIT_DUEL == self.state then
        --点击战斗中非临边城市提示
        local dis1 = IsNeibCitys(self.disretreat_citys,areaId)
        local dis2 = IsNeibCitys(self.disdart_citys,areaId) 
        if  dis1 == false and dis2 == false then
            MessageInfo.ShowMsgError("world_info_wufayidong")
        end
        --不可突进
        if LoadStrategy(self.disretreat_citys,"dis_retreat") then return end
        --不可撤退
        if LoadStrategy(self.disdart_citys,"dis_dart") then return end
    end
end

--显示部队的策略
function WHandModel:ShowStrategy()
    --排队|待命
    if self.prestg == false and (self.state == WTag.UNIT_BATTLE or self.state == WTag.UNIT_WAIT) then
        self.prestg = true
        self:FreshNeighborInfo(1,self.warmy.data.areaId)
    end
    --战斗|单挑
    if self.state == WTag.UNIT_FIGHT or self.state == WTag.UNIT_DUEL then
        self:FreshNeighborInfo(2,self.warmy.data.areaId)
    end
end

--排队中城池连边消息
function WHandModel:FreshNeighborInfo(state,areaId)
    local nei_areas = WCityMgr.GetAreaRoundAreas(areaId)
    local function FreshDisArea(state,areas)
        self.disdart_citys = {}
        self.disretreat_citys = {}
        for var, aid in pairs(areas) do
            local wcity = WCityMgr.GetCityById(aid)
            if wcity then
                if wcity.data.owner == self.warmy.data.force then 
                    --排队情况下，自己的城市处于战斗只有不可突进.
                    if state == 1 then
                        wcity.data.celue = WTag.CELUE_TUJING_DIS
                        wcity:UpdateData(wcity.data) 
                        table.insert(self.disdart_citys,wcity)
                    else
                        wcity.data.celue = WTag.CELUE_CHETUI_DIS
                        wcity:UpdateData(wcity.data) 
                        table.insert(self.disretreat_citys,wcity)
                    end
                else
                    wcity.data.celue = WTag.CELUE_TUJING_DIS
                    wcity:UpdateData(wcity.data) 
                    table.insert(self.disdart_citys,wcity) 
                end
            end
        end
    end
    if state == 1 then
        self.dart_citys = {}
        self.retreat_citys = {}
        Network.Send_B(WPack("getAreaNeighborInfo"),{areaId = areaId}, function ( eventData )
            local result_data = Network.RecvEvt(eventData)
            if UserDefine.MsgRecvOK == result_data.state then
                local recv_data = result_data.data

                local ruinlist = recv_data.nearByRuinList
                if ruinlist ~= nil then
                    for k,data in pairs(ruinlist) do
                        table.merge(nei_areas, WCityMgr.GetAreaRoundAreas(data.areaId))
                        nei_areas[data.areaId] = nil
                    end
                    nei_areas[areaId] = nil
                end

                --可突进
                if recv_data["canDart"] then
                    for var, info in pairs (recv_data.dartAreaList) do
                        local wcity = WCityMgr.GetCityById(info.areaId)
                        if wcity then
                            wcity.data.dartMark = recv_data.dartMark
                            wcity.data.celue = WTag.CELUE_TUJING
                            wcity:UpdateData(wcity.data) 
                            table.insert(self.dart_citys,info)
                            nei_areas[wcity.data.id] = nil
                        end
                    end
                end
                --可撤退
                if recv_data["canRetreat"] then
                    for var, info in pairs(recv_data.retreatAreaList) do
                        local wcity = WCityMgr.GetCityById(info.areaId)
                        if wcity then
                            wcity.data.celue = WTag.CELUE_CHETUI
                            wcity:UpdateData(wcity.data) 
                            table.insert(self.retreat_citys,info)
                            nei_areas[wcity.data.id] = nil
                        end
                    end
                end
                FreshDisArea(state,nei_areas)
            end
        end)
    else
       FreshDisArea(state,nei_areas)
    end
end

--获取部队点击按钮
function WHandModel:GetArmyBtn()
    if self.view then
        return self.view.btnclick
    end
end

--获取指定的任务头像按钮
function WHandModel:SetVisible(state)
    if self.view then
        self.view:SetVisible(state)
    end
end

--关闭菜单
function WHandModel:CloseMenu()
    --世界待命状态下,拖动地图不隐藏进城按钮
    if PageMgr.IsInWldOrCrsMgr() == true then 
        if self.warmy:IsWait() == true then
            return 
        end
    end
    if self.view then
        self.view:CloseMenu()
    end
    WRydMgr.CloseHandRydById(self.warmy.data.id)
end

--显示连线
function WHandModel:ShowLine()
    if self.view then
        self.view:ShowLine(self.maparmy:GetLocalPos())
    end
end

--隐藏连线
function WHandModel:CloseLine()
    if self.view then
        self.view:CloseLine()
    end
end

--设置父节点
function WHandModel:SetWatchBtlCity(cityId)
    if self.view then
        self.bmcity = cityId
        self.view:UpdateIconState(self.warmy.data.areaId == cityId,self.warmy:IsWait())
    end
end

--设置父节点
function WHandModel:SetCoverVisible(state)
    if self.view then
        self.view:SetCoverVisible(state)
    end
end
----推送 STT----
--更新部队血量
function WHandModel:UpdateArmyState(data)
    self.warmy.data.lmilsec = data.leftMilsec
    self.warmy.data.state   = data.state
    self.warmy.data.areaId  = data.areaId
    self.warmy.data.battleId= data.battleId
    self.warmy.data.fcity   = data.fromAreaId
    self.state              = data.state
	self.warmy.data.mainGeneralName= data.mainGeneralName
    if self.view then
        self.view:UpdateArmyState(data)
        self.view:UpdateIconState(self.warmy.data.areaId == self.bmcity,self.warmy:IsWait())
        self:UpdateMenuHandle()
        self.view:UpdateLeavyMsg(self.warmy.data.state)
    end
    if PageMgr.IsInBtlMacro() then
        local state = {}
        state[data.id] = {areaId = data.areaId,state = data.state}
        BattleMgr.OnHeroStateChanged(state)
    end
end

--更新手操菜单,软提,友情提示
function WHandModel:UpdateMenuHandle()
    print("UpdateMenuHandle")
    print(self.warmy.data)
    if self.view then
        WRydMgr.CloseHandRydById(self.warmy.data.id)
        if PageMgr.IsInBtlMacro() then
            --1.待命状态(不论是不是当前城池武将,都展开按钮)
            if self.warmy:IsWait() then
                self.view:ShowMenu(WTag.ARMY_LINE,self.warmy.data.state,self.warmy.data.areaId)
                self:OnTipEvt(WTag.TIP_ONLINE,self.warmy.data.id,true,"world_ryd_online")
                return
            end
            --2.部队排队(当前城市武将)
            if self.warmy:IsBattle() and self.warmy.data.areaId == self.bmcity and BattleMgr.CanDuel() then
                self.view:ShowMenu(WTag.ARMY_FIGHT,self.warmy.data.state,self.warmy.data.areaId)
                self:OnTipEvt(WTag.TIP_ATK,self.warmy.data.id,true,"world_ryd_atk")
                return
            end
            --3.部队出击观战
            if self.warmy:IsDueling() and self.warmy.data.areaId == self.bmcity then
                if PlayerData.player_lv < 20 then
                    self.view:ShowMenu(WTag.ARMY_FIGHT,self.warmy.data.state,self.warmy.data.areaId)
                    self:OnTipEvt(WTag.TIP_WATCH,self.warmy.data.id,true,"world_ryd_watch")
                end
                return
            end
            return
        end

        --进城
        if PageMgr.IsInWldOrCrsMgr() == true then
            if self.warmy:IsIntoCity() == true then
                self.view:ShowMenu(WTag.ARMY_INTO,self.warmy.data.state,self.warmy.data.areaId)
                self:OnTipEvt(WTag.TIP_INTO,self.warmy.data.id,true,"world_ryd_into")
            end
            return
        end
    end
end

function WHandModel:UpdateKillNum(killNum)
    if self.view then
       self.view:UpdateKillNum(killNum)
    end
end

function WHandModel:FreeKillNum()
    if self.view then
       self.view:FreeKillNum()
    end
end

--更新部队血量
function WHandModel:UpdateArmyHp(cur,max)
    self.warmy.data.hp     = cur
    self.warmy.data.maxHp  = max
    if self.view then
        self.view:UpdateArmyHp(cur, max)
    end
end

--更新幻影次数
function WHandModel:UpdateDuplTimes()
    if self.view then
        self.view:UpdateDuplTimes()
    end
end

--加枷锁
function WHandModel:AddLock()
    if self.view then
        self.view:AddLock()
    end
end

--去枷锁
function WHandModel:DelLock()
    if self.view then
        self.view:DelLock()
    end
end

function WHandModel:GetLocalPos()
    return self.view:GetLocalPos()
end

function WHandModel:OnTipEvt(tp,id,visible,msg)
    if self.view and PlayerData.player_lv <= UnLockMgr.FTIP_LEVEL then
        self.view:ShowTip(tp,id,visible,msg)
    end
end

function WHandModel:LoadRes()
    if self.warmyTemp then
        self.warmyTemp:LoadRes()
    end
end

function WHandModel:FreeRes()
    if self.warmyTemp then
        self.warmyTemp:FreeRes()
    end
end