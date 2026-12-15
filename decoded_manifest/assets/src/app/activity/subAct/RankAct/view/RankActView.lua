local RankActView = class("RankActView")
function RankActView:ctor( owner )
	self.owner = owner
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/rank_activity.layout")
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_rank")
	self.box = wolf.UnitUIMgr:GetUINode(self.ui, "panel_box/box")
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowItem(event,nil)
    end)

    self.rank = wolf.UnitUIMgr:GetUINode(self.ui, "small_rank")

    self.tab_idx = -1
    self.tab = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_tab/Tab")
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt) self:SwitchTab(evt) end)

    self.panel_top_rank = wolf.UnitUIMgr:GetUINode(self.ui, "panel_top_rank")
    self.panel_top_rank:Show()
	self.label_tip = wolf.UnitUIMgr:GetUINode(self.ui, "label_tip")
    self.tab:InitTab(0)
end

function RankActView:Over( )
    self.ui:Hide()
    self.panel_top_rank:Hide()
    self:ClearTimer()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function RankActView:SwitchTab( evt )
    local index = evt:GetData_int()

    self.tab_idx = index
    local tabItem = nil
    for i=0,1 do
        tabItem = self.tab:GetTabControl(i)
        local label = wolf.UnitUIMgr:GetUINode(tabItem, "label")
        
        if i == self.tab_index then
            label:SetTextTemplate("new_yeqian2")
        else
            label:SetTextTemplate("new_yeqian1")
        end
    end

    if self.tab_idx == 1 then
        self.owner:CheckShowRankView()
    else
        self.owner:ShowView()
    end
end

function RankActView:Refresh( datas )

    local panel_box = wolf.UnitUIMgr:GetUINode(self.ui, "panel_box")

    if self.tab_idx == 1 then
        self.panel_top_rank:Hide()
        panel_box:Hide()
        self.rank:Show()
    else
        self.panel_top_rank:Show()
        panel_box:Show()
        self.rank:Hide()
    end

	local time = datas.leftTime
	local list = datas.secRewards
    self:UpdateTopPanel(datas)
	self.box:SetItemNum(#list)
    self:UpdateRank()
    self:SetRedImg()
    self.ui:Show()
	ActivityMgr.SetTime(-1)
end

function RankActView:UpdateTopPanel( data )
        local rank = data.myRank
        local cur_power = data.myFightPower
        local next_power = data.nextFightPower
        local left_time = data.leftRewardTime
        local rewards = data.rewardList or {}
        local isGetReward = data.isGetReward

        local label = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "label_rank/label")
        if rank > 0 then
            label:SetTextStr(rank)
        else
            label:SetTextStr("feat_no_rank")
        end

        label = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "label_fight/label")
        label:SetTextStr(cur_power)

        label = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "label_next/label")
        label:SetTextStr(next_power)
        local count = #rewards
        local panel_reward = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "panel_reward")
        local item = nil
        for i=1,6 do
            item = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
            if i > count then
                item:Hide()
            else
                local reward = rewards[i]
                UIicon.SetItem(item, UIicon.SevenRewardItem(reward))
                item:Show()
            end
        end

        local img_suc_tip = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "img_suc_tip")
        local img_fail_tip = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "img_fail_tip")
        local btn_rewards = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "btn_rewards")
        UIbtn.MakeBtn(btn_rewards, "san_slg_ui_btn_lingqu", function ( ... )
            self.owner:TryToGetRewards()
        end)
        img_suc_tip:Hide()
        img_fail_tip:Hide()
        btn_rewards:Hide()

        local label_time_title = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "label_time_title")
        local label_time = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "label_time")
        local label_unrakn_tip = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "panel_reward/label_unrakn_tip")
        local label_unrank = wolf.UnitUIMgr:GetUINode(self.panel_top_rank, "panel_reward/label_unrank")
        label_unrakn_tip:Hide()
        label_unrank:Hide()
        if left_time > 0 then
            self:ClearTimer()
            self.timer = Utils.SetTextTimerUI( label_time,left_time * 1000,function ( ... )
                self.owner:LoadViewInfo()
            end,{day = true},"activity_rank_time" )
            label_time:Show()
        else
            if rank > 0 then
                if isGetReward == 0 then
                    btn_rewards:Show()
                else
                    img_suc_tip:Show()
                end
            else
                img_fail_tip:Show()
                label_unrakn_tip:Show()
            end
            label_time:Hide()
        end
        if count == 0 then
            label_unrank:Show()
        end
end     

function RankActView:ClearTimer( )
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
end

function RankActView:ShowItem( evt,idx )
    local ui = nil
    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    else
        ui = self.box:GetItemControl(idx)
    end
	
    local data = self.owner:GetDataByIdx(idx + 1)
    local id = data.id
    local leftRank = data.leftRank
    local rightRank = data.rightRank
    local rewardList = data.rewardList
    local rankNum = 100
    local rank_str = nil
    if leftRank == rightRank then
        rankNum = leftRank
        rank_str = tostring(rankNum)
    else
        rank_str = string.format(wolf.TranslateMgr:GetInstance():GetText("activity_rank_range"),leftRank,rightRank)
    end

    local rank = wolf.UnitUIMgr:GetUINode(ui, "rank")
    local num     = wolf.UnitUIMgr:GetUINode(rank, "num")
    local num_img = wolf.UnitUIMgr:GetUINode(rank, "img")
    local no_list = wolf.UnitUIMgr:GetUINode(rank, "no_list")
    local no_list_rang = wolf.UnitUIMgr:GetUINode(rank, "no_list_rang")
    num    :Hide()
    num_img:Hide()
    no_list:Hide()
    no_list_rang:Hide()

    if rankNum >= 1 and rankNum <= 3 then
        num_img:Show()
        num_img:SetIndex(rankNum - 1)
    else
        num:Show()
        num:SetTextStr(rank_str)
    end

    local count = #rewardList
    local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")
    local item = nil
    for i=1,6 do
        item = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
        if i > count then
            item:Hide()
        else
            local reward = rewardList[i]
            UIicon.SetItem(item, UIicon.SevenRewardItem(reward))
            item:Show()
        end
    end
end

function RankActView:UpdateRank( )
    local datas = self.owner:GetAllRankInfo()

    if not datas then
        return
    end

    local function GetData( idx )
        return datas[idx + 1]
    end
    UIRank.InitUI(self.rank, 469, #datas, GetData, "kindom_battle_rank_info_9", "kindom_battle_dialogbox_info_20", "capital_nation", "emperor_rank_col3", nil, nil,nil, nil,true)
    local idx = self.owner:GetRankShowIdx()
    if idx then
        local rank = wolf.UnitUIMgr:GetUINode(self.rank, "rank")
        rank:SetFirstItem(idx)
    end
end

function RankActView:SetRedImg( )
    local reds = self.owner:GetRedDatas()
    for i=0,1 do
        local tabItem = self.tab:GetTabControl(i)
        local img_red = wolf.UnitUIMgr:GetUINode(tabItem, "img_red")
        
        if i == 0 then
            if reds then
                img_red:Show()
            else
                img_red:Hide()
            end
        else
            img_red:Hide()
        end
    end
end

return RankActView