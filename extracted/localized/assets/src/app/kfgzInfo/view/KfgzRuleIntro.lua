local KfgzRuleIntro = class("KfgzRuleIntro")

function KfgzRuleIntro:ctor()
	self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_kfgz_rule_intro")
	--
	self.lbl_title 	 = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")
	self.page 		 = wolf.UnitUIMgr:GetUINode(self.ui, "page")
	self.panel_arrow = wolf.UnitUIMgr:GetUINode(self.ui, "panel_arrow")
end

function KfgzRuleIntro:Start(title, firstSection, ...)
	self:SetVisible(true)
    self:SetRule(title, firstSection, ...)
end

function KfgzRuleIntro:Over()
end

function KfgzRuleIntro:SetRule(title, firstSection, ...)
	self.lbl_title:SetTextStr(title)
    self.page:ClearPage()
    --
    local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:SetParams(0, 6)
    rule:Start(360, firstSection, ...)
    local node = rule:GetNode()
    self.page:AddPage(node)
end

-- @ dir:"down", "up", "left", "right"
-- @ pos:各个方向的坐标
function KfgzRuleIntro:SetArrowDir(dir, pos)
	for i=1, 4 do
		self.panel_arrow:GetChildAt(i-1):Hide()
	end
	self.panel_arrow:GetChildByName(dir):Show()
	self.panel_arrow:GetChildByName(dir):SetLocalPos(pos)
end

function KfgzRuleIntro:SetVisible(visible)
	self.ui:SetVisible(visible)
end

function KfgzRuleIntro:SetParent(parent, pos)
	self.ui:LeaveParent()
	parent:AddChild(self.ui)
	self.ui:SetLocalPos(pos)
end

function KfgzRuleIntro:GetRuleView()
	return self.ui
end

return KfgzRuleIntro