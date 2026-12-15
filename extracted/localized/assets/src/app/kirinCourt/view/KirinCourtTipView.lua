local KirinCourtTipView = class("KirinCourtTipView",require("src.app.common.view.UIDialogNew"))

function KirinCourtTipView:ctor(  )
    self.super.ctor(self, DialogType.tishi)
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/kirinCourtTip.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/root")
end

function KirinCourtTipView:Over( )
    self.super.Over(self)
end

function KirinCourtTipView:OnHideOver(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function KirinCourtTipView:Start( data )
    local label = wolf.UnitUIMgr:GetUINode(self.root, "label_king/label")
    label:SetTextStr(data.kingName) 

    label = wolf.UnitUIMgr:GetUINode(self.root, "label_counsellor/label")
    local name = data.counsellorName or ""
    if name:len() < 1 then
        name = "kirin_court_none_tip"
    end
    label:SetTextStr(name) 

    label = wolf.UnitUIMgr:GetUINode(self.root, "label_one/label1")
    local name = data.formalOnePin1 or ""
    if name:len() < 1 then
        name = "kirin_court_none_tip"
    end
    label:SetTextStr(name)

    label = wolf.UnitUIMgr:GetUINode(self.root, "label_one/label2")
    local name = data.formalOnePin2 or ""
    if name:len() < 1 then
        name = "kirin_court_none_tip"
    end
    label:SetTextStr(name)

    label = wolf.UnitUIMgr:GetUINode(self.root, "label_two/label1")
    local name = data.congOnePin1 or ""
    if name:len() < 1 then
        name = "kirin_court_none_tip"
    end
    label:SetTextStr(name)

    label = wolf.UnitUIMgr:GetUINode(self.root, "label_two/label2")
    local name = data.congOnePin2 or ""
    if name:len() < 1 then
        name = "kirin_court_none_tip"
    end
    label:SetTextStr(name)
    self.super.Start(self, self.root, "capital_building_details_output", false, true, true, nil)
end

return KirinCourtTipView