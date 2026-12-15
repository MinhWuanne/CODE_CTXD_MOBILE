local SuitsChapterLevel = class("SuitsChapterLevel")

function SuitsChapterLevel:ctor()
    self.root_title = wolf.UnitUIMgr:GetUINode(SuitsChapterMgr.ui_layout, "layout_title/root")
    self.root_title:Show()

    self.root_tips = wolf.UnitUIMgr:GetUINode(SuitsChapterMgr.ui_layout, "layout_title/root_2")
    self.root_tips:Hide()

    self.root_center = wolf.UnitUIMgr:GetUINode(SuitsChapterMgr.ui_layout, "Layout_level/root")
    self.root_center:Show()

    self.play_action = nil
end

function SuitsChapterLevel:Start(chapter)
    UITitle.SetTitleUIBack(function ( ... )
        SuitsChapterMgr.ShowView(SuitsChapterViewType.View_Chapter, chapter)
    end)

    SuitsChapterMgr.SendGetLevel(chapter, function()
        self.chapter = chapter
        self.play_action = false
        --
        self:_Display()
    end)
end

function SuitsChapterLevel:Over()
    self.root_title:Hide()
    self.root_center:Hide()
    self.root_tips:Hide()

    self.play_action = nil
end

function SuitsChapterLevel:_Display()
    --
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_animate/panel/btn_reward"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        self:_OnGotChapterReward()
    end)
    wolf.UnitUIMgr:GetUINode(self.root_title, "btn_help"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        self:_OnShowRule()
    end)
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/btn_reset"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        self:_OnResetChapter()
    end)
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/btn_fast_pass"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        self:_OnSweepChapter()
    end)
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/btn_got"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        self:_OnFinishChapter()
    end)
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_bottom/btn_reward"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        PageMgr.OpenView("src.app.suitsChapter.view.SuitsChapterReward", Common.Pack(true, SuitsChapterMgr.DataLevel), Common.Pack(nil), false)
    end)
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_bottom/btn_rank"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        MessageInfo.ShowMsgError("charge_not_open_tip")
    end)
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_bottom/btn_shop"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        PageMgr.OpenMgr("UnchartedMgr")
    end)
    wolf.UnitUIMgr:GetUINode(self.root_center, "btn_left"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        self:_OnMoveLeft()
    end)
    wolf.UnitUIMgr:GetUINode(self.root_center, "btn_right"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        self:_OnMoveRight()
    end)

    -- 关卡名称
    wolf.UnitUIMgr:GetUINode(self.root_title, "label_chapter"):SetTextStr(SuitsChapterMgr.DataLevel.name)
    wolf.UnitUIMgr:GetUINode(self.root_title, "label_name"):SetTextStr(SuitsChapterMgr.DataLevel.intro)
    wolf.UnitUIMgr:GetUINode(self.root_title, "label_tips"):SetTextStr(Utils.GetString("suits_level_tips_not_got"))

    -- 左右按钮
    if self.chapter == 1 then
        wolf.UnitUIMgr:GetUINode(self.root_center, "btn_left"):UIForbid()
    else
        wolf.UnitUIMgr:GetUINode(self.root_center, "btn_left"):UIActive()
    end
    if self.chapter > SuitsChapterMgr.DataChapter.passSection or self.chapter == #SuitsChapterMgr.DataChapter.sectionList then
        wolf.UnitUIMgr:GetUINode(self.root_center, "btn_right"):UIForbid()
    else
        wolf.UnitUIMgr:GetUINode(self.root_center, "btn_right"):UIActive()
    end

    -- 扫荡按钮
    if self.chapter > SuitsChapterMgr.DataChapter.passSection then
        wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/btn_fast_pass"):UIForbid()
    else
        if SuitsChapterMgr.DataLevel.bestHpLeft == nil or SuitsChapterMgr.DataChapter.isCalculate then
            wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/btn_fast_pass"):UIForbid()
        else
            wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/btn_fast_pass"):UIActive()
        end
    end

    -- 奖励
    local maxHpTempScore = 0
    if SuitsChapterMgr.DataLevel.maxHpTempScore ~= nil then
        maxHpTempScore = SuitsChapterMgr.DataLevel.maxHpTempScore
    end
    local hpTempScore = 0
    if SuitsChapterMgr.DataLevel.hpTempScore ~= nil then
        hpTempScore = SuitsChapterMgr.DataLevel.hpTempScore
    end

    -- 功勋
    local label_reward_base = string.gsub(Utils.GetString("suits_level_pass_reward"), "{1}", tostring(SuitsChapterMgr.DataLevel.tempScore))
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/label_reward_base"):SetTextStr(label_reward_base)
    local label_reward_sp = string.gsub(Utils.GetString("suits_level_heros_hp"), "{1}", tostring(hpTempScore))
    label_reward_sp = string.gsub(label_reward_sp, "{2}", tostring(SuitsChapterMgr.DataLevel.hpLeft))
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/label_reward_sp"):SetTextStr(label_reward_sp)
    if SuitsChapterMgr.DataChapter.isCalculate then
        local text_daily_max = Utils.GenerateHtmlStr({Utils.GetString("suits_level_reward_has_got"), "new_green", 30})
        wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/label_daliy"):SetTextStr(text_daily_max)

        local text_daily = Utils.GenerateHtmlStr({Utils.GetString("suits_level_reward_has_got"), "new_green", 30})
        wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/label_daliy_max"):SetTextStr(text_daily)
    else
        local text_daily_max = "<FRAME file=Data/Art/UI_new/icon_item.plist scale=0.4>zhanxunbi</FRAME>"
        text_daily_max = text_daily_max .. Utils.GenerateHtmlStr({tostring(SuitsChapterMgr.DataLevel.maxTempScore) .. "+", "new_touxiang_caozuo", 30})
        text_daily_max = text_daily_max .. Utils.GenerateHtmlStr({tostring(maxHpTempScore), "new_green", 30})
        wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/label_daliy_max"):SetTextStr(text_daily_max)

        local text_daily = "<FRAME file=Data/Art/UI_new/icon_item.plist scale=0.4>zhanxunbi</FRAME>"
        text_daily = text_daily .. Utils.GenerateHtmlStr({tostring(SuitsChapterMgr.DataLevel.tempScore) .. "+", "new_touxiang_caozuo", 30})
        text_daily = text_daily .. Utils.GenerateHtmlStr({tostring(hpTempScore), "new_green", 30})
        wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/label_daliy"):SetTextStr(text_daily)
    end
    --
    local label_times = string.gsub(Utils.GetString("suits_level_times"), "{1}", tostring(SuitsChapterMgr.DataLevel.challengeTimes))
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_reward/label_times"):SetTextStr(label_times)
    local label_self = string.gsub(Utils.GetString("suits_level_reward"), "{1}", tostring(SuitsChapterMgr.DataLevel.curScore))
    label_self = string.gsub(label_self, "{2}", tostring(SuitsChapterMgr.DataLevel.maxScore))
    wolf.UnitUIMgr:GetUINode(self.root_center, "panel_bottom/label_self"):SetTextStr(label_self)

    -- 武将
    local max_level = 8
    local cur_idx   = 1
    local cur_pos   = nil
    for index = 1, max_level do
        local panel_level = wolf.UnitUIMgr:GetUINode(self.root_center, "panel_level/panel_" .. tostring(index))
        local data = SuitsChapterMgr.DataLevel.levelList[index]

        local hero_pic = wolf.UnitUIMgr:GetUINode(panel_level, "Image_pic")
        local label_name = wolf.UnitUIMgr:GetUINode(panel_level, "label_name")
        local label_text = wolf.UnitUIMgr:GetUINode(panel_level, "label_tips")
        local btn_select = wolf.UnitUIMgr:GetUINode(panel_level, "btn_select")
        hero_pic:SetImageFileInfo("Data/Art/Action/role/hero_big/" .. data.pic .. ".action")
        hero_pic:SetImageInfo("idle_5")
        label_name:SetTextStr(data.name)

        if data.passed then
            label_text:Show()
            hero_pic:UIActive()
            cur_idx = index + 1
            btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
                MessageInfo.ShowMsgError(Utils.GetString("suits_level_challenge_no_1"))
            end)
        else
            label_text:Hide()
            if cur_idx == index then
                hero_pic:UIActive()
                cur_pos = label_text:GetWorldPos()
                btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
                    self:_OnSelectChanllenge(cur_idx)
                end)
            else
                hero_pic:UIForbid()
                btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
                    MessageInfo.ShowMsgError(Utils.GetString("suits_level_challenge_no_2"))
                end)
            end
        end
    end

    -- 挑战入口
    local panel_chanllenge = wolf.UnitUIMgr:GetUINode(self.root_center, "panel_level/panel_chanllenge")
    if cur_idx <= max_level and not SuitsChapterMgr.DataChapter.isCalculate then
        if SuitsChapterMgr.DataChapter.curSection == self.chapter or SuitsChapterMgr.DataChapter.curSection == 0 then
            panel_chanllenge:Show()
            panel_chanllenge:SetWorldPos(cc.p(cur_pos.x + 64, cur_pos.y))
            wolf.UnitUIMgr:GetUINode(panel_chanllenge, "btn_select"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
                self:_OnSelectChanllenge(cur_idx)
            end)
        else
            panel_chanllenge:Hide()
        end
    else
        panel_chanllenge:Hide()
    end

    -- 章节奖励
    local image_door_left = wolf.UnitUIMgr:GetUINode(self.root_center, "panel_animate/left/left")
    local image_door_right = wolf.UnitUIMgr:GetUINode(self.root_center, "panel_animate/right/right")
    local panel_animate = wolf.UnitUIMgr:GetUINode(self.root_center, "panel_animate/panel")
    if SuitsChapterMgr.DataLevel.sectionCanReward then
        panel_animate:Show()
        wolf.UnitUIMgr:GetUINode(panel_animate, "btn_reward/particle"):Show()
        if self.play_action == true then
            image_door_left:SetLocalPos(cc.p(-95.0, 0.0))
            image_door_right:SetLocalPos(cc.p(107.0, 0.0))
            panel_animate:SetLocalScale(1.0)
        else
            image_door_left:SetLocalPos(cc.p(0.0, 0.0))
            image_door_right:SetLocalPos(cc.p(0.0, 0.0))
            image_door_left:RunAction(wolf.DoMoveTo:Create(0.5, cc.p(-95.0, 0.0)))
            image_door_right:RunAction(wolf.DoMoveTo:Create(0.5, cc.p(107.0, 0.0)))
            panel_animate:SetLocalScale(0.8)
            panel_animate:RunAction(wolf.DoSequence:Create(wolf.DoDelayTime:Create(0.3), wolf.DoScaleTo:Create(0.3, 1.1), wolf.DoScaleTo:Create(0.1, 1.0), wolf.DoCallFunc:Create(function()
                self.play_action = true
            end)))
        end
    else
        if SuitsChapterMgr.DataChapter.passSection < self.chapter then
            panel_animate:Show()
            wolf.UnitUIMgr:GetUINode(panel_animate, "btn_reward/particle"):Hide()
            if cur_idx <= max_level then
                image_door_left:SetLocalPos(cc.p(-20.0, 0.0))
                image_door_right:SetLocalPos(cc.p(25.0, 0.0))
                panel_animate:SetLocalScale(0.8)
            else
                if self.play_action == true then
                    image_door_left:SetLocalPos(cc.p(-95.0, 0.0))
                    image_door_right:SetLocalPos(cc.p(107.0, 0.0))
                    panel_animate:SetLocalScale(1.0)
                else
                    image_door_left:SetLocalPos(cc.p(-20.0, 0.0))
                    image_door_right:SetLocalPos(cc.p(25.0, 0.0))
                    image_door_left:RunAction(wolf.DoMoveTo:Create(0.5, cc.p(-95.0, 0.0)))
                    image_door_right:RunAction(wolf.DoMoveTo:Create(0.5, cc.p(107.0, 0.0)))
                    panel_animate:SetLocalScale(0.8)
                    panel_animate:RunAction(wolf.DoSequence:Create(wolf.DoDelayTime:Create(0.3), wolf.DoScaleTo:Create(0.3, 1.1), wolf.DoScaleTo:Create(0.1, 1.0), wolf.DoCallFunc:Create(function()
                        self.play_action = true
                    end)))
                end
            end
        else
            panel_animate:Hide()
            image_door_left:SetLocalPos(cc.p(-95.0, 0.0))
            image_door_right:SetLocalPos(cc.p(107.0, 0.0))
        end
    end
end

function SuitsChapterLevel:_DisplayPassedTips()
    if self.chapter < #SuitsChapterMgr.DataChapter.sectionList then
        local section_info = SuitsChapterMgr.DataChapter.sectionList[self.chapter]
        local lbl_title_1 = string.gsub(Utils.GetString("suits_level_tips_passed_1"), "{1}", tostring(SuitsChapterMgr.GetMaxItemNumber(section_info.sectionReward)))
        wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title_1"):SetTextStr(lbl_title_1)
        section_info = SuitsChapterMgr.DataChapter.sectionList[self.chapter + 1]
        local lbl_title_3 = string.gsub(Utils.GetString("suits_level_tips_passed_3"), "{1}", section_info.intro)
        wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title_3"):SetTextStr(lbl_title_3)

        wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title"):Show()
        wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title_1"):Hide()
        wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title_2"):Hide()
        wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title_3"):Hide()
        self.root_tips:RunAction(wolf.DoSequence:Create(wolf.DoShow:Create(), wolf.DoFadeIn:Create(0.2), wolf.DoDelayTime:Create(2.0),
            wolf.DoCallFunc:Create(function()
                wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title"):Hide()
                wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title_1"):Show()
                wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title_2"):Show()
                wolf.UnitUIMgr:GetUINode(self.root_tips, "lbl_title_3"):Show()
            end), wolf.DoDelayTime:Create(3.0), wolf.DoFadeOut:Create(0.5), wolf.DoHide:Create()))
    end
end

function SuitsChapterLevel:_OnGotChapterReward()
    if SuitsChapterMgr.DataLevel.sectionCanReward then
        SuitsChapterMgr.SendGetChapterReward(self.chapter, function ( ... )
            local function OverCallback()
                SuitsChapterMgr.SendGetLevel(self.chapter, function ( ... )
                    self:_Display()
                end)
            end
            Utils.ShowRewards(SuitsChapterMgr.DataLevel.oneTimeReward, nil, nil, OverCallback)
        end)
    else
        if SuitsChapterMgr.DataChapter.passSection < self.chapter then
            PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(SuitsChapterMgr.DataLevel.oneTimeReward, RewardsState.unavailable, "suits_level_reward_first_title", "suits_level_reward_tips_before_finsih", DialogSign.none, nil))
        else
            MessageInfo.ShowMsgError("suits_level_reward_has_got")
        end
    end
end

function SuitsChapterLevel:_OnShowRule()
    PageMgr.OpenView("src.app.suitsChapter.view.SuitsChapterReward", Common.Pack(false, nil), Common.Pack(nil), false)
end

function SuitsChapterLevel:_ResetChapter()
    SuitsChapterMgr.SendReset(function ( ... )
        SuitsChapterMgr.ShowView(SuitsChapterViewType.View_Chapter, self.chapter)
    end)
end

function SuitsChapterLevel:_OnSweepChapter()
    local label_tips = ""
    if SuitsChapterMgr.DataLevel.bestHpLeft == 0 then
        label_tips = string.gsub(Utils.GetString("suits_level_reward_fast_pass_ex"), "{2}", tostring(SuitsChapterMgr.DataLevel.swipScore))
    else
        label_tips = string.gsub(Utils.GetString("suits_level_reward_fast_pass"), "{1}", tostring(SuitsChapterMgr.DataLevel.bestHpLeft))
        label_tips = string.gsub(label_tips, "{2}", tostring(SuitsChapterMgr.DataLevel.swipScore))
        label_tips = string.gsub(label_tips, "{3}", tostring(SuitsChapterMgr.DataLevel.hpSwipScore))
    end

    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("message_box_title", label_tips, nil, nil, function (data)
            local function OverCallback()
                SuitsChapterMgr.SendGetLevel(self.chapter, function()
                    self:_Display()
                end)
            end
            --
            SuitsChapterMgr.SendSweepLevel(self.chapter, function (data)
                local rewards = {}
                for idx = 1, #data.rewardList do
                    if data.rewardList[idx].type ~= 65 then
                        table.insert(rewards, data.rewardList[idx])
                    end
                end
                Utils.ShowRewards(rewards, nil, nil, OverCallback)
            end)
        end)
    )
end

function SuitsChapterLevel:_FinishChapter()
    local previous_pass_chapter = SuitsChapterMgr.DataChapter.passSection
    SuitsChapterMgr.SendFinish(function (data)
        local function OverCallback()
            --
            local show_chapter = self.chapter
            if previous_pass_chapter < SuitsChapterMgr.DataChapter.passSection then
                self:_DisplayPassedTips()
                show_chapter = show_chapter + 1
            end
            --
            SuitsChapterMgr.SendGetLevel(show_chapter, function()
                self.chapter = show_chapter
                SuitsChapterMgr.CurChapter = show_chapter
                --
                self:_Display()
            end)
        end
        local rewards = {}
        for idx = 1, #data.rewardList do
            if data.rewardList[idx].type ~= 65 then
                table.insert(rewards, data.rewardList[idx])
            end
        end
        Utils.ShowRewards(rewards, nil, nil, OverCallback)
    end)
end

function SuitsChapterLevel:_OnResetChapter()
    if SuitsChapterMgr.DataChapter.isCalculate then
        MessageInfo.ShowMsgError("suits_chapter_no_times")
    else
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("message_box_title", Utils.GenerateHtmlStr({Utils.GetString("suits_level_reward_reset"), "new_touxiang_caozuo", 24}), nil, nil, function ( ... )
            self:_ResetChapter()
        end))
    end
end

function SuitsChapterLevel:_OnFinishChapter()
    if SuitsChapterMgr.DataChapter.isCalculate then
        MessageInfo.ShowMsgError("suits_chapter_no_times")
    else
        if SuitsChapterMgr.DataLevel.curScore >= SuitsChapterMgr.DataLevel.maxScore then
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("message_box_title", Utils.GenerateHtmlStr({Utils.GetString("suits_level_reward_large_max"), "new_touxiang_caozuo", 24}), nil, "tech_tech_num_goto", function ( ... )
                PageMgr.OpenMgr("UnchartedMgr")
            end))
        else
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("message_box_title", Utils.GenerateHtmlStr({Utils.GetString("suits_level_reward_normal"), "new_touxiang_caozuo", 24}), nil, nil, function ( ... )
                self:_FinishChapter()
            end))
        end
    end
end

function SuitsChapterLevel:_OnSelectChanllenge(level)
    if SuitsChapterMgr.DataChapter.isCalculate then
        MessageInfo.ShowMsgError(Utils.GetString("suits_chapter_no_times"))
    else
        if SuitsChapterMgr.DataChapter.curSection == self.chapter or SuitsChapterMgr.DataChapter.curSection == 0 then
            SuitsChapterMgr.ShowView(SuitsChapterViewType.View_Battle, self.chapter, level, true)
        else
            local label_tips = string.gsub(Utils.GetString("suits_level_challenge_limit"), "{1}", SuitsChapterMgr.DataChapter.sectionList[SuitsChapterMgr.DataChapter.curSection].name)
            MessageInfo.ShowMsgError(label_tips)
        end
    end
end

function SuitsChapterLevel:_OnMoveLeft()
    if self.chapter == 1 then
        -- do nothing.
    else
        SuitsChapterMgr.SendGetLevel(self.chapter - 1, function()
            self.chapter = self.chapter - 1
            SuitsChapterMgr.CurChapter = self.chapter
            --
            self:_Display()
        end)
    end
end

function SuitsChapterLevel:_OnMoveRight()
    if self.chapter > SuitsChapterMgr.DataChapter.passSection then
        MessageInfo.ShowMsgError(Utils.GetString("suits_chapter_limit"))
    else
        SuitsChapterMgr.SendGetLevel(self.chapter + 1, function()
            self.chapter = self.chapter + 1
            SuitsChapterMgr.CurChapter = self.chapter
            --
            self:_Display()
        end)
    end
end

return SuitsChapterLevel