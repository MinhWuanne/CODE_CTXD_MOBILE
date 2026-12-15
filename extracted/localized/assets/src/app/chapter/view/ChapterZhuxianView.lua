local ChapterZhuxianView = class("ChapterZhuxianView", require "src.app.common.view.UIDialogNew")

function ChapterZhuxianView:ctor(ui)
    self.ui = ui

    self.fightClick = false -- 是否点击战斗按钮
    self.levelInfoID = nil

    self.lbl_title  = wolf.UnitUIMgr:GetUINode(self.ui, "p2/title")
    self.panel_star = wolf.UnitUIMgr:GetUINode(self.ui, "p2/star")
    self.lbl_desc   = wolf.UnitUIMgr:GetUINode(self.ui, "p1/desc")
    self.stage_map  = wolf.UnitUIMgr:GetUINode(self.ui, "clip/map")

    self.super.ctor(self, DialogType.tishi)
end

function ChapterZhuxianView:Start(type, section, level)
    self.type = type
    self.section = section
    self.level = level

    local function Callback(level_data)
        if not level_data then            
            PageMgr.CloseView()
            return
        end
        self.type = level_data.type
        self.section = level_data.section
        self.level = level_data.level
        self.map = level_data.terrian
        self.star = level_data.star
        self.level_name = level_data.name
        self.level_intro = level_data.intro
        
        self.super.Start(self, self.ui, "chapter_stage_info")
        self.super.SetBtn(self, "emperor_bat_challenge", function()
            self.fightClick = true
            PageMgr.CloseView()
        end)

        self.ui:Show()
        self:RefreshUI(self.type, self.section, self.level)
    end
    self.levelInfoID = DoEvent.RequestEvent(Evt.Evt_Chapter_Level_Info, Callback, {type = self.type, section = self.section, level = self.level})
end

function ChapterZhuxianView:Over()
    if self.ui then
        self.super.Over(self, false) -- 暂时关闭的时候不播放动画
        self.ui = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Chapter_Level_Info, self.levelInfoID)
end


function ChapterZhuxianView:ShowOver()
    GuideMgr.CheckShow()
end

function ChapterZhuxianView:OnHideOver()
    if self.fightClick then
        ChapterMgr.FightLevel(self.type, self.section, self.level, self.level_name)
        self.fightClick = false
    end
    self.super.OnHideOver(self)
end

function ChapterZhuxianView:RefreshUI(type, section, level)
    if self.type ~= type or self.section ~= section or self.level ~= level then return end
    if not self.ui or not self.ui:IsVisible() then return end

    self.lbl_title:SetTextStr(self.level_name)
    self.lbl_desc:SetTextStr(self.level_intro)
    local starNum = self.star or 0
    Utils.ShowStarEx(self.panel_star, starNum, false)
    -- map
    if self.map or self.map ~= "" then
    end

    local panel_target = wolf.UnitUIMgr:GetUINode(self.ui, "p1")
    local list = ChapterMgr.ChapterLevelCtrl:GetStarRewards(type, section, level)
    for i = 0, 2 do
        local target = wolf.UnitUIMgr:GetUINode(panel_target, "target" .. i)
        local icon = wolf.UnitUIMgr:GetUINode(target, "icon")
        UIicon.SetItem(icon, UIicon.ChapterSaodangRewData(list[i+1]))
        wolf.UnitUIMgr:GetUINode(target, "img_obtain"):SetVisible(i+1<=self.star)
        if i+1 <= self.star then
            icon:UIForbid()
            wolf.UnitUIMgr:GetUINode(target, "txt"):SetTextTemplate("new_ts2")
        else
            icon:UIActive()
            wolf.UnitUIMgr:GetUINode(target, "txt"):SetTextTemplate("new_common2")
        end
    end
end

return ChapterZhuxianView
