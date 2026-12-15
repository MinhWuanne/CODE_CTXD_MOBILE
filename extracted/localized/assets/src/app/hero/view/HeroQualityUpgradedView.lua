local HeroQualityUpgradedView = class("HeroQualityUpgradedView", require "src.app.common.view.UIDialogNew")

function HeroQualityUpgradedView:ctor(ui)
    if nil == self.root then
        self.hero_vid = HeroMgr.HERO_VID_NONE
        self.hero_def_before = nil
        self.hero_def_after = nil
        self.callback = nil

        self.ui = ui
        self.mask           = wolf.UnitUIMgr:GetUINode(self.ui, "mask")
        self.img_hero       = wolf.UnitUIMgr:GetUINode(self.ui, "img_hero")
        self.icon_arms      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_name_b/icon_arms")
        self.rich_name_b    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_name_b/rich_name")
        self.rich_name_a    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_name_a/rich_name")
        self.panel_reward   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_reward")
        self.lbl_gift       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_reward/lbl_gift")
        self.rich_reward    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_reward/rich_reward")

        self.lbl_fp_b = wolf.UnitUIMgr:GetUINode(self.ui, "panel_fight_power/panel_hero_fp/rich_fp")
        self.lbl_fp_a = wolf.UnitUIMgr:GetUINode(self.ui, "panel_fight_power/lbl_fp_a")
        self.icon_att = wolf.UnitUIMgr:GetUINode(self.ui, "panle_pre/panel_att")
        self.lbl_att_b = wolf.UnitUIMgr:GetUINode(self.ui, "panle_pre/lbl_att_b")
        self.lbl_att_a = wolf.UnitUIMgr:GetUINode(self.ui, "panle_aft/lbl_att_a")
        self.icon_def = wolf.UnitUIMgr:GetUINode(self.ui, "panle_pre/panel_def")
        self.lbl_def_b = wolf.UnitUIMgr:GetUINode(self.ui, "panle_pre/lbl_def_b")
        self.lbl_def_a = wolf.UnitUIMgr:GetUINode(self.ui, "panle_aft/lbl_def_a")
        self.icon_hp = wolf.UnitUIMgr:GetUINode(self.ui, "panle_pre/panel_hp")
        self.lbl_hp_b = wolf.UnitUIMgr:GetUINode(self.ui, "panle_pre/lbl_hp_b")
        self.lbl_hp_a = wolf.UnitUIMgr:GetUINode(self.ui, "panle_aft/lbl_hp_a")

        self.mask:Show()

        self.super.ctor(self, DialogType.huode)
    end
end

function HeroQualityUpgradedView:Start(hero_vid, before, after, callback)
    if nil == self.ui or self.ui:IsVisible() then return end
    -- 设置不显示tips
    TipsMgr.SetTipsShowStatus(false)

    self.hero_vid = hero_vid
    self.hero_def_before = before
    self.hero_def_after = after
    self.callback = callback

    if DEBUG_MODE_CC == 3 then
        self.hero_def_before = {
            name = "aaaaa",
            quality_lv = 1,
            champ_id = 32,
            pic = "caiwenji",
            role = 1,
            fight_power = 1000,
            att = 100,
            def = 100,
            hp_max = 100,
        }
        self.hero_def_after = {
            name = "aaaaa",
            quality_lv = 1,
            champ_id = 32,
            pic = "caiwenji",
            role = 1,
            fight_power = 1000,
            att = 100,
            def = 100,
            hp_max = 100,
        }
        self.upgrade_quality_data = {
            name = "dddddddd",
            intro = "dddddddddd",
        }
    end

    self:SetUI_()

    self.ui:Show()

    local function callback1()
        local img_dt = wolf.UnitUIMgr:GetUINode(self.icon_arms, "img_dt")
        UIHelper.RunImageDB(img_dt)
    end
    local function callback2()
        local img_shine = wolf.UnitUIMgr:GetUINode(self.rich_name_a, "img_shine")
        UIHelper.RunImageDB2(img_shine)
        local panel_name_a = wolf.UnitUIMgr:GetUINode(self.ui, "panel_name_a")
        self:TextNodeScale(self.hero_def_after.name, self.rich_name_a:GetLocalPos(), "new_ts2", 30, panel_name_a)
    end
    local function callback3()
        local gift = ""
        if DEBUG_MODE_CC == 3 then
            gift = "晕晕晕晕晕晕"
        else
            local upgrade_quality_data = HeroMgr.heroQualityCtrl:GetHeroQualityData(self.hero_vid)
            gift = upgrade_quality_data.name[self.hero_def_before.quality_lv]
        end
        self:TextNodeScale(gift, self.lbl_gift:GetLocalPos(), "new_zhanli", 28, self.panel_reward)
    end
    local function callback4()
        local img_dt = wolf.UnitUIMgr:GetUINode(self.ui, "panel_fight_power/panel_hero_fp/icon/img_dt")
        UIHelper.RunImageDB(img_dt)
    end
    local function callback5()
        local img_shine = wolf.UnitUIMgr:GetUINode(self.lbl_fp_a, "img_shine")
        UIHelper.RunImageDB2(img_shine)
    end
    local function callback6()
        self.mask:Hide()
        self:SetCloseBtnVisible(true)
        GuideMgr.CheckShow()
    end
    DoAction.RunAction(self.ui, DoActionConfig.soldierUpgradeQuality, {}, {callback1, callback2, callback3, callback4, callback5, callback6})

    self.super.Start(self, self.ui, "hero_upquality_success", nil, nil, true)
    self:ResetNodeOrder(self.img_hero, 4)
    self:SetCloseBtnVisible(false)
    self:SetDownTipsVisible(false)
end

function HeroQualityUpgradedView:ShowOver()
    Utils.Delay(function()
        local pos = self.img_hero:GetWorldPos()
        self.ui:AddChildAt(self.img_hero, 0)
        self.img_hero:SetLocalPos(cc.p(0, -62))
    end, 0.03)    
end

function HeroQualityUpgradedView:OnHideOver()
    -- 解除升级屏蔽
    UpgradeMgr.SetLevelUpState(true)
end

function HeroQualityUpgradedView:Over()
    if self.callback then
        self.callback()
        self.callback = nil

        self.hero_def_before = nil
        self.hero_def_after = nil
    end
    TipsMgr.SetTipsShowStatus(true)
    UICreature.Release("HeroQualityUpgradedView")
    self.super.Over(self)
end

function HeroQualityUpgradedView:SetUI_()
    local upgrade_quality_data = {}
    if DEBUG_MODE_CC == 3 then
        upgrade_quality_data = self.upgrade_quality_data
    else
        upgrade_quality_data = HeroMgr.heroQualityCtrl:GetHeroQualityData(self.hero_vid)
    end
    local name_b = ""
    if self.hero_def_before.quality_lv == 1 then
        name_b = Utils.GenerateHtmlStr({self.hero_def_before.name, "new_common", 30})
    else
        name_b = Utils.GenerateHtmlStr({self.hero_def_before.name, "new_common", 30},
                                        {"+"..self.hero_def_before.quality_lv-1, "new_common", 30})
    end
    local name_a = Utils.GenerateHtmlStr({self.hero_def_after.name, "new_ts2", 30},
                                          {"+"..self.hero_def_after.quality_lv-1, "new_ts2", 30})
    self.rich_name_b:SetTextStr(name_b)
    self.rich_name_a:SetTextStr(name_a)

    local pos = HeroConfig.GetPos(self.hero_def_before.champ_id)
--    local flipX = HeroConfig.GetFlipX(self.hero_def_before.champ_id)
    -- UIPic.SetPic(self.img_hero, PicType.hero, self.hero_def_before.pic, pos, flipX, true)
    UICreature.Set("HeroQualityUpgradedView", self.img_hero, false, self.hero_def_before.champ_id, nil, true, nil, true)
    self.icon_arms:SetImageInfo(Utils.GetHeroArms(self.hero_def_before.role, "icon_bingzhong_"))

    -- skill intro
    local html_str = Utils.GenerateHtmlStr({upgrade_quality_data.intro[self.hero_def_before.quality_lv], "new_common_24"})
    self.rich_reward:SetTextStr(html_str)
    -- skill name
    local name = upgrade_quality_data.name[self.hero_def_before.quality_lv]
    self.lbl_gift:SetTextStr(name)
    local reward_size = self.panel_reward:GetSize()
    local txt_size = self.lbl_gift:GetContentSize()
    local posx = (reward_size.x - txt_size.x - 132)/2
    wolf.UnitUIMgr:GetUINode(self.panel_reward, "lbl_unlock"):SetLocalPos(cc.p(posx, 48))
    self.lbl_gift:SetLocalPos(cc.p(posx+132, 48))
    -- fightpower
    local html_str = Utils.GenerateHtmlStr({"emperor_fight_num", "new_zhanli", 24},
                                            {self.hero_def_before.fight_power, "new_common", 24})
    self.lbl_fp_b:SetTextStr(html_str)
    self.lbl_fp_a:SetTextStr(tostring(self.hero_def_after.fight_power))
    self.lbl_att_b:SetTextStr(tostring(self.hero_def_before.att))
    self.lbl_att_a:SetTextStr(tostring(self.hero_def_after.att))
    Utils.CreateHeroAttrNode(self.icon_att, "att")
    self.lbl_def_b:SetTextStr(tostring(self.hero_def_before.def))
    self.lbl_def_a:SetTextStr(tostring(self.hero_def_after.def))
    Utils.CreateHeroAttrNode(self.icon_def, "def")
    self.lbl_hp_b:SetTextStr(tostring(self.hero_def_before.hp_max))
    self.lbl_hp_a:SetTextStr(tostring(self.hero_def_after.hp_max))
    Utils.CreateHeroAttrNode(self.icon_hp, "maxHp")
end

function HeroQualityUpgradedView:TextNodeScale(txt, pos, template, font_size, parent)
    local txt_n = display.newText()
    txt_n:SetAnchorPoint(cc.p(0.5, 0.5))
    parent:AddChild(txt_n)
    local textdata = txt_n:GetTextData()
    textdata:SetFontSize(font_size)
    textdata:SetFontTemplate(template)
    textdata:SetText(txt)
    txt_n:SetText(textdata)
    local txt_size = txt_n:GetContentSize()
    local x = pos.x + txt_size.x/2
    local y = pos.y + txt_size.y/2
    txt_n:SetLocalPos(cc.p(x, y))

    local scale = wolf.DoScaleTo:Create(0.5, 3)
    local fadeout = wolf.DoFadeOut:Create(0.5)
    local sp = wolf.DoSpawn:Create(scale, fadeout)
    local callback = wolf.DoCallFunc:Create(function()
        txt_n:LeaveParent()
        txt_n:UnActive()
    end)
    txt_n:RunAction(wolf.DoSequence:Create(sp, callback))
end

function HeroQualityUpgradedView:GetCloseBtn()
    return self._close_btn
end

return HeroQualityUpgradedView