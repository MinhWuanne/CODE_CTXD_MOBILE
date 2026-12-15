local TechnologyTopCtrl = class("TechnologyTopCtrl")

function TechnologyTopCtrl:ctor()
	self.layout_root 	= nil
	self.ui_tech_active = nil
	self.ui_tech_reset 	= nil
end

function TechnologyTopCtrl:Start()
    self.layout_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/technology_top.layout")
    wolf.UnitUIMgr:GetInstance():HideUI(self.layout_root)

    self.ui_tech_active  = wolf.UnitUIMgr:GetUINode(self.layout_root, "layout/panel_tech_active")
    self.ui_tech_upgrade = wolf.UnitUIMgr:GetUINode(self.layout_root, "layout/panel_upgrade")
    self.ui_tech_reset = wolf.UnitUIMgr:GetUINode(self.layout_root, "layout/panel_reset")

    self.ui_tech_active:Hide()
    self.ui_tech_upgrade:Hide()
    self.ui_tech_reset:Hide()
end

function TechnologyTopCtrl:Over()
	if self.layout_root then
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout_root)
		self.layout_root = nil
	end
end

function TechnologyTopCtrl:ShowActiveTechView(techId, childId, status)
	PageMgr.OpenView("src.app.technologyNew.view.TechnologyActiveView", Common.Pack(techId, childId, status), Common.Pack(self.ui_tech_active))
end

function TechnologyTopCtrl:ShowUpgradeTechView(techType, techId, childId, status)
	PageMgr.OpenView("src.app.technologyNew.view.TechnologyUpgrade", Common.Pack(techType, techId, childId, status), Common.Pack(self.ui_tech_upgrade))
end

function TechnologyTopCtrl:ShowResetTechView(idx)
	PageMgr.OpenView("src.app.technologyNew.view.TechnologyResetView", Common.Pack(idx), Common.Pack(self.ui_tech_reset))
end

return TechnologyTopCtrl