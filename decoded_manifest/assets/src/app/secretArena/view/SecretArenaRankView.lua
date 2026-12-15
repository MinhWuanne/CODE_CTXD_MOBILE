local SecretArenaRankView = class("SecretArenaRankView", require("src.app.common.view.UIDialogNew"))

function SecretArenaRankView:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.firstShow = true
    self.nationRank = {}
    self.levelRank  = {}
    self.titleText = {"secretArena_info_7", "secretArena_info_6"}
    self.rpName = {"tbtn_1", "tbtn_2", }

    self.ui = ui
    self.preRankCnt = 0

    self.panel_rank = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rank")
    self.panel_reward = wolf.UnitUIMgr:GetUINode(self.ui, "panel_reward")

    self.rank_nation = wolf.UnitUIMgr:GetUINode(self.panel_rank, "rank_nation")

    self.panel_rank:Hide()
    self.panel_reward:Hide()
    self.ui:Hide()
    
    self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "tab")
    local tabTitle = {"secretArena_info_5", "secretArena_info_6"}
    self.tab, self.tbtns = UITab.MakeTabVerDlg(self.panel_tab, 149, 516, tabTitle, function(event) self:SwitchTab(event) end)
    if SecretArenaMgr.HASRED then
        self:_CreateTabRp()
        self:SetRpVisibleByIdx(1, SecretArenaMgr.HASRED)
    end

    self.rank_nation:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetNationRank(event)
    end)
    self.rank_nation:AddEventLua(Evt.Evt_Core_UI_Box_Tail, function(event)
        self:RequestData(0)
    end)
end

function SecretArenaRankView:Start()
    self.super.Start(self, self.ui, "", true, true, false)
end

function SecretArenaRankView:Over()
    DownloadMgr.DeleteAllDownload("SecretArenaRankView")
    self.ui:Hide()

    self.super.Over(self)
end

function SecretArenaRankView:OnHideOver()
    -- UITitle.SetTitle("SecretArenaMgr", "secretArena.layout", 0, "emperor_bat_challenge", nil, nil, TitleType.sp)
end

function SecretArenaRankView:SwitchTab(event)
    local index = event:GetData_int()
    local tab_idx = index
    --
    self:SetTitle(self.titleText[tab_idx+1])
    self.panel_rank:Hide()
    self.panel_reward:Hide()
    --
    SecretArenaMgr.secretArenaRankCtrl:ResetFromIdx()
    self:RequestData(tab_idx)
    if tab_idx == 1 then
        self:SetRpVisibleByIdx(tab_idx, false)
        SecretArenaMgr.HASRED = false
        SecretArenaMgr.view:SetRankRewardRed()
    end
end

function SecretArenaRankView:RequestData(tab_idx)
    local function RefreshUI(rankData)
        if nil == rankData then
            PageMgr.CloseView()
        else
            self:RefreshUI(tab_idx, rankData)
        end
    end
    DoEvent.RequestEvent(Evt.Evt_SecretArenaRank_Info, RefreshUI, tab_idx)
end

function SecretArenaRankView:RefreshUI(tab_idx, rankData)
    if 0 == tab_idx then
        if nil == rankData.firstShow then
            rankData.firstShow = true
        end
        self.nationRank = rankData
        --
        self.panel_rank:Show()
        self:UpdateNationRank()
    elseif 1 == tab_idx then
        self.levelRank = rankData
        --
        self.panel_reward:Show()
        self:UpdateLevelRank()
    end
end

function SecretArenaRankView:UpdateNationRank()
    local rank_self = wolf.UnitUIMgr:GetUINode(self.panel_rank, "rank_self")
    -- self
    local rank       = wolf.UnitUIMgr:GetUINode(rank_self, "rank")
    local player     = wolf.UnitUIMgr:GetUINode(rank_self, "player")
    local icon_force = wolf.UnitUIMgr:GetUINode(rank_self, "icon_force")
    local lbl_fp     = wolf.UnitUIMgr:GetUINode(rank_self, "lbl_fp")
    local btn_detail = wolf.UnitUIMgr:GetUINode(rank_self, "btn_detail")
    local icon_player= wolf.UnitUIMgr:GetUINode(player, "icon")
    --
    for i = 0, rank:GetChildNum()-1 do
        rank:GetChildAt(i):Hide()
    end
    local selfRank = self.nationRank.selfRank[1]
    if 0 == selfRank.rank then
        wolf.UnitUIMgr:GetUINode(rank, "no_list"):Show()
    elseif 1 <= selfRank.rank and 3 >= selfRank.rank then
        wolf.UnitUIMgr:GetUINode(rank, "icon_rank"):Show()
        wolf.UnitUIMgr:GetUINode(rank, "icon_rank"):SetImageInfo("icon_paihang_" .. selfRank.rank)
    else
        wolf.UnitUIMgr:GetUINode(rank, "lbl_rank"):Show()
        wolf.UnitUIMgr:GetUINode(rank, "lbl_rank"):SetTextStr(selfRank.rank)
    end
    --
    if selfRank.rank >= 1 and selfRank.rank <= 5 then
        wolf.UnitUIMgr:GetUINode(player, "icon_rank"):SetImageInfo("dixia_icon_" .. selfRank.rank)
        wolf.UnitUIMgr:GetUINode(player, "icon_rank/lbl_rank"):SetTextStr(selfRank.rank)
    elseif selfRank.rank > 5 and selfRank.rank <= 10 then
        wolf.UnitUIMgr:GetUINode(player, "icon_rank"):SetImageInfo("dixia_icon_5")
        wolf.UnitUIMgr:GetUINode(player, "icon_rank/lbl_rank"):SetTextStr(selfRank.rank)
    else
        wolf.UnitUIMgr:GetUINode(player, "icon_rank"):Hide()
    end
    UIicon.SetItem(icon_player, UIicon.SecretArenaRankAvatar(selfRank))
    DownloadMgr.AddDownloadPic("SecretArenaRankView", selfRank.pic, icon_player, 0)
    wolf.UnitUIMgr:GetUINode(player, "name"):SetTextStr(selfRank.playerName)
    wolf.UnitUIMgr:GetUINode(player, "level"):SetTextStr(selfRank.playerLv)
    --
    icon_force:Hide()
    Utils.GetNationAlias(nil, selfRank.forceId)
    --
    lbl_fp:SetTextStr(Utils.NumberFormat(selfRank.fightPower))
    wolf.UnitUIMgr:GetUINode(rank_self, "bg"):SetImageInfo("huangcheng_paihangbang_ziji_bg")
    btn_detail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.SECRET_ARENA, selfRank.uniqueId, selfRank.serverId)
    end)
    -- rank
    self.rank_nation:SetItemNum(#self.nationRank.rankList)
    self.rank_nation:SetCurScroll(self.preRankCnt/(#self.nationRank.rankList)*self.rank_nation:GetScrollLength())
    self.preRankCnt = #self.nationRank.rankList
end

function SecretArenaRankView:SetNationRank(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local data = self.nationRank.rankList[index]

    local rank       = wolf.UnitUIMgr:GetUINode(ui, "rank")
    local player     = wolf.UnitUIMgr:GetUINode(ui, "player")
    local icon_force = wolf.UnitUIMgr:GetUINode(ui, "icon_force")
    local lbl_fp     = wolf.UnitUIMgr:GetUINode(ui, "lbl_fp")
    local btn_detail = wolf.UnitUIMgr:GetUINode(ui, "btn_detail")
    local icon_player= wolf.UnitUIMgr:GetUINode(player, "icon")
    --
    for i = 0, rank:GetChildNum()-1 do
        rank:GetChildAt(i):Hide()
    end
    if 0 == data.rank then
        wolf.UnitUIMgr:GetUINode(rank, "no_list"):Show()
    elseif 1 <= data.rank and 3 >= data.rank then
        wolf.UnitUIMgr:GetUINode(rank, "icon_rank"):Show()
        wolf.UnitUIMgr:GetUINode(rank, "icon_rank"):SetImageInfo("icon_paihang_" .. data.rank)
    else
        wolf.UnitUIMgr:GetUINode(rank, "lbl_rank"):Show()
        wolf.UnitUIMgr:GetUINode(rank, "lbl_rank"):SetTextStr(data.rank)
    end
    --
    if data.rank >= 1 and data.rank <= 5 then
        wolf.UnitUIMgr:GetUINode(player, "icon_rank"):SetImageInfo("dixia_icon_" .. data.rank)
        wolf.UnitUIMgr:GetUINode(player, "icon_rank/lbl_rank"):SetTextStr(data.rank)
    elseif data.rank > 5 and data.rank <= 10 then
        wolf.UnitUIMgr:GetUINode(player, "icon_rank"):SetImageInfo("dixia_icon_5")
        wolf.UnitUIMgr:GetUINode(player, "icon_rank/lbl_rank"):SetTextStr(data.rank)
    else
        wolf.UnitUIMgr:GetUINode(player, "icon_rank"):Hide()
    end
    UIicon.SetItem(icon_player, UIicon.SecretArenaRankAvatar(data))
    DownloadMgr.AddDownloadPic("SecretArenaRankView", data.pic, icon_player, index)
    wolf.UnitUIMgr:GetUINode(player, "name"):SetTextStr(data.playerName)
    wolf.UnitUIMgr:GetUINode(player, "level"):SetTextStr(data.playerLv)
    --
    icon_force:Hide()
    Utils.GetNationAlias(nil, data.forceId)
    --
    lbl_fp:SetTextStr(Utils.NumberFormat(data.fightPower))
    if data.uniqueId == PlayerData.uniqueId then
        wolf.UnitUIMgr:GetUINode(ui, "bg"):SetImageInfo("huangcheng_paihangbang_ziji_bg")
    else
        wolf.UnitUIMgr:GetUINode(ui, "bg"):SetImageInfo("huangcheng_paihangbang_wanjia_bg")
    end
    btn_detail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.SECRET_ARENA, data.uniqueId, data.serverId)
    end)
end



function SecretArenaRankView:UpdateLevelRank()
    local page    = wolf.UnitUIMgr:GetUINode(self.panel_reward, "page")
    page:ClearPage()
    -- 玩家段位奖励
    if self.levelRank.myRewards and 0 ~= #self.levelRank.myRewards then
        page:AddPage(self:GetLevelRewardItem())
    end
    page:AddPage(self:GetEntryItem())
    page:AddPage(self:GetLevelRank())
    --
end

function SecretArenaRankView:GetLevelRewardItem()
    local _tObj = {}
    local level_rank_list = self.levelRank.myRewards
    for k, levelInfo in ipairs(level_rank_list) do
        local node = wolf.UnitUIMgr:CreateUITemplate("kindom_level_reward_item")
        local rich_level = wolf.UnitUIMgr:GetUINode(node, "rich_level")
        local panel_reward = wolf.UnitUIMgr:GetUINode(node, "panel_reward")
        local btn = wolf.UnitUIMgr:GetUINode(node, "btn")
        --
        rich_level:SetTextStr(string.format(Utils.GetString("secretArena_info_8"), levelInfo.rank))
        --
        local rewardList = levelInfo.rewards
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
            SecretArenaMgr.secretArenaRankCtrl:RemoveUpLvRewardByLv(levelInfo.rewardId, levelInfo.rank)
            self:UpdateLevelRank()
        end
        UIbtn.MakeBtn(btn, "san_slg_ui_btn_lingqu", function()
            self:RecvReward(levelInfo.rewardId, Callback)
        end)
        --
        table.insert(_tObj, node)
    end
    return self:ArrayItems(_tObj, 0, 0, 6)
end

function SecretArenaRankView:GetLevelRank()
    local _tObj = {}
    local level_rank_list = self.levelRank.rankRewards
    for k, levelInfo in ipairs(level_rank_list) do
        local node = wolf.UnitUIMgr:CreateUITemplate("secretArena_rank_reward_item")
        local img_recv = wolf.UnitUIMgr:GetUINode(node, "img_recv")
        local lbl_pt = wolf.UnitUIMgr:GetUINode(node, "lbl_pt")
        local pro_reward = wolf.UnitUIMgr:GetUINode(node, "pro_reward")
        local bg = wolf.UnitUIMgr:GetUINode(node, "bg")
        --
        lbl_pt:SetTextStr(string.format(Utils.GetString("secretArena_info_9"), levelInfo.rank))
        img_recv:SetVisible(levelInfo.hasGot)
        --
        local proList = levelInfo.rewards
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
        table.insert(_tObj, node)
    end
    return self:ArrayItems(_tObj, 0, 0, 6)
end

function SecretArenaRankView:GetEntryItem()
    local _tName = {"", "kindom_battle_rank_info_9", "kindom_battle_rank_info_12", ""}
    local node = wolf.UnitUIMgr:CreateUITemplate("kindom_rank_entry_name")
    for i, name in ipairs(_tName) do
        node:GetChildByName(tostring(i)):SetTextStr(name)
        if i == 2 then
            node:GetChildByName(tostring(i)):SetLocalPos(cc.p(20, 0))
        end
    end
    return node
end

function SecretArenaRankView:RecvReward(rewardId, callback)
    SecretArenaMgr.GetRewards(rewardId, callback)
end

function SecretArenaRankView:ArrayItems(tObj, offX, offY, disY)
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

function SecretArenaRankView:ArrayItemsHorizontal()

end

-- 创建页签红点
function SecretArenaRankView:_CreateTabRp()
    for k, tbtn in ipairs(self.tbtns) do
        local rp = display.newFrame()
        rp:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
        rp:SetAnchorPoint(cc.p(0.5, 0.5))
        rp:SetFrame("common_ts_1")
        tbtn:AddChild(rp)
        rp:SetLocalPos(cc.p(15, tbtn:GetSize().y-15))
        rp:SetNodeName(self.rpName[k])
        rp:Hide()
    end
end

-- 设置红的显示
function SecretArenaRankView:SetRpVisibleByIdx(tab_idx, visible)
    local tbtn = self.tbtns[tab_idx+1]
    if tbtn then
        local rp = tbtn:GetChildByName(self.rpName[tab_idx+1])
        if rp then
            rp:SetVisible(visible)
        end
    end
end

return SecretArenaRankView