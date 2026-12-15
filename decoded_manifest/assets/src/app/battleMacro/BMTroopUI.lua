local BMTroopUI = class("BMTroopUI", BattleCls.CBattlefieldDisplay)

function BMTroopUI:Init(owner)
    assert(iskindof(owner, "BMEntityTroop"))

    self.owner = owner
    self.troop = owner:GetData()

    self.ui = wolf.UnitUIMgr:CreateUITemplate("battle_macro_troop_ui")
    self.ui:NotReleaseByParent()
    self.ui:SetCreateRenderLayer(true)

    BattleCls.CBattlefieldDisplay.Init(self, self.ui, "troop ui")

    self.scalePerspectiveEnabled = false
    self.scaleInheritParent = false

    self.lblPlayerName = wolf.UnitUIMgr:GetUINode(self.ui, "player_name")

    self:UpdateUI()
end

function BMTroopUI:Dispose()
    self.imgForce = nil
    self.lblPlayerName = nil

    self.ui:LeaveParent()
    self.ui = nil

    self.owner = nil

    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function BMTroopUI:GetUIControl()
    return self.ui
end

function BMTroopUI:Show()
    self.ui:PlayShow()
end

function BMTroopUI:Hide(anim)
    if false ~= anim then
        self.ui:PlayHide()
    else
        self.ui:Hide()
    end
end

function BMTroopUI:UpdateUI()
    local nationAlias = ""
    if 0 ~= self.troop.forceId then
        if  BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
            BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
        then
            nationAlias = WXgghMgr.GetForceName(self.troop.forceId)
        else
            nationAlias = Utils.GetAliasByForceId(self.troop.forceId)
        end
        nationAlias = wolf.TranslateMgr:GetInstance():GetText(nationAlias)
        nationAlias = nationAlias .. " "
    end
    self.lblPlayerName:SetTextTemplate("new_" .. Utils.GetAreaType(self.troop.forceId))
    self.lblPlayerName:SetTextStr(nationAlias .. wolf.TranslateMgr:GetInstance():GetText(self.troop.troopName))
end

return BMTroopUI

