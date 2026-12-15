local AstrologyPreview = class("AstrologyPreview", require "src.app.common.view.UIDialogNew")

function AstrologyPreview:ctor(ui)
	self.ui = ui

	self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")	
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:SetBoxItem(evt)
	end)

    self.super.ctor(self, DialogType.tishi)
end

function AstrologyPreview:Start(list)
	self.list = list
	self.box:SetItemNum(#list)
    self.super.Start(self, self.ui, "draw_card_tavern_tavern")
end

function AstrologyPreview:Over()
    self.super.Over(self)
end

function AstrologyPreview:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local data = self.list[index]

    UIicon.SetItem(ui, UIicon.JiangxingDataWithName(data))
end

return AstrologyPreview