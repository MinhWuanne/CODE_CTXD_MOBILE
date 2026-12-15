local EscortActView = class("EscortActView")

function EscortActView:ctor( owner )
	self.owner = owner

    self.taskInfo = nil

    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/escort_activity.layout")        
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")

    self.panel_rule = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rule")
    self.page = wolf.UnitUIMgr:GetUINode(self.panel_rule, "page")
    self.btn_rule    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule")
    --
    TouchEffect.AddTouchFunc(Touch.release, "EscortActView", function()
        self.panel_rule:Hide()
    end)
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self.panel_rule:Show()
        self:ShowRule()
    end)
    self.ui:Hide()
end

function EscortActView:Start()
    self.ui:Show()
end

function EscortActView:Over()
    self.ui:Hide()
    TouchEffect.RemoveTouchFunc(Touch.release, "EscortActView")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/escort_activity.layout")
end

function EscortActView:ShowRule()
    self.page:ClearPage()    
    --
    local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:SetParams(0)
    local firstSection, secondSection = UIHelper.GetRule("activity_escort_rule_", 5, "new_common", 24)
    rule:Start(350, firstSection, secondSection)
    local node = rule:GetNode()
    self.page:AddPage(node)
end

return EscortActView