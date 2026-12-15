local KindomBattleRank = class("KindomBattleRank", require("src.app.common.view.UIDialogNew"))

function KindomBattleRank:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.nationRank = {}
    self.levelRank  = {}

    self.ui = ui

    self.panel_nation = wolf.UnitUIMgr:GetUINode(self.ui, "panel_nation")
    self.panel_group = wolf.UnitUIMgr:GetUINode(self.ui, "panel_group")
    self.panel_level = wolf.UnitUIMgr:GetUINode(self.ui, "panel_level")

    self.panel_nation:Hide()
    self.panel_group:Hide()
    self.panel_level:Hide()
    self.ui:Hide()
    
    self.tab = wolf.UnitUIMgr:GetUINode(self.ui, "tab")
    local tabTitle = {"kindom_battle_rank_info_2", "kindom_battle_rank_info_3"}
    local ui_tab, tabs = UITab.MakeTabVerDlg(self.tab, 149, 516, tabTitle, function(event) self:SwitchTab(event) end)

    RedPointMgr.AddRdEvent("ThreeKindomBattleMgr", RedPointType.SGZBPaiMingLevel,{}, ui_tab:GetTabControl(1))
end

function KindomBattleRank:Start()
    self.super.Start(self, self.ui, "kindom_rank_name", true, true, false)
end

function KindomBattleRank:Over()
    DownloadMgr.DeleteAllDownload("UIRank")
    self.ui:Hide()

    if self.timeInfoId then
        Network.Remove_B(self.timeInfoId)
        self.timeInfoId = nil
    end

    self.super.Over(self)
end

function KindomBattleRank:SwitchTab(event)
    local index = event:GetData_int()
    local tab_idx = index
    --
    self.panel_nation:Hide()
    self.panel_group:Hide()
    self.panel_level:Hide()
    --
    self:RequestData(tab_idx)
end

function KindomBattleRank:RequestData(tab_idx)
    local function RefreshUI(rankData)
        if nil == rankData then
            PageMgr.CloseView()
        else
            self:RefreshUI(tab_idx, rankData)
        end
    end
    DoEvent.RequestEvent(Evt.Evt_Kingdom_Battle_Rank, RefreshUI, tab_idx)
end

function KindomBattleRank:RefreshUI(tab_idx, rankData)
    if 0 == tab_idx then
        if nil == rankData.firstShow then
            rankData.firstShow = true
        end
        self.nationRank = rankData
        --
        self.panel_nation:Show()
        self:UpdateNationRank()
    elseif 1 == tab_idx then
        self.levelRank = rankData
        --
        self.panel_level:Show()
        self:UpdateLevelRank()
    end
end

function KindomBattleRank:UpdateNationRank()
    local panel_self = wolf.UnitUIMgr:GetUINode(self.panel_nation, "panel_self")
    local panel_rank = wolf.UnitUIMgr:GetUINode(self.panel_nation, "panel_rank")
    local level      = wolf.UnitUIMgr:GetUINode(self.panel_nation, "title/level")
    -- self
    local prog_timer  = wolf.UnitUIMgr:GetUINode(panel_self, "prog_timer")
    local img_got     = wolf.UnitUIMgr:GetUINode(panel_self, "img_got")
    local btn_recv    = wolf.UnitUIMgr:GetUINode(panel_self, "btn_recv")
    local icon_reward = wolf.UnitUIMgr:GetUINode(panel_self, "icon_reward")
    local lbl_pt      = wolf.UnitUIMgr:GetUINode(panel_self, "lbl_pt")
    local icon_rank   = wolf.UnitUIMgr:GetUINode(panel_self, "icon_rank")
    lbl_pt:SetTextStr(self.nationRank.selfRank.score)
    icon_rank:SetImageInfo("icon_paihang_"..self.nationRank.selfRank.rank)
    UIicon.SetItem(icon_reward, UIicon.ActivityFestivalPropData(self.nationRank.selfRank.rewards[1]))
    --
    img_got:SetVisible(false and self.nationRank.hasGot)
    btn_recv:SetVisible(self.nationRank.rewardTime<=0 and not self.nationRank.hasGot)
    prog_timer:SetVisible(self.nationRank.rewardTime>0)
    if self.nationRank.rewardTime > 0 and self.nationRank.firstShow then
        self.nationRank.firstShow = false
        prog_timer:SetProgressTime(math.abs(self.nationRank.rewardTime)/1000)
        prog_timer:SetMaxNum(math.abs(self.nationRank.rewardTime))
        prog_timer:SetCurNum(0, false)
        local function TimerOver()
            prog_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.nationRank.rewardTime = 0
            self.nationRank.hasGot = false
            btn_recv:SetVisible(true)
            prog_timer:SetVisible(false)
        end
        prog_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
    end
    UIbtn.MakeBtn(btn_recv, "san_slg_ui_btn_lingqu", function()
        self:RecvReward(2, self.nationRank.level, function()
            -- self.nationRank.hasGot = true
            -- btn_recv:Hide()
            -- img_got:Show()
            ThreeKindomBattleMgr.KindomRankCtrl:ResetNationRankData()
            self:RequestData(0)
        end)
    end)
    -- rank
    for forceId, rankInfo in ipairs(self.nationRank.forceRank) do
        local rank_item   = wolf.UnitUIMgr:GetUINode(panel_rank, tostring(rankInfo.rank))
        local panel_mine  = wolf.UnitUIMgr:GetUINode(rank_item, "panel_mine")
        local icon_nation = wolf.UnitUIMgr:GetUINode(rank_item, "icon_nation")
        local icon_rank   = wolf.UnitUIMgr:GetUINode(rank_item, "icon_rank")
        local lbl_pt      = wolf.UnitUIMgr:GetUINode(rank_item, "lbl_pt")
        local icon_reward = wolf.UnitUIMgr:GetUINode(rank_item, "icon_reward")
        local bg          = wolf.UnitUIMgr:GetUINode(rank_item, "bg")
        panel_mine:SetVisible(forceId == PlayerData.force)
        if forceId == PlayerData.force then
            bg:SetImageInfo("huangcheng_paihangbang_ziji_bg")
        else
            bg:SetImageInfo("huangcheng_paihangbang_wanjia_bg")
        end
        Utils.GetNationAlias(icon_nation, forceId)
        icon_rank:SetImageInfo("icon_paihang_"..rankInfo.rank)
        lbl_pt:SetTextStr(rankInfo.score)
        UIicon.SetItem(icon_reward, UIicon.ActivityFestivalPropData(rankInfo.rewards[1]))
    end
    --
    level:SetTextStr(ThreeKindomBattleMgr.group_info.lvTitle)
end

function KindomBattleRank:UpdateLevelRank()
    local lbl_tip = wolf.UnitUIMgr:GetUINode(self.panel_level, "lbl_tip")
    local page    = wolf.UnitUIMgr:GetUINode(self.panel_level, "page")
    page:ClearPage()
    -- 玩家段位奖励
    if self.levelRank.playerUpLvRewards and 0 ~= #self.levelRank.playerUpLvRewards then
        page:AddPage(self:GetLevelRewardItem())
    end
    page:AddPage(self:GetEntryItem())
    page:AddPage(self:GetLevelRank())
    --
    lbl_tip:SetTextStr(string.format(Utils.GetString("kindom_level_rank_info_1"), ThreeKindomBattleMgr.group_info.player.score))
end

function KindomBattleRank:GetLevelRewardItem()
    local _tObj = {}
    local level_rank_list = self.levelRank.upLvRewards
    for k, levelInfo in ipairs(level_rank_list) do
        local node = wolf.UnitUIMgr:CreateUITemplate("kindom_level_reward_item")
        local rich_level = wolf.UnitUIMgr:GetUINode(node, "rich_level")
        local panel_reward = wolf.UnitUIMgr:GetUINode(node, "panel_reward")
        local btn = wolf.UnitUIMgr:GetUINode(node, "btn")
        --
        local str = string.format(Utils.GetString("kindom_level_rank_info_2"), levelInfo.title)
        rich_level:SetTextStr(Utils.GenerateOtherHtmlStr(str,
            {temp = "new_common", size = 24},
            {temp = "new_special2", size = 24},
            {temp = "new_common", size = 24}))
        --
        local rewardList = levelInfo.levelReward
        local rewardCnt = #rewardList
        for i = 1, 2 do
            local child = wolf.UnitUIMgr:GetUINode(panel_reward, "reward"..i)
            child:SetVisible(i<=rewardCnt)
            if i<=rewardCnt then
                UIicon.SetItem(child, UIicon.ActivityFestivalPropData(rewardList[i]))
            end
        end
        panel_reward:SetLocalPos(cc.p(500+(2-rewardCnt)*72, 0))
        --
        local function Callback()
            ThreeKindomBattleMgr.KindomRankCtrl:RemoveUpLvRewardByLv(levelInfo.level)
            self:UpdateLevelRank()
        end
        UIbtn.MakeBtn(btn, "san_slg_ui_btn_lingqu", function()
            self:RecvReward(1, levelInfo.level, Callback)
        end)
        --
        table.insert(_tObj, node)
    end
    return self:ArrayItems(_tObj, 0, 0, 6)
end

function KindomBattleRank:GetLevelRank()
    local _tObj = {}
    local level_rank_list = self.levelRank.levelRewards
    for k, levelInfo in ipairs(level_rank_list) do
        local node = wolf.UnitUIMgr:CreateUITemplate("kindom_level_pro_item")
        local lbl_pt = wolf.UnitUIMgr:GetUINode(node, "lbl_pt")
        local lbl_level = wolf.UnitUIMgr:GetUINode(node, "lbl_level")
        local icon_level = wolf.UnitUIMgr:GetUINode(node, "icon_level")
        local season_reward = wolf.UnitUIMgr:GetUINode(node, "season_reward")
        local pro_reward = wolf.UnitUIMgr:GetUINode(node, "pro_reward")
        local bg = wolf.UnitUIMgr:GetUINode(node, "bg")
        --
        lbl_pt:SetTextStr(levelInfo.score)
        lbl_level:SetTextStr(levelInfo.title)
        icon_level:SetImageInfo(ThreeKindomBattleMgr.GetImageByLevel(levelInfo.level))

        if ThreeKindomBattleMgr.group_info.level == levelInfo.level then
            bg:SetImageInfo("sanguo_paihang_ziji")
        else
            bg:SetImageInfo("sanguo_paihang_wanjia")
        end
        --
        local proList = levelInfo.firstReward
        local rewardList = levelInfo.matchReward
        local rewardCnt = #proList
        for i = 1, 2 do
            local child = wolf.UnitUIMgr:GetUINode(pro_reward, "reward"..i)
            child:SetVisible(i<=rewardCnt)
            if i<=rewardCnt then
                UIicon.SetItem(child, UIicon.ActivityFestivalPropData(proList[i]))
            end
        end
        pro_reward:SetLocalPos(cc.p(500+(2-rewardCnt)*72, 0))
        --
        local rewardCnt = #rewardList
        for i = 1, 2 do
            local child = wolf.UnitUIMgr:GetUINode(season_reward, "reward"..i)
            child:SetVisible(i<=rewardCnt)
            if i<=rewardCnt then
                UIicon.SetItem(child, UIicon.ActivityFestivalPropData(rewardList[i]))
            end
        end
        season_reward:SetLocalPos(cc.p(718+(2-rewardCnt)*72, 0))
        --
        table.insert(_tObj, node)
    end
    return self:ArrayItems(_tObj, 0, 0, 6)
end

function KindomBattleRank:GetEntryItem()
    local _tName = {"kindom_battle_rank_info_3", "kindom_battle_rank_info_11", "kindom_battle_rank_info_14", "kindom_battle_rank_info_15"}
    local node = wolf.UnitUIMgr:CreateUITemplate("kindom_rank_entry_name")
    for i, name in ipairs(_tName) do
        node:GetChildByName(tostring(i)):SetTextStr(name)
    end
    return node
end

function KindomBattleRank:RecvReward(rankType, level, callback)
    ThreeKindomBattleMgr.GetRewards(rankType, level, callback)
end

function KindomBattleRank:ArrayItems(tObj, offX, offY, disY)
    local panel = wolf.UnitUIMgr:CreateUITemplate("common_panel_template", true)
    local max_w = 0
    local total_h = offY
    for i = #tObj, 1, -1 do
        local obj = tObj[i]
        local size = obj:GetSize()
        if max_w < size.x then
            max_w = size.x
        end
        local x = offX
        local y = total_h
        total_h = total_h + disY + size.y
        obj:SetLocalPos(cc.p(x, y))
        panel:AddChild(obj)
    end
    UIHelper.SetUISize(panel, max_w, total_h-disY)
    return panel
end

function KindomBattleRank:ArrayItemsHorizontal()

end

return KindomBattleRank