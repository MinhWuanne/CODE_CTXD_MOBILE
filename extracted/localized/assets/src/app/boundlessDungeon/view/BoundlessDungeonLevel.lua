local BoundlessDungeonLevel = class("BoundlessDungeonLevel")

function BoundlessDungeonLevel:ctor()
	self.root = wolf.UnitUIMgr:GetUINode(BoundlessDungeonMgr.ui_layout, "Layout_level/root")
    self.root:Show()

    self.box = wolf.UnitUIMgr:GetUINode(self.root, "Box_Level")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()

        self:_UpdateLevelItem(item, index)
        self:_UpdateRewardItem(wolf.UnitUIMgr:GetUINode(item, "panel_reward") , index)

        if index < self.show_min_index then
            self.show_min_index = index
        end
        if index > self.show_max_index then
            self.show_max_index = index
        end
        self:_UpdateRedPoint()
    end)
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function(event)
        local index = event:GetData_int() + 1

        if self.show_min_index == index then
            self.show_min_index = self.show_min_index + 1
        end
        if self.show_max_index == index then
            self.show_max_index = self.show_max_index - 1
        end
        self:_UpdateRedPoint()
    end)

    self.leftBtn = wolf.UnitUIMgr:GetUINode(self.root, "btn_left")
    self.leftBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.box:SetCurScroll(self.box:GetCurScroll() - 225, false)
    end)

    self.rightBtn = wolf.UnitUIMgr:GetUINode(self.root, "btn_right")
    self.rightBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.box:SetCurScroll(self.box:GetCurScroll() + 225, false)
    end)

    self.btn_shop = wolf.UnitUIMgr:GetUINode(self.root, "btn_shop")
    RedPointMgr.AddRdEvent("BoundlessDungeonLevel", RedPointType.JuBaoGe, {}, self.btn_shop)
    self.btn_shop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenMgr("TreasureHallMgr")
    end)

    self.complele_index = 0
    self.show_min_index = 100
    self.show_max_index = 0
end

function BoundlessDungeonLevel:Start(chapter)
    self.chapter = chapter

    BoundlessDungeonMgr.SendGetLevel(chapter, function()
        self:_Display()
    end)

    self:UpdateBtn()
end

function BoundlessDungeonLevel:Over()
    UICreature.Release("BoundlessDungeonLevel")
    --
    self.root:Hide()
end

function BoundlessDungeonLevel:_Display()
    UITitle.SetTitleUIBack(function ( ... )
        BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Chapter, self.chapter)
    end)

    for index = 1, #BoundlessDungeonMgr.DataLevel.levelList do
        if BoundlessDungeonMgr.DataLevel.levelList[index].passed then
            self.complele_index = index
        end
    end

    if BoundlessDungeonMgr.DataLevel.specialLevelInfo ~= nil then
        self.box:SetItemNum(#BoundlessDungeonMgr.DataLevel.levelList + 1)
    else
        self.box:SetItemNum(#BoundlessDungeonMgr.DataLevel.levelList)
    end
    self.box:SetFirstItem(self.complele_index - 2)

    -- 一键通关
    if BoundlessDungeonMgr.DataLevel.canFastPass == true then
        wolf.UnitUIMgr:GetUINode(self.root, "panel_bottom/btn_battle"):Show()
        wolf.UnitUIMgr:GetUINode(self.root, "panel_bottom/btn_battle"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(event)
            if self.complele_index == #BoundlessDungeonMgr.DataLevel.levelList then
                MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_battle_fast_pass_error"))
            else
                BoundlessDungeonMgr.SendFastPassChapter(self.chapter, function() self:Start(self.chapter) end)
            end
        end)
    else
        wolf.UnitUIMgr:GetUINode(self.root, "panel_bottom/btn_battle"):Hide()
    end
end

function BoundlessDungeonLevel:_UpdateRedPoint()
    -- 左红点
    local left_reward = false
    for index = 1, (self.show_min_index - 1) do
        local level_data = BoundlessDungeonMgr.DataLevel.levelList[index]
        if #level_data.levelExtReward > 0 and index <= self.complele_index then
            left_reward = (level_data.levelExtRewardState == 0)
        end

        if left_reward then
            break
        end
    end
    if left_reward then
        wolf.UnitUIMgr:GetUINode(self.leftBtn, "image_new"):Show()
    else
        wolf.UnitUIMgr:GetUINode(self.leftBtn, "image_new"):Hide()
    end
    -- 右红点
    local right_reward = false
    for index = self.show_max_index + 1, #BoundlessDungeonMgr.DataLevel.levelList do
        local level_data = BoundlessDungeonMgr.DataLevel.levelList[index]
        if #level_data.levelExtReward > 0 and index <= self.complele_index then
            right_reward = (level_data.levelExtRewardState == 0)
        end

        if right_reward then
            break
        end
    end
    if right_reward then
        wolf.UnitUIMgr:GetUINode(self.rightBtn, "image_new"):Show()
    else
        wolf.UnitUIMgr:GetUINode(self.rightBtn, "image_new"):Hide()
    end
end

function BoundlessDungeonLevel:_UpdateLevelItem(item, index)
    local data = BoundlessDungeonMgr.DataLevel.levelList[index]

    local function ClickBattle()
        if data ~= nil then
            if data.passed then
                local msg_data = Common.DialogBox_Str2("boundless_dungeon_level_has_pass")
                PageMgr.OpenView("src.app.common.view.UIDialogBox", Common.Pack("message_box_title", msg_data, nil, nil, function()
                    PageMgr.CloseView()
                    Utils.Delay(function() BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Info, self.chapter, index) end, 0.25)
                end))
            else
                if index > (self.complele_index + 1) then
                    MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_level_battle_err2"))
                else
                    BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Info, self.chapter, index)
                end
            end
        else
            if self.complele_index < #BoundlessDungeonMgr.DataLevel.levelList then
                MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_level_battle_err2"))
            elseif BoundlessDungeonMgr.DataLevel.specialLevelInfo.star == 3 then
                local msg_data = Common.DialogBox_Str2("boundless_dungeon_level_has_pass")
                PageMgr.OpenView("src.app.common.view.UIDialogBox", Common.Pack("message_box_title", msg_data, nil, nil, function()
                    PageMgr.CloseView()
                    Utils.Delay(function() BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Other, self.chapter, index) end, 0.25)
                end))
            else
                BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Other, self.chapter, index)
            end
        end
    end

    local btn_select = wolf.UnitUIMgr:GetUINode(item, "btn_select")
    btn_select:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClickBattle)
    --
    local CC_info = wolf.UnitUIMgr:GetUINode(item, "CC_info")
    if data ~= nil then
        CC_info:SetIndex(0)
        local lblLevel = wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/label_level")
        lblLevel:SetTextStr(data.name)
        lblLevel:SetRenderLayer(14)
        if     index > (self.complele_index + 1) then
            wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/CC_hero"):SetIndex(1)
            --
            wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/img_complete"):Hide()
        elseif index == (self.complele_index + 1) then
            wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/CC_hero"):SetIndex(0)
            --
            local champId = HeroConfig.GetHeroInfoByPic(data.pic)
            UICreature.Set("BoundlessDungeonLevel", wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/CC_hero/panel/creature"), false, champId, nil, true, nil, false)
            --
            wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/img_complete"):Hide()
        else
            wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/CC_hero"):SetIndex(0)
            --
            local champId = HeroConfig.GetHeroInfoByPic(data.pic)
            UICreature.Set("BoundlessDungeonLevel", wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/CC_hero/panel/creature"), true, champId, nil, true, nil, false)
            --
            wolf.UnitUIMgr:GetUINode(CC_info, "panel_level/img_complete"):Show()
        end
    else
        CC_info:SetIndex(1)
        if self.complele_index == #BoundlessDungeonMgr.DataLevel.levelList then
            wolf.UnitUIMgr:GetUINode(CC_info, "panel_boss/CC_title"):SetIndex(0)
            for idx = 1, 3 do
                if idx <= BoundlessDungeonMgr.DataLevel.specialLevelInfo.star then
                    wolf.UnitUIMgr:GetUINode(CC_info, "panel_boss/CC_title/panel_star/image_" .. idx .. "/star"):Show()
                else
                    wolf.UnitUIMgr:GetUINode(CC_info, "panel_boss/CC_title/panel_star/image_" .. idx .. "/star"):Hide()
                end
            end
        else
            wolf.UnitUIMgr:GetUINode(CC_info, "panel_boss/CC_title"):SetIndex(1)
        end
        local intro = Utils.GetString("boundless_dungeon_shop_active") .. "\n" .. Utils.GetString(BoundlessDungeonMgr.DataLevel.specialLevelInfo.intro)
        wolf.UnitUIMgr:GetUINode(CC_info, "panel_boss/label_name"):SetTextStr(BoundlessDungeonMgr.DataLevel.specialLevelInfo.name)
        wolf.UnitUIMgr:GetUINode(CC_info, "panel_boss/label_des"):SetTextStr(intro)
        wolf.UnitUIMgr:GetUINode(CC_info, "panel_boss/image_icon"):SetImageInfo(BoundlessDungeonMgr.DataLevel.specialLevelInfo.icon)
    end
    --
    if index == (self.complele_index + 1) then
        self.levelBtn = btn_select
        GuideMgr.CheckShow()
    end
end

function BoundlessDungeonLevel:UpdateBtn()
    local function BoxChangeScroll(event)
        local isTail = self.box:IsOnTail()
        local isHead = self.box:IsOnHead()
        if isTail and isHead then
            self.rightBtn:SetUIState(false)
            self.leftBtn:SetUIState(false)
        elseif isHead and not isTail then
            self.rightBtn:SetUIState(true)
            self.leftBtn:SetUIState(false)
        elseif isTail and not isHead then
            self.rightBtn:SetUIState(false)
            self.leftBtn:SetUIState(true)
        elseif not isTail and not isHead then
            self.rightBtn:SetUIState(true)
            self.leftBtn:SetUIState(true)
        end
    end
    self.box:GetScroll():SendEvtWhenChange()
    self.box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()
end

function BoundlessDungeonLevel:_UpdateRewardItem(item, index)
    local data = BoundlessDungeonMgr.DataLevel.levelList[index]
    if data == nil then
        item:Hide()
        return
    else
        item:Show()
    end

    local function ClickReward()
        if data.passed then
            if data.levelExtRewardState == 0 then
                BoundlessDungeonMgr.SendGetLevelReward(self.chapter, index, function() self:_UpdateRewardItem(item, index) end)
            else
                PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(data.levelExtReward, RewardsState.received, "mission_reward_chest", "", DialogSign.none))
            end
        else
            PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(data.levelExtReward, RewardsState.unavailable, "mission_reward_chest", "", DialogSign.none))
        end
    end
    --
    local rwd_complete = wolf.UnitUIMgr:GetUINode(item, "panel_reward/img_complete")
    local image_pb_l = wolf.UnitUIMgr:GetUINode(item, "image_pb_l")
    local image_pb_r = wolf.UnitUIMgr:GetUINode(item, "image_pb_r")
    local image_p_l  = wolf.UnitUIMgr:GetUINode(item, "image_p_l")
    local image_p_r  = wolf.UnitUIMgr:GetUINode(item, "image_p_r")
    if data.passed then
        rwd_complete:Show()
        image_p_l:Show()
        if index >= self.complele_index then
            image_p_r:Hide()
        else
            image_p_r:Show()
        end
    else
        rwd_complete:Hide()
        image_p_l:Hide()
        image_p_r:Hide()
    end
    if index == 1 then
        image_pb_l:Hide()
        image_p_l:Hide()
    else
        image_pb_l:Show()
    end
    if index == #BoundlessDungeonMgr.DataLevel.levelList then
        image_pb_r:Hide()
        image_p_r:Hide()
    else
        image_pb_r:Show()
    end
    --
    local btn_reward = wolf.UnitUIMgr:GetUINode(item, "panel_reward/btn_reward")
    local img_reward = wolf.UnitUIMgr:GetUINode(item, "panel_reward/btn_reward/CC_reward")
    btn_reward:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    if #data.levelExtReward > 0 then
        btn_reward:Show()
        btn_reward:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClickReward)
        img_reward:Show()
        if data.passed then
            if data.levelExtRewardState == 0 then
                img_reward:SetIndex(1)
                img_reward:GetControlByIndex(1):PlayUser(UIAct.user_0)
                img_reward:GetControlByIndex(1):AddEventLua(Evt.Evt_Core_UI_Action_Over, function ( ... )
                    img_reward:GetControlByIndex(1):PlayUser(UIAct.user_0)
                end)
            else
                img_reward:SetIndex(2)
            end
        else
            img_reward:SetIndex(0)
        end
    else
        img_reward:Hide()
        btn_reward:Hide()
    end
end

function BoundlessDungeonLevel:GetChapterBtn()
    --
    self.box:LockScroll()
    --
    return self.levelBtn
end

return BoundlessDungeonLevel