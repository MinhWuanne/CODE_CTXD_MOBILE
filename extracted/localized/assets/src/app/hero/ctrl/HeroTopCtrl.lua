local HeroTopCtrl = class("HeroTopCtrl")

function HeroTopCtrl:ctor()
    self.layout_top = nil
    self.ui_upqual_act = nil
    self.ui_hero_fate = nil
    self.ui_hero_quality_upgraded = nil
    self.ui_hero_star_upgraded = nil
    self.ui_convert_hero_piece = nil
    self.ui_hero_attr_detail = nil
    self.ui_hero_quality_detail = nil
    self.ui_hero_awake = nil
    self.ui_hero_official = nil
    self.ui_awake_attr = nil
end

function HeroTopCtrl:Start()
    self.layout_top = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/hero_top.layout")
    wolf.UnitUIMgr:GetInstance():ToTop(self.layout_top)

    self.ui_upqual_act = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_upquality_action/root")
    self.ui_hero_fate = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_fate_active/root")
    self.ui_hero_lv_upgraded = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_hero_lv_upgrade/root")
    self.ui_hero_quality_upgraded = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_hero_quality_upgraded/root")
    self.ui_hero_attr_detail = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_hero_attr_look/root")
    self.ui_hero_quality_detail = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_hero_quality_details/root")
    self.ui_hero_awake = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_hero_awake/root")
    self.ui_hero_official = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_official_upgrade/root")
    self.ui_awake_attr = wolf.UnitUIMgr:GetUINode(self.layout_top, "layout_awake_detail/root")
    self.ui_universal_piece = wolf.UnitUIMgr:GetUINode(self.layout_top, "Layout_universal_piece/root")
    self.common_ui_auto = wolf.UnitUIMgr:GetUINode(self.layout_top, "common_ui_auto_other")

    self.ui_hero_fate:Hide()
    self.ui_hero_lv_upgraded:Hide()
    self.ui_hero_quality_upgraded:Hide()
    self.ui_hero_attr_detail:Hide()
    self.ui_hero_quality_detail:Hide()
    self.ui_hero_official:Hide()
    self.ui_hero_awake:Hide()
    self.common_ui_auto:Hide()
    self.ui_universal_piece:Hide()
    self.ui_awake_attr:Hide()
end

function HeroTopCtrl:Over()
    if self.layout_top then
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout_top)
        self.layout_top = nil        
    end
end

function HeroTopCtrl:ShowHeroLvUpgrade(hero_vid)
    PageMgr.OpenView("src.app.hero.view.HeroLvUpgradeView", Common.Pack(hero_vid), Common.Pack(self.ui_hero_lv_upgraded))
end

function HeroTopCtrl:ShowUpQualActView(champid, callback)
    PageMgr.OpenView("src.app.hero.view.HeroUpQualAct", Common.Pack(champid,callback), Common.Pack(self.ui_upqual_act))
end

function HeroTopCtrl:ShowHeroQualityUpdated(hero_vid, before, after, callback)
    PageMgr.OpenView("src.app.hero.view.HeroQualityUpgradedView", Common.Pack(hero_vid, before, after, callback), Common.Pack(self.ui_hero_quality_upgraded))
end

function HeroTopCtrl:ShowHeroStarUpdated(hero_vid, before, after, callback)
    PageMgr.OpenView("src.app.hero.view.HeroStarUpgradedView", Common.Pack(hero_vid, before, after, callback), Common.Pack(self.ui_hero_star_upgraded))
end

function HeroTopCtrl:ShowConvertHeroPieceView(target_hero_vid, need_num, has_num, callback)
    PageMgr.OpenView("src.app.hero.view.ConvertHeroPieceView", Common.Pack(target_hero_vid, need_num, has_num, callback), Common.Pack(self.ui_convert_hero_piece))
end

function HeroTopCtrl:ShowHeroAttrDetail(heroDef)
    PageMgr.OpenView("src.app.hero.view.HeroAttrDetailView", Common.Pack(heroDef), Common.Pack(self.ui_hero_attr_detail))
end

function HeroTopCtrl:ShowHeroQualityDetail(hero_vid)
    PageMgr.OpenView("src.app.hero.view.HeroQualityDetailsView", Common.Pack(hero_vid), Common.Pack(self.ui_hero_quality_detail))
end

function HeroTopCtrl:ShowHeroFateActive(hero_vid, index, callback)
    PageMgr.OpenView("src.app.hero.view.HeroFateActive", Common.Pack(hero_vid, index, callback), Common.Pack(self.ui_hero_fate))
end

function HeroTopCtrl:ShowHeroOfficialView(hero_vid)
    PageMgr.OpenView("src.app.hero.view.HeroOfficialUpgradView", Common.Pack(hero_vid), Common.Pack(self.ui_hero_official))
end

function HeroTopCtrl:ShowHeroAwakeAttr(_tData)
    PageMgr.OpenView("src.app.hero.view.HeroAwakeAttr", Common.Pack(_tData), Common.Pack(self.ui_awake_attr))
end

function HeroTopCtrl:ShowHeroAwakeView(hero_vid, pre_fp, aft_fp, callback)
    PageMgr.OpenView("src.app.hero.view.HeroAwakeView", Common.Pack(hero_vid, pre_fp, aft_fp, callback), Common.Pack(self.ui_hero_awake))
end

function HeroTopCtrl:ShowUniversalPieceView(hero_vid, callback)
    PageMgr.OpenView("src.app.hero.view.UniversalPieceView", Common.Pack(hero_vid, callback), Common.Pack(self.ui_universal_piece))
end

function HeroTopCtrl:ShowCommonUIAuto()
    self.common_ui_auto:Show()
    self.layout_top:AddChild(self.common_ui_auto)
end

function HeroTopCtrl:HideCommonUIAuto()
    self.common_ui_auto:Hide()
end

function HeroTopCtrl:ToTop()
    wolf.UnitUIMgr:GetInstance():ToTop(self.layout_top)
end

return HeroTopCtrl