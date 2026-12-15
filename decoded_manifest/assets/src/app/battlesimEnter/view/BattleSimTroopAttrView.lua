local BattleSimTroopAttrView = class("BattleSimTroopAttrView",require("src.app.common.view.UIDialogNew"))

--rule
function BattleSimTroopAttrView:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.root = root
    self.root:Show()
    self.attr_box = wolf.UnitUIMgr:GetUINode(self.root, "box")
    self.attr_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()
        self:ShowAttr(item, index)
    end)
end

function BattleSimTroopAttrView:Start(troop_infos)
    self.super.Start(self, self.root, true, true, nil, false, false)
    self:SetTitle("soldier_attr_detail")
    self.troop_infos = {}
    for name,value in pairs(troop_infos) do
        self.troop_infos[#self.troop_infos + 1] = name..",1,".. tostring(value)
    end
    self.attr_box:SetItemNum(#self.troop_infos)
end

function BattleSimTroopAttrView:Over()
    self.root:Hide()
    self.super.Over(self)
end

--Attr
function BattleSimTroopAttrView:ShowAttr( item, idx)
    local info = self.troop_infos[idx]
    print(info)
    local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
    attrDef:SetData(info)
    local label_info = wolf.UnitUIMgr:GetUINode(item, "label_info")
    label_info:SetTextStr(attrDef:GetNameString("").." : "..attrDef:GetValueString(""))
end



return BattleSimTroopAttrView