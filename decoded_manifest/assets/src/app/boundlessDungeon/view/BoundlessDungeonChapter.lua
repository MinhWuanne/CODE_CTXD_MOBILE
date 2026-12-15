local BoundlessDungeonChapter = class("BoundlessDungeonChapter")

function BoundlessDungeonChapter:ctor()
    self.root = wolf.UnitUIMgr:GetUINode(BoundlessDungeonMgr.ui_layout, "Layout_chapter/root")
    self.root:Show()

    local btn_rank = wolf.UnitUIMgr:GetUINode(self.root, "btn_rank")
    btn_rank:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenView("src.app.boundlessDungeon.view.BoundlessDungeonRank", nil, Common.Pack(BoundlessDungeonMgr.rank_root))
    end)

    self.rotary = wolf.UnitUIMgr:GetUINode(self.root, "panel_card/RotaryCard")
    self.rotaryIndex = 1
    self.rotary:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_C, function ( event )
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local key = objectData:GetKey()
        local item = self.rotary:GetItem(key)

        self:_UpdateRotaryItem(item, index)
    end)
    self.rotary:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_NC, function ( event )
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local key = objectData:GetKey()
        local item = self.rotary:GetItem(key)
        
        self:_UpdateRotaryItem(item, index)
    end)
    self.rotary:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Active, function ( event )
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local key = objectData:GetKey()
        local item = self.rotary:GetItem(key)
        self.rotaryIndex = index

        local btn = wolf.UnitUIMgr:GetUINode(item, "btn_select")
        btn:SetVisible(true)
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
            if BoundlessDungeonMgr.DataChapter.curSection < index then
                local specialLevelInfo = BoundlessDungeonMgr.DataChapter.sectionList[index - 1].specialLevelInfo
                if specialLevelInfo ~= nil then
                    MessageInfo.ShowMsgError(string.gsub(Utils.GetString("boundless_dungeon_chapter_invalid_ex"), "*", specialLevelInfo.name))
                else
                    MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_chapter_invalid"))
                end
            else
                BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Level, index)
            end
        end)
        self:_DisplayReward(true, index, item)
        self:_DisplayAnimate(true, index, item)
        self:_UpdateRedPoint()
        --
        self.chapterBtn = btn
        GuideMgr.CheckShow()
    end)
    self.rotary:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_UnActive, function ( event )
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local key = objectData:GetKey()
        local item = self.rotary:GetItem(key)

        local btn = wolf.UnitUIMgr:GetUINode(item, "btn_select")
        btn:SetVisible(false)
        btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        self:_DisplayReward(false, index, item)
        self:_DisplayAnimate(false, index, item)
    end)

    self.leftBtn = wolf.UnitUIMgr:GetUINode(self.root, "btn_left")
    self.leftBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.rotary:SetActiveItemIndex(self.rotaryIndex - 2)
    end)

    self.rightBtn = wolf.UnitUIMgr:GetUINode(self.root, "btn_right")
    self.rightBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.rotary:SetActiveItemIndex(self.rotaryIndex)
    end)

    self.btn_shop = wolf.UnitUIMgr:GetUINode(self.root, "btn_shop")
    RedPointMgr.AddRdEvent("BoundlessDungeonChapter", RedPointType.JuBaoGe, {}, self.btn_shop)
    self.btn_shop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenMgr("TreasureHallMgr")
    end)
end

function BoundlessDungeonChapter:Start(chapter)
    self.chapter = chapter
    --
    BoundlessDungeonMgr.SendGetChapter(function()
        self:_Display()
    end)
end

function BoundlessDungeonChapter:Over()
    self.root:Hide()

    self.rotary:RemoveEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_C)
    self.rotary:RemoveEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_NC)
    self.rotary:RemoveEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Active)
    self.rotary:RemoveEventLua(Evt.Evt_Core_UI_RotaryCard_Item_UnActive)

    UICreature.Release("BoundlessDungeonChapter")
end

function BoundlessDungeonChapter:_Display()
    UITitle.SetTitleUIBack(function ( ... )
        BoundlessDungeonMgr.CurChapter = nil
        PageMgr.CloseView()
        PageMgr.CloseMgr()
    end)

    self.rotary:SetItemNum(8)
    local show_count = BoundlessDungeonMgr.DataChapter.curSection + 5
    if show_count > BoundlessDungeonMgr.DataChapter.maxSection then
        show_count = BoundlessDungeonMgr.DataChapter.maxSection
    end
    self.rotary:SetLogicNum(show_count)
    if self.chapter == nil then
        self.rotary:SetActiveItemIndex(BoundlessDungeonMgr.DataChapter.curSection - 1, true)
    else
        self.rotary:SetActiveItemIndex(self.chapter - 1, true)
    end
end

function BoundlessDungeonChapter:_UpdateRedPoint()
    -- 左红点
    local left_reward = false
    for index = 1, (self.rotaryIndex - 1) do
        local chapter_data = BoundlessDungeonMgr.DataChapter.sectionList[index]
        left_reward = (chapter_data.hasLevelReward == true)
        if not left_reward and BoundlessDungeonMgr.DataChapter.curSection > index then
            left_reward = (chapter_data.sectionReward == 0)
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
    for index = self.rotaryIndex + 1, BoundlessDungeonMgr.DataChapter.maxSection do
        local chapter_data = BoundlessDungeonMgr.DataChapter.sectionList[index]
        right_reward = (chapter_data.hasLevelReward == true)
        if not right_reward and BoundlessDungeonMgr.DataChapter.curSection > index then
            right_reward = (chapter_data.sectionReward == 0)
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

    self.leftBtn:SetUIState(true)
    self.rightBtn:SetUIState(true)
    if self.rotaryIndex <= 1 then
        self.leftBtn:SetUIState(false)
    elseif self.rotaryIndex >= self.rotary:GetLogicNum() then
        self.rightBtn:SetUIState(false)
    end
end

function BoundlessDungeonChapter:_DisplayReward(need_show, index, item)
    local chapter_data = BoundlessDungeonMgr.DataChapter.sectionList[index]
    if chapter_data == nil then return end
    --奖励
    for idx = 1, 4 do
        local node_reward = wolf.UnitUIMgr:GetUINode(self.root, "panel_bottom/panel_reward/reward_" .. tostring(idx))
        local info = chapter_data.sectionReward[idx]
        if info ~= nil then
            local data = UIicon.CreateItemData()
            data.id    = info.itemId
            data.type  = info.type
            data.name  = info.name
            data.num   = info.num
            data.pic   = info.pic or ""
            data.quality = info.quality or 0
            data.usename = true
            data.tip     = true
            UIicon.SetItem(node_reward, data, nil)
        else
            node_reward:Hide()
        end
    end
    --领取按钮
    local cc_got = wolf.UnitUIMgr:GetUINode(self.root, "panel_bottom/CC_got")
    if chapter_data.passed == 1 then
        if chapter_data.sectionRewardState == 0 then
            cc_got:SetIndex(1)
        else
            cc_got:SetIndex(2)
        end
    else
        cc_got:SetIndex(0)
    end
    wolf.UnitUIMgr:GetUINode(cc_got:GetControlByIndex(1), "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        BoundlessDungeonMgr.SendGetChapterReward(index, function()
            self:_UpdateRotaryItem(item, index)
            self:_DisplayReward(true, index, item)
        end)
    end)
end

function BoundlessDungeonChapter:_DisplayAnimate(need_show, index, item)
    local CC_info = wolf.UnitUIMgr:GetUINode(item, "CC_info")
    if need_show then
        CC_info:SetIndex(0)
    else
        CC_info:SetIndex(1)
    end
end

function BoundlessDungeonChapter:_UpdateRotaryItem(item, index)
    local chapter_data = BoundlessDungeonMgr.DataChapter.sectionList[index]
    --
    local image_new = wolf.UnitUIMgr:GetUINode(item, "image_new")
    if chapter_data.hasLevelReward or (chapter_data.passed == 1 and chapter_data.sectionRewardState == 0) then
        image_new:Show()
    else
        image_new:Hide()
    end
    --
    local img_complete = wolf.UnitUIMgr:GetUINode(item, "img_complete")
    if BoundlessDungeonMgr.DataChapter.curSection >= index and chapter_data.passed == 1 then
        img_complete:Show()
    else
        img_complete:Hide()
    end
    --
    local label_invaild = wolf.UnitUIMgr:GetUINode(item, "label_invaild")
    if BoundlessDungeonMgr.DataChapter.curSection < index then
        label_invaild:Show()
        local specialLevelInfo = BoundlessDungeonMgr.DataChapter.sectionList[index - 1].specialLevelInfo
        if specialLevelInfo ~= nil then
            local limit_str = string.gsub(Utils.GetString("boundless_dungeon_chapter_invalid_ex"), "*", specialLevelInfo.name)
            label_invaild:SetTextStr(limit_str)
        else
            label_invaild:SetTextStr(Utils.GetString("boundless_dungeon_chapter_invalid"))
        end
    else
        label_invaild:Hide()
    end
    --
    local cc_bg = wolf.UnitUIMgr:GetUINode(item, "CC_bg")
    cc_bg:SetIndex((index-1) % 9)
    --
    local CC_info = wolf.UnitUIMgr:GetUINode(item, "CC_info")
    CC_info:SetIndex(1)
    local label_chapter = wolf.UnitUIMgr:GetUINode(CC_info, "panel_show/label_title")
    label_chapter:SetTextStr(chapter_data.name)
    if chapter_data.specialLevelInfo == nil then
        wolf.UnitUIMgr:GetUINode(item, "panel_reward"):Hide()
    else
        wolf.UnitUIMgr:GetUINode(item, "panel_reward"):Show()
        wolf.UnitUIMgr:GetUINode(item, "panel_reward/image_icon"):SetImageInfo(chapter_data.specialLevelInfo.icon)
        local CC_type = wolf.UnitUIMgr:GetUINode(item, "panel_reward/CC_type")
        if BoundlessDungeonMgr.DataChapter.curSection >= index and chapter_data.passed == 1 then
            CC_type:SetIndex(1)
            for idx = 1, 3 do
                if idx <= chapter_data.specialLevelInfo.isPass then
                    wolf.UnitUIMgr:GetUINode(CC_type, "panel_star/image_" .. idx .. "/star"):Show()
                else
                    wolf.UnitUIMgr:GetUINode(CC_type, "panel_star/image_" .. idx .. "/star"):Hide()
                end
            end
        else
            CC_type:SetIndex(0)
        end
    end
end

function BoundlessDungeonChapter:GetChapterBtn()
    --
    self.rotary:LockScroll()
    --
    return self.chapterBtn
end

return BoundlessDungeonChapter