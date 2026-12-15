local HeroStarUpgradedView = class("HeroStarUpgradedView", require "src.app.common.view.UIDialogNew")

function HeroStarUpgradedView:ctor(ui)
    -- self.root = ui
    self.ui = ui
    self.hero_vid = HeroMgr.HERO_VID_NONE

    self.ui_pic_before = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_hero_pic_before/common_item_120")
    self.ui_pic_after = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_hero_pic_after/common_item_120")

    self.label_fight_power_before = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_fight_power/panel_hero_fp/rich_fp")
    self.label_fight_power_after = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_fight_power/lbl_fp_a")

    self.con_skill = wolf.UnitUIMgr:GetUINode(self.ui, "con_skill")

    self.super.ctor(self, DialogType.huode)
end

function HeroStarUpgradedView:Start(hero_vid, before, after, callback)
    self.hero_vid = hero_vid
    self.hero_def_before = before
    self.hero_def_after = after
    self.callback = callback

    self.super.Start(self, self.ui, "hero_upstar_success")
    self.super.SetBtn(self, nil, function() PageMgr.CloseView() end)

    self:SetUI_()
    self.ui:Show()

    DoAction.RunAction(self.ui, DoActionConfig.soldierUpgradeStar)
end

function HeroStarUpgradedView:Over()
    if self.callback then
        self.callback()
        self.callback = nil

        self.hero_def_before = nil
        self.hero_def_after = nil
    end
    self.super.Over(self)
end

function HeroStarUpgradedView:SetUI_()
    UIicon.SetItem(self.ui_pic_before, UIicon.SoliderUpStarWithNameData(self.hero_def_before))
    UIicon.SetItem(self.ui_pic_after, UIicon.SoliderUpStarWithNameData(self.hero_def_after))

    local html_str = Utils.GenerateHtmlStr({"emperor_fight_num", "new_zhanli", 24}, {self.hero_def_before.fight_power, "new_common", 24})
    self.label_fight_power_before:SetTextStr(html_str)
    self.label_fight_power_after:SetTextStr(tostring(self.hero_def_after.fight_power))

    if self.hero_def_after.star >= CultivateMgr.SOLDIER_MAX_STAR then
        self.con_skill:SetIndex(1)
    else
        self.con_skill:SetIndex(0)
        local label_skill_name = wolf.UnitUIMgr:GetUINode(self.con_skill:GetControlByIndex(0), "skill_name")
        local label_skill_intro = wolf.UnitUIMgr:GetUINode(self.con_skill:GetControlByIndex(0), "label_skill_intro")
        local icon_pic = wolf.UnitUIMgr:GetUINode(self.con_skill:GetControlByIndex(0), "common_item_120")

        local upgrade_star_data = HeroMgr.heroStarCtrl:GetHeroStarData(self.hero_vid)
        local skill_data = upgrade_star_data.skills[self.hero_def_after.star]
        label_skill_name:SetTextStr(skill_data.name)
        label_skill_intro:SetTextStr(skill_data.intro)
        UIicon.SetItem(icon_pic, UIicon.SoliderSkillData(skill_data))
    end
end

return HeroStarUpgradedView