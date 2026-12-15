local KFOpenRuleView = class("KFOpenRuleView")

function KFOpenRuleView:ctor()
	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/kfgz_rule.layout")
	--
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout_kfgz_intro/root")
	self.common_title_back = wolf.UnitUIMgr:GetUINode(self.layout, "common_title_back")

	self.page 	    = wolf.UnitUIMgr:GetUINode(self.ui, "page_rule")
	self.rich_open  = wolf.UnitUIMgr:GetUINode(self.ui, "rich_open")
	self.rich_group = wolf.UnitUIMgr:GetUINode(self.ui, "rich_group")
	--
	self.btn_back   = wolf.UnitUIMgr:GetUINode(self.common_title_back, "root/back")
	self.btn_back:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)

	self.ruleCnt = 7
	self.preFix = "world_kfgz_rule_"
	self.disY = 5
end

function KFOpenRuleView:Start()
	self:CreateRule()
	--
	local html_group = string.format(Utils.GetString("world_kfgz_grouping"), KFGZEntranceMgr.KFGZ_INFO.zoonName)
	self.rich_group:SetTextStr(html_group)
	--
	local time = os.date("%Y/%m/%d  %H:%M:%S", Utils.TimeToGMT(KFGZEntranceMgr.KFGZ_INFO.nextTime/1000))
	local html_open = string.format(Utils.GetString("world_kfgz_next_turn_open_date"), time)
	self.rich_open:SetTextStr(html_open)
	self.ui:Show()
end

function KFOpenRuleView:Over()
	if self.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
		self.layout = nil
	end
end

function KFOpenRuleView:CreateRule()
    self.page:ClearPage()
    --
    local firstSection, secondSection = UIHelper.GetRule(self.preFix, self.ruleCnt, "new_xuanshang", 28)
    local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:SetParams(0, 8)
    rule:Start(825, firstSection, secondSection)
    local node = rule:GetNode()
    self.page:AddPage(node)
end

function KFOpenRuleView:GetRuleIntro()
    local firstSection = {}
    for i = 1, self.ruleCnt do    
        local first = Utils.GenerateHtmlStr({Utils.GetString("world_kfgz_rule_"..i), "new_xuanshang", 28})
        table.insert(firstSection, first)
    end
    return firstSection
end

return KFOpenRuleView