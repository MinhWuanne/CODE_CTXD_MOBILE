local ChapterEliteView = class("ChapterEliteView", require "src.app.common.view.UIDialogNew")

function ChapterEliteView:ctor(ui)
    self.ui = ui
    self.fightClick = false -- 是否点击战斗按钮

    self.eliteInfoID = nil

    self.super.ctor(self, DialogType.tishi)

    self.btns       = wolf.UnitUIMgr:GetUINode(self.ui, "btns")
    self.right      = wolf.UnitUIMgr:GetUINode(self.ui, "right")
    self.left       = wolf.UnitUIMgr:GetUINode(self.ui, "left")
    self.img_hero   = wolf.UnitUIMgr:GetUINode(self.ui, "clip/bust")
    self.lbl_intro  = wolf.UnitUIMgr:GetUINode(self.right, "lbl_intro")
    self.panel_star = wolf.UnitUIMgr:GetUINode(self.right, "stage_attr/star")
    self.rich_name  = wolf.UnitUIMgr:GetUINode(self.right, "stage_attr/rich_name")
    self.diaoluo    = wolf.UnitUIMgr:GetUINode(self.right, "diaoluo")
    self.add_times  = wolf.UnitUIMgr:GetUINode(self.left, "add_times")
    self.token_num  = wolf.UnitUIMgr:GetUINode(self.left, "token_num")
    self.lbl_times  = wolf.UnitUIMgr:GetUINode(self.left, "times")
    self.fight      = wolf.UnitUIMgr:GetUINode(self.btns, "fight")
    self.mop1       = wolf.UnitUIMgr:GetUINode(self.btns, "mop1")
    self.mop10      = wolf.UnitUIMgr:GetUINode(self.btns, "mop10")
    
    self.add_times:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:AddTimes() end)

    local function Callback()
        local costList = ChapterMgr.ChapterLevelCtrl:GetCostList(self.type, self.section, self.level)
        if costList[1].num > ChapterMgr.vitality then
            MessageInfo.ShowMsgError("chapter_token_shortage")
        elseif self.limitTimes <= self.fightTimes then
            self:AddTimes()
        else
            self.fightClick = true
            PageMgr.CloseView()
        end
    end
    UIbtn.MakeBtn(self.fight, "chapter_btn_challenge", Callback)

    local function LevelMop1()
        self:OnMopup(1)
    end
    UIbtn.MakeBtn(self.mop1, "chapter_saodan", LevelMop1)

    local function LevelMop10()
        self:OnMopup(3)
    end
    UIbtn.MakeBtn(self.mop10, "chapter_saodan_ten", LevelMop10)
end

function ChapterEliteView:Start(type, section, level, callback)
    self.type = type
    self.section = section
    self.level = level
    self.callback = callback

    local function Callback(level_data)
        if not level_data then
            PageMgr.CloseView()
            return
        end
        self.type = level_data.type
        self.section = level_data.section
        self.level = level_data.level
        self.map = level_data.terrian
        self.level_name = level_data.name
        self.star = level_data.star
        self.level_intro = level_data.intro
        self.hasPass = level_data.hasPass
        self.limitTimes = level_data.limitTimes
        self.fightTimes = level_data.fightTimes
        self.pic = level_data.pic
        self.intro = level_data.intro
        self.reward_list = level_data.rewardList

        self.super.Start(self, self.ui, "chapter_stage_info")

        self:RefreshUI(self.type, self.section, self.level)
        self.ui:Show()
    end
    self.eliteInfoID = DoEvent.RequestEvent(Evt.Evt_Chapter_Level_Info, Callback, {type = self.type, section = self.section, level = self.level})
end

function ChapterEliteView:Over()
    if self.ui then
        self.super.Over(self, false)
        self.ui = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Chapter_Level_Info, self.eliteInfoID)
end

function ChapterEliteView:OnHideOver()
    if self.fightClick then
        ChapterMgr.FightLevel(self.type, self.section, self.level, self.level_name)
        self.fightClick = false
    end
    self.super.OnHideOver(self)
end

function ChapterEliteView:RefreshUI(type, section, level)
    if self.type ~= type or self.section ~= section or self.level ~= level then return end
    if not self.ui or not self.ui:IsVisible() then return end

    self.mop1:SetVisible(self.hasPass)
    self.mop10:SetVisible(self.hasPass)
    -- map
    if self.map or self.map ~= "" then
    end
    -- pic
    local stage_info = ChapterMgr.ChapterSectionCtrl:GetStageInfo(type, section, level)
    UIPic.SetPic(self.img_hero, PicType.card, stage_info.pic)
    -- attr name
    local html_str = Utils.GenerateHtmlStr({self.level_name, "new_common_24"}, {"   "..self.section..'-'..self.level, "new_common2_24"})
    self.rich_name:SetTextStr(html_str)
    -- star
    local starNum = self.star or 0
    Utils.ShowStarEx(self.panel_star, starNum, false)
    -- reward
    local reward_list = ChapterMgr.ChapterLevelCtrl:GetRewardList(type, section, level)
    local index = 0
    self.diaoluo:ClearChild()
    for i = 1, #reward_list do
        local node = wolf.UnitUIMgr:CreateUITemplate("common_item_120")
        UIicon.SetItem(node, UIicon.ChapterEliteRewData(reward_list[i]))
        self.diaoluo:AddChild(node)
        node:SetLocalPos(cc.p((i-1)*ChapterMgr._Items_Gap_X_Mopup, 0))
        if refreshReward == true then
            node:SetLocalAlpha(0)
            node:RunAction(ChapterMgr.CreateFadeIn(0.5+index * 0.3))
            index = index + 1
        end
    end
    -- cost
    local costList = ChapterMgr.ChapterLevelCtrl:GetCostList(type, section, level)
    self.token_num:SetTextStr(costList[1].num .. '/' .. ChapterMgr.vitality)
    if costList[1].num > ChapterMgr.vitality then
        self.token_num:SetTextTemplate("new_ts4")
    else
        self.token_num:SetTextTemplate("new_common_24")
    end
    -- times
    if self.limitTimes <= self.fightTimes then
        self.lbl_times:SetTextTemplate("new_ts4")
        self.add_times:Show()
    else
        self.lbl_times:SetTextTemplate("new_common_24")
        self.add_times:Hide()
    end
    self.lbl_times:SetTextStr((self.limitTimes - self.fightTimes) .. '/' .. self.limitTimes)
    
    self.lbl_intro:SetTextStr(self.intro)
end

function ChapterEliteView:OnMopup(times)
    local costList = ChapterMgr.ChapterLevelCtrl:GetCostList(self.type, self.section, self.level)
    if self.limitTimes <= self.fightTimes then
        self:AddTimes()
    elseif costList[1].num > ChapterMgr.vitality then
        MessageInfo.ShowMsgError("chapter_token_shortage")
    elseif not self.hasPass then
        MessageInfo.ShowMsgError("chapter_clearance_first")
    elseif self.star < 3 then
        MessageInfo.ShowMsgError("chapter_mopup_star_limit")
    else
        ChapterMgr.ShowMopupView(self.type, self.section, self.level, times, function(fight_times)
            self:RefreshTimes(fight_times)
            self:RefreshCostTimes()
            if self.callback then
                self.callback(ChapterMgr.vitality)
            end
        end)
    end
end

function ChapterEliteView:RefreshCostTimes()
    local costList = ChapterMgr.ChapterLevelCtrl:GetCostList(self.type, self.section, self.level)
    self.token_num:SetTextStr(costList[1].num .. '/' .. ChapterMgr.vitality)
    if costList[1].num > ChapterMgr.vitality then
        self.token_num:SetTextTemplate("new_ts4")
    else
        self.token_num:SetTextTemplate("new_common_24")
    end
end

function ChapterEliteView:AddTimes()
    ChapterMgr.ShowResetView(self.type, self.section, self.level, function() 
        self:RefreshTimes(0)
    end)
end

function ChapterEliteView:RefreshTimes(times)
    self.fightTimes = times
    self.fightTimes = ChapterMgr.ChapterLevelCtrl:ResetFightTimes(self.type, self.section, self.level, times)
    if self.limitTimes <= self.fightTimes then
        self.add_times:Show()
        self.lbl_times:SetTextTemplate("new_ts4")
    else
        self.lbl_times:SetTextTemplate("new_ts2")
        self.add_times:Hide()
    end
    self.lbl_times:SetTextStr((self.limitTimes - self.fightTimes) .. '/' .. self.limitTimes)
end

function ChapterEliteView:ShowOver()
    GuideMgr.CheckShow()
end

function ChapterEliteView:GetFightBtn()
    return self.fight
end

return ChapterEliteView
