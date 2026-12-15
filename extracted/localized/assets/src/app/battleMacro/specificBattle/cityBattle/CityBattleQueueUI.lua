local CityBattleQueueUI = class("CityBattleQueueUI")

function CityBattleQueueUI:ctor(panel, side)
    self.panel = panel
    self.side = side

    self.panel.lblTitle = wolf.UnitUIMgr:GetUINode(self.panel, "title_bg/title")
    if BattleConstants.Side.ATT == self.side then
        self.panel.lblTitle:SetTextStr("city_battle_att_queue")
    elseif BattleConstants.Side.DEF == self.side then
        self.panel.lblTitle:SetTextStr("city_battle_def_queue")
    end

    self.panel.box = wolf.UnitUIMgr:GetUINode(self.panel, "box")
    self.panel.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:OnItemShow_(event) end)

    self.panel.lblPeace = wolf.UnitUIMgr:GetUINode(self.panel, "peace")
    if BattleConstants.Side.ATT == self.side then
        self.panel.lblPeace:SetTextStr("battle_queue_peace_att")
    elseif BattleConstants.Side.DEF == self.side then
        self.panel.lblPeace:SetTextStr("battle_queue_peace_def")
    end
    
    self.refreshFlag = false

    self.pageFetching = {}

    self.onQueueDataUpdatedFunc = function(sender, side, pageNo)
        if side == self.side then
            table.removebyvalue(self.pageFetching, pageNo)
            local scrollVal = self.panel.box:GetCurScroll()
            self.panel.box:SetItemNum(BattleMacroMgr.scheduler.forceMap[self.side].num)
            self.panel.box:SetCurScroll(scrollVal)
        end
    end

    self.onQueueNumChangedFunc = function(sender, sides)
        if false ~= table.indexof(sides, self.side) then
            self.refreshFlag = true
            self.panel.box:RefreshItem()
            self.refreshFlag = false
        end
    end

    self.panel:Hide()
end

function CityBattleQueueUI:Dispose()
    self.panel = nil

    self.side = nil

    self.pageFetching = {}

    self.onQueueDataUpdatedFunc = nil
    self.onQueueNumChangedFunc = nil
end

function CityBattleQueueUI:Show()
    if false == self.panel:IsVisible() then
        BattleMacroMgr.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_QUEUE_DATA_UPDATED, self.onQueueDataUpdatedFunc)
        BattleMacroMgr.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, self.onQueueNumChangedFunc)

        self.panel:PlayShow()

        if BattleConstants.BMCityState.FIGHT ~= BattleMacroMgr.scheduler.cityState then
            self.panel.lblPeace:Show()
        
        else
            self.panel.lblPeace:Hide()

            BattleMacroMgr.scheduler.queues[self.side].armies = {}
            BattleMacroMgr.GetCityBattleQueue(self.side, 1)
            self.pageFetching = {self.pageCur}
        end
    end
end

function CityBattleQueueUI:Hide()
    if true == self.panel:IsVisible() then
        BattleMacroMgr.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_QUEUE_DATA_UPDATED, self.onQueueDataUpdatedFunc)
        BattleMacroMgr.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, self.onQueueNumChangedFunc)

        self.panel:PlayHide()
        self.panel.box:SetItemNum(0)
    end
end

function CityBattleQueueUI:IsShow()
    return self.panel:IsVisible()
end

function CityBattleQueueUI:OnItemShow_(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local page = math.ceil((index + 1) / BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE)

    local function Fetch()
        if false == table.indexof(self.pageFetching, page) then
            table.insert(self.pageFetching, page)
            BattleMacroMgr.GetCityBattleQueue(self.side, page)
        end
    end

    if self.refreshFlag then
        Fetch()

    else
        local lblIndex = wolf.UnitUIMgr:GetUINode(ui, "idx")
        local lblNation = wolf.UnitUIMgr:GetUINode(ui, "nation")
        local uiPlayerPic = wolf.UnitUIMgr:GetUINode(ui, "player_pic")
        local lblPlayerLv = wolf.UnitUIMgr:GetUINode(ui, "player_lv")
        local lblPlayerName = wolf.UnitUIMgr:GetUINode(ui, "player_name")
        local lblChiefHeroName = wolf.UnitUIMgr:GetUINode(ui, "chief_hero_name")
        local lblState = wolf.UnitUIMgr:GetUINode(ui, "state")

        lblIndex:SetTextStr(tostring(index + 1))

        local army = BattleMacroMgr.scheduler.queues[self.side].armies[index + 1]

        local function ShowArmyInfo()
            lblNation:Show()
            uiPlayerPic:Show()
            lblPlayerLv:Show()
            lblPlayerName:Show()
            lblChiefHeroName:Show()
            lblState:Show()

            lblNation:SetTextTemplate("new_" .. Utils.GetAreaType(army.forceId))
            lblNation:SetTextStr(Utils.GetAreaName(army.forceId))
            local playerPic = UIicon.CreateItemData()
            playerPic.mode = 1
            playerPic.type = 9
            playerPic.pic = army.playerPic
            if 0 ~= army.playerId and PlayerData.id ~= army.playerId then
                playerPic.btn = true
                UIicon.SetItem(uiPlayerPic, playerPic, function()
                    UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.NORMAL, army.playerId)
                end)
            else
                playerPic.btn = false
                UIicon.SetItem(uiPlayerPic, playerPic)
            end
            lblPlayerLv:SetTextStr(army.playerLv .. wolf.TranslateMgr:GetInstance():GetText("san_slg_common_lv_2"))
            lblPlayerName:SetTextStr(army.playerName)
            lblChiefHeroName:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_army_info_2"), army.chiefHeroName))

            if WTag.UNIT_FIGHT == army.state then
                lblState:SetTextTemplate("new_ts3")
                lblState:SetTextStr(Utils.GetRoleState(army.state))
            elseif WTag.UNIT_BATTLE == army.state then
                lblState:SetTextTemplate("new_ts2")
                lblState:SetTextStr(Utils.GetRoleState(army.state))
            else
                lblState:SetTextStr("")
            end
        end

        local function ShowArmyInfoFetching()
            lblNation:Hide()
            uiPlayerPic:Hide()
            lblPlayerLv:Hide()
            lblPlayerName:Hide()
            lblChiefHeroName:Hide()
            lblState:Hide()
        end

        if nil == army then
            ShowArmyInfoFetching()
            Fetch()
        else
            ShowArmyInfo()
        end
    end
end

function CityBattleQueueUI:OnTail_(event)
    if self.pageCur < BattleMacroMgr.scheduler.queues[self.side].pageTotal then
    self.pageCur = self.pageCur + 1
        BattleMacroMgr.GetCityBattleQueue(self.side, self.pageCur)
        table.insert(self.pageFetching, self.pageCur)
    end
end

return CityBattleQueueUI