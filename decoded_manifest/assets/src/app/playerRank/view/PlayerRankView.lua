local PlayerRankView = class("PlayerRankView")

function PlayerRankView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/list_rank.layout", true)
    wolf.UnitUIMgr:GetInstance():HideUI(self.ui)
    local layout = wolf.UnitUIMgr:GetUINode(self.ui,"Layout")
    self.tab = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/tab/Tab_type")
    self.tabIdx = -1
    self.tablist = {}
    for i=1,4 do
        -- 版本开关(乱世英杰)
        if i == 4 and VersionMgr.IsEnable(VersionMgr.FuncEnum.LSYJ) == false then
            wolf.UnitUIMgr:GetUINode(self.tab,"tab"..i):Hide()
        else
            self.tablist[i] = wolf.UnitUIMgr:GetUINode(self.tab,"tab"..i.."/con_txt")
            self.tablist[i]:SetIndex(1)
        end
    end

    self.box = wolf.UnitUIMgr:GetUINode(layout,"rank")
    self:HideBoxPanel()

    local box_panel =  wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_box")
    local box = wolf.UnitUIMgr:GetUINode(box_panel,"box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowChestItem(event)
    end)
    -- self.clearTimeLabel = wolf.UnitUIMgr:GetUINode(layout,"panel_content/feat_rank/title_1/bg_title/time")

    -- wolf.UnitUIMgr:GetUINode(dialog,"down/icon"):Hide()
    --liebiao_new_paihang_bg_2
    -- local bg = wolf.UnitUIMgr:GetUINode(self.top_item,"bg/img_1")
    -- bg:SetImageInfo("liebiao_new_paihang_bg2")

end

function PlayerRankView:InitTabByIdx( idx )
    idx = idx or 0
    -- 版本开关(乱世英杰)
    if idx == 3 and VersionMgr.IsEnable(VersionMgr.FuncEnum.LSYJ) == false then
        idx = 0
    end
    --
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function (event)
        local idx = event:GetData_int()+1
        self:Secelect(idx)
    end)
    self.tab:InitTab(idx)
end

function PlayerRankView:Start(  )
    -- local layout = wolf.UnitUIMgr:GetUINode(self.ui,"rank")
    -- local panel_content = wolf.UnitUIMgr:GetUINode(layout,"panel_content")
    -- self:SetTitle("feat_rank")
end

function PlayerRankView:Secelect( index )
    if self.tabIdx == index then return end
    if self.tabIdx > 0 then
       self.tablist[self.tabIdx]:SetIndex(1)
    end
    Utils.DebugLog("PlayerRank",index)
    self.tablist[index]:SetIndex(0)
    self.tabIdx = index

    local calBack = nil
    self:HideBoxPanel()
    local types = {3,2,1,5}
    local type = types[index]
    PlayerRankMgr.ShowRankByType( type,nil,nil,calBack)
    -- self:WillSend(index + 1)
end

function PlayerRankView:Over()
    DownloadMgr.DeleteAllDownload("UIRank")
    -- self.super.Over(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function PlayerRankView:OnHideOver(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function PlayerRankView:Show( data )
    -- local clearLeftMilsec = data.clearLeftMilsec
    -- self:SetClearTime(clearLeftMilsec)
    local top_data = data.self
    local label_time = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/label_time")
    if PlayerRankMgr.cur_type == 2 then
        label_time:Show()
    else
        label_time:Hide()
    end

    local titles = {"san_slg_common_lv","mission_mission_feat_2","emperor_rank_col3",[5] = "boundless_dungeon_common_rank"}
    local title = string.format(wolf.TranslateMgr:GetInstance():GetText("player_info_rank_title"),wolf.TranslateMgr:GetInstance():GetText(titles[PlayerRankMgr.cur_type]))
    local label_title = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/label_title")
    label_title:SetTextStr(title)

    self:SetRankNum(#data,top_data)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
end

function PlayerRankView:SetRankNum( num, top_data, scroll )
    local titles = {"san_slg_common_lv","feat_gongxun_reward","emperor_rank_col3","activity_common_text_reward","boundless_dungeon_rank_chapter_title"}

    local text = "capital_nation"

    if PlayerRankMgr.cur_type == 2 then
        text = "feat_gongxun"
    elseif PlayerRankMgr.cur_type == 4 then
        text = "occupy_rank"
    end

    UIRank.InitUI(self.box, 540, num, PlayerRankMgr.GetDatasByIdx, "kindom_battle_rank_info_9", "kindom_battle_dialogbox_info_20", text, titles[PlayerRankMgr.cur_type], nil, PlayerRankMgr.CheckDatas, nil, top_data)
    if scroll then
        local box = wolf.UnitUIMgr:GetUINode(self.box,"rank")
        box:SetCurScroll(scroll)
    end
end

function PlayerRankView:SetChangeNum( num )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui,"Layout")
    local img_arrorw = wolf.UnitUIMgr:GetUINode(layout,"img_arrorw")
    local label_change = wolf.UnitUIMgr:GetUINode(layout,"label_change")
    Utils.DebugLog("PlayerRank","SetChangeNum",num)
    if not num or num == 0 then
        img_arrorw:Hide()
        label_change:Hide()
    elseif num > 0 then
        img_arrorw:SetImageInfo("jiantou_6")
        label_change:SetTextStr(Utils.GenerateHtmlStr({tostring(num), "new_special_green", 24, 2},{"", "new_special_green", 24}))
        img_arrorw:Show()
        label_change:Show()
    else
        num = -num
        img_arrorw:SetImageInfo("jiantou_5")
        label_change:SetTextStr(Utils.GenerateHtmlStr({tostring(num), "new_special_paihangxiajiang", 24, 2},{"", "new_special_paihangxiajiang", 24}))
        img_arrorw:Show()
        label_change:Show()
    end
end

function PlayerRankView:ShowBoxPanel( datas )
    local box_panel =  wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_box")
    local box = wolf.UnitUIMgr:GetUINode(box_panel,"box")
    self.datas = datas
    box:SetItemNum(#self.datas.rewardList)
    -- box:SetItemNum(1)
    box_panel:Show()
    local btn_help = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowRules()
    end)
    btn_help:Show()
    local label_reset_time = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/label_reset_time")
    label_reset_time:Show()
end

function PlayerRankView:ShowChestItem( evt )
    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    local data_last = self.datas.rewardList[idx] or {count = 0}
    local data = self.datas.rewardList[idx + 1]
    local data_next = self.datas.rewardList[idx + 2]
    local chestBox = wolf.UnitUIMgr:GetUINode(ui, "box_1")
    local box_huoyuedu = wolf.UnitUIMgr:GetUINode(chestBox, "huoyuedu")
    local bg_huoyuedu = wolf.UnitUIMgr:GetUINode(chestBox, "bg_big")
    box_huoyuedu:SetTextStr(data.count)

    local id = data.id
    local can_open = self.datas.myCount >= data.count
    local finish = false

    print("start")
    print(type(self.datas.myRewardIds))
    for i=1,#self.datas.myRewardIds do
        local _id = self.datas.myRewardIds[i]
        print(_id)
        print(id)
        if tonumber(id) == tonumber(_id) then
            finish = true
            break
        end
    end
    print("over")
    --中
    if can_open then
        bg_huoyuedu:Show()
    else
        bg_huoyuedu:Hide()
    end

    local bar_huoyuedu = wolf.UnitUIMgr:GetUINode(ui, "bar_left/pro")
    local before_value = data_last.count
    local value = data.count
    local next_value = nil
    --左
    local left_value = 0
    local delta_value = 0
    print(self.datas.myCount)
    if before_value == 0 then
        print("11")
        delta_value = value - before_value
        if self.datas.myCount > value then
            left_value = value    
        else
            left_value = self.datas.myCount
        end
    else
        print("22")
        delta_value = (value - before_value) / 2
        if self.datas.myCount >= value then
            left_value = delta_value    
        else
            left_value = self.datas.myCount - before_value - delta_value
        end 
        left_value = math.max(0,left_value)
    end
    print(delta_value)
    print(left_value)

    bar_huoyuedu:SetMaxNum(delta_value)
    bar_huoyuedu:SetCurNum(left_value,true)
    -- --右
    print("右")
    local bar_right = wolf.UnitUIMgr:GetUINode(ui, "bar_right")
    local bar_huoyuedu = wolf.UnitUIMgr:GetUINode(bar_right, "pro")
    local right_value = 0
    local delta_value = 0

    if not data_next then
        delta_value = 100
        right_value = 0
        bar_right:Hide()
    else
        next_value = data_next.count
        delta_value = (next_value - value) / 2
        if self.datas.myCount >= next_value - delta_value then
            print("sadf")
            right_value = delta_value   
        else
            print("sa1df")
            right_value = self.datas.myCount - value
        end 
        right_value = math.max(0,right_value)
        bar_right:Show()
    end
    print(right_value)
    bar_huoyuedu:SetMaxNum(delta_value)
    bar_huoyuedu:SetCurNum(right_value,true)

     --设置活跃度面板
    local chestBoxState = wolf.UnitUIMgr:GetUINode(chestBox, "box_state")

    if not can_open then
        chestBoxState:SetIndex(2)
    elseif can_open and not finish then
        chestBoxState:SetIndex(0)
        --这里加个特效
        self:ChestEffect(chestBoxState)
    elseif finish then
        chestBoxState:SetIndex(1)
    end
    
    local function GetRewards( )
        PlayerRankMgr.TryToGetChestRewards(id)
    end

    local function ShowRewards( )
        self:ShowChestReward(idx + 1)
    end

    local func = GetRewards
    if not can_open then
        func = ShowRewards
    end

    wolf.UnitUIMgr:GetUINode(chestBoxState, "can_open"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    wolf.UnitUIMgr:GetUINode(chestBoxState, "opened"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    wolf.UnitUIMgr:GetUINode(chestBoxState, "can_not_open"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)

end

function PlayerRankView:ChestEffect(chest)
    local richTextSize = wolf.UnitUIMgr:GetUINode(chest, "can_open"):GetSize()
    local xTime = richTextSize.x / MissionPanelConstant.ChestActionSpeed
    local yTime = richTextSize.y / MissionPanelConstant.ChestActionSpeed
    local moveAction1 = wolf.DoMoveBy:Create(xTime, cc.p(richTextSize.x, 0))
    local mvoeActoin2 = wolf.DoMoveBy:Create(yTime, cc.p(0, richTextSize.y))
    local moveAction3 = wolf.DoMoveBy:Create(xTime, cc.p(-richTextSize.x, 0))
    local mvoeActoin4 = wolf.DoMoveBy:Create(yTime, cc.p(0, -richTextSize.y))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    local o_pos = cc.p(-32,-32)
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):RemoveAllAction()
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):SetImageInfo(MissionPanelConstant.ChestImageName)
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):SetLocalPos(o_pos)
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):RunAction(repeatForver)
end

function PlayerRankView:HideBoxPanel( )
    local box_panel =  wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_box")
    local label_reset_time = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/label_reset_time")
    label_reset_time:Hide()
    box_panel:Hide()
    local btn_help = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/btn_help")
    btn_help:Hide()
end


--显示宝箱奖励
function PlayerRankView:ShowChestReward(index)
    local str1 = wolf.TranslateMgr:GetInstance():GetText("occupy_reward_info_1")
    local str2 = self.datas.rewardList[index].count
    local str3 = wolf.TranslateMgr:GetInstance():GetText("occupy_reward_info_2")
    local str = str1 .. str2 .. str3

    local rewardList = self.datas.rewardList[index].rewards
    local list = {}
    for _, v in pairs(rewardList) do
        table.insert(list, UIicon.SacrificeRwdData(v))
    end
    PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(list, RewardsState.unavailable, "mission_reward_chest", str, DialogSign.none, nil))
end

function PlayerRankView:ShowRules( )
    local panel_rule = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_rule")
    local page = wolf.UnitUIMgr:GetUINode(panel_rule,"page")
    page:ClearPage()
    local content = nil
    for i=1,2 do
        content = "player_info_rank_tip"..i
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common2_24", 24})
        local str = Utils.GenerateHtmlStr({content, "new_common2_24", 24})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, 800)
        richText:SetHorAligment(HorAligment.left)
        richText:SetVerAligment(VerAligment.top)
        page:AddPage(richText)
    end
    panel_rule:Show()
    PageMgr.OpenView("src.app.common.view.UIDialogNew", Common.Pack(panel_rule, "emperor_rule", true, true, false, function ( ... )
        self:HideRules()
    end),{DialogType.tishi})
end

function PlayerRankView:HideRules( )
    local panel_rule = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_rule")
    if panel_rule then
        panel_rule:Hide()
    else
        MainUI.DelayCal(function ( ... )
            self:HideRules()
        end,0.2)
    end
end

return PlayerRankView