local Question = class("Question", require "src.app.capital.view.buildings.CapBuildingItem")

function Question:ctor(buildingId)
    self.super.ctor(self, buildingId)

    self.uiNode = wolf.UnitUIMgr:CreateUITemplate("capital_building_ui_question")
    local uiSize = self.uiNode:GetRect()
    self.uiNode:SetLocalPos(cc.pSub(self.pos, cc.p(uiSize.w / 2, uiSize.h / 2)))
    
    self.pnlName = wolf.UnitUIMgr:GetUINode(self.uiNode, "Panel_name")
    self.pnlName.lblName = wolf.UnitUIMgr:GetUINode(self.pnlName, "Label_name")

    local data = CapitalMgr.data.buildings[self.buildingId]
    self.pnlName.lblName:SetTextStr(data.name)
end

function Question:Dispose()
    self.uiNode:UnActive()
    self.uiNode = nil

    self.super.Dispose(self)
end

function Question:UpdateState(isUnlocked, isUpgradingStarted, isUpgraded)
    local data = CapitalMgr.data.buildings[self.buildingId]

    if not data.visible then
        self.buildingNode:Hide()
        self.uiNode:Hide()
    
    else
        self.buildingNode:Show()
        self.uiNode:Show()
    end
end

function Question:OnClick()
    PageMgr.OpenMgr("EssayQuestionMgr")
end

function Question:OnClickOfLocked()
    self:OnClick()
end

return Question