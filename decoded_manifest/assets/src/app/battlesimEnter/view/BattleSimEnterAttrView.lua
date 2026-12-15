local BattleSimEnterAttrView = class("BattleSimEnterAttrView")

--rule
function BattleSimEnterAttrView:ctor(layout)

    self.layout = layout
    self.root = wolf.UnitUIMgr:GetUINode(layout, "panel")
    self.attr_info = {}

    local run = wolf.UnitUIMgr:GetUINode(self.root, "run")
    run:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.CloseView()
    end)
    local back = wolf.UnitUIMgr:GetUINode(self.root, "back")
    back:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.CloseView()
    end)
end

function BattleSimEnterAttrView:Start( callback )
    self.callback = callback
    self:RegisterEditBoxEvent()
    self.layout:Show()
end

function BattleSimEnterAttrView:Over()
    self.layout:Hide()

    if self.callback then
        self.callback(self.attr_info)
    end

end

function BattleSimEnterAttrView:ValueChange( key, value )
    print("BattleSimEnterAttrView:ValueChange")
    print(key)
    print(value)
    self.attr_info[key] = value
end

--rule
function BattleSimEnterAttrView:RegisterEditBoxEvent()
    local count = self.root:GetChildNum()
    for i=0,count -1 do
        local child = self.root:GetChildAt(i)
        local key = child:GetNodeName()

        if key ~= "run" and key ~= "back" then
            child:RemoveEventLua(Evt.Evt_Core_UI_EditBox_Edit_End)
            child:SetText("")
            child:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
                local text = child:GetText()
                self:ValueChange(key,text)
            end)
        end
    end
end



return BattleSimEnterAttrView