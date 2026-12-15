local HeroAwakeView = class("HeroAwakeView", require "src.app.common.view.UIDialogNew")

function HeroAwakeView:ctor(ui)
	self.ui = ui

	self.panel_skills = wolf.UnitUIMgr:GetUINode(self.ui, "panel_skills")
	self.panel_reward = wolf.UnitUIMgr:GetUINode(self.ui, "panel_reward")
	self.panel_fp 	  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_fight_power")
	self.img_hero 	  = wolf.UnitUIMgr:GetUINode(self.ui, "img_hero")
	self.mask 	  	  = wolf.UnitUIMgr:GetUINode(self.ui, "mask")

	self.pre_skill = wolf.UnitUIMgr:GetUINode(self.panel_skills, "pre_skill")
	self.aft_skill = wolf.UnitUIMgr:GetUINode(self.panel_skills, "aft_skill")
	self.lbl_intro = wolf.UnitUIMgr:GetUINode(self.panel_reward, "lbl_intro")

    self.lbl_fp_b = wolf.UnitUIMgr:GetUINode(self.ui, "panel_fight_power/panel_hero_fp/rich_fp")
    self.lbl_fp_a = wolf.UnitUIMgr:GetUINode(self.ui, "panel_fight_power/lbl_fp_a")

    --
    self.mask:Show()

	self.super.ctor(self, DialogType.huode)
end

function HeroAwakeView:Start(hero_vid, pre_fp, aft_fp, callback)
	self.hero_vid, self.pre_fp, self.aft_fp = hero_vid, pre_fp, aft_fp
	self.callback = callback
	--
	local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
	--
	self:UpdateUI()
--    local filpX = HeroConfig.GetFlipX(hero_def.champ_id)
    UICreature.Set("HeroAwakeView", self.img_hero, false, hero_def.champ_id, nil, true, nil, true)
    -- UIPic.SetPic(self.img_hero, PicType.hero, hero_def.pic, HeroConfig.GetPos(hero_def.champ_id), HeroConfig.GetFlipX(hero_def.champ_id), true)

    local function callback1()
        local img_dt = wolf.UnitUIMgr:GetUINode(self.ui, "panel_fight_power/panel_hero_fp/icon/img_dt")
        UIHelper.RunImageDB(img_dt)
    end
    local function callback2()
        local img_shine = wolf.UnitUIMgr:GetUINode(self.lbl_fp_a, "img_shine")
        UIHelper.RunImageDB2(img_shine)
    	self.mask:Hide()
    end
	DoAction.RunAction(self.ui, DoActionConfig.hero_awake, {}, {callback1, callback2})
    self.ui:Show()
	--
    self.super.Start(self, self.ui, "hero_upgrade_awake_tips_6", nil, nil, true)
    self:ResetNodeOrder(self.img_hero, 4)
    self:SetCloseBtnVisible(false)
    self:SetDownTipsVisible(false)
end

function HeroAwakeView:Over()
    UICreature.Release("HeroAwakeView")
    if self.callback then
        self.callback()
    end
    self.super.Over(self)
end

function HeroAwakeView:ShowOver()
    Utils.Delay(function()
        local pos = self.img_hero:GetWorldPos()
        self.ui:AddChildAt(self.img_hero, 0)
        self.img_hero:SetLocalPos(cc.p(0, -62))
    end, 0.03)    
end

function HeroAwakeView:UpdateUI()
	local curr_skill, next_skill = HeroMgr.heroAwakeCtrl:GetHeroSkill(self.hero_vid)
	UIicon.SetItem(self.pre_skill, UIicon.HeroAwakeSkillData(curr_skill))
	UIicon.SetItem(self.aft_skill, UIicon.HeroAwakeSkillData(next_skill))

    local html_str = Utils.GenerateHtmlStr({"emperor_fight_num", "new_zhanli", 24},
                                            {self.pre_fp, "new_common", 24})
    self.lbl_fp_b:SetTextStr(html_str)
    self.lbl_fp_a:SetTextStr(tostring(self.aft_fp))

	self.lbl_intro:SetTextStr(next_skill.intro)
end

return HeroAwakeView