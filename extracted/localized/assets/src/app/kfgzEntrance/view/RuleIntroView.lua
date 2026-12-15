local RuleIntroView = class("RuleIntroView", require "src.app.common.view.UIDialogNew")

function RuleIntroView:ctor(ui)
	self.ui = ui
	self.page = wolf.UnitUIMgr:GetUINode(self.ui, "page")

	self.ruleCnt = 7
	self.preFix = "world_kfgz_rule_"
	self.disY = 10

    self.super.ctor(self, DialogType.tishi)
end

function RuleIntroView:Start()
	self.page:ClearPage()
	for i = 1, self.ruleCnt do
		local node = self:CreateDetailTemplate(i)
		self.page:AddPage(node)
	end
    self.super.Start(self, self.ui, "arena_fight_rank")
end

function RuleIntroView:Over()
	self.ui:Hide()
    self.super.Over(self)
end

function RuleIntroView:CreateDetailTemplate(idx)
	local node = wolf.UnitUIMgr:CreateUITemplate("ui_panel_template")

	local rule_str  = Utils.GenerateHtmlStr({Utils.GetString(self.preFix..idx), "new_common_24", 28})
	local n_size 	= UIHelper.CalcSizeRichText(rule_str, 1076)
	local rich_rule = UIHelper.CreateRichText(rule_str, n_size.x)
	UIHelper.SetUISize(node, n_size.x, n_size.y+self.disY)
	node:AddChild(rich_rule)
	rich_rule:SetLocalPos(cc.p(0, self.disY/2))

	return node
end

return RuleIntroView