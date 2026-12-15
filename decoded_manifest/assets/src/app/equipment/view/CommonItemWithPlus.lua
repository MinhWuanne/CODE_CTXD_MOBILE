local CommonItemWithPlus = class("CommonItemWithPlus")

function CommonItemWithPlus:ctor(item, touch_cancel)
	self.item = item
	self.touch_cancel = touch_cancel -- 点击取消选中，显示加号
	--
    local panel_btn_plus = wolf.UnitUIMgr:CreateUITemplate("panel_btn_plus")
    self.user_bottom = UIicon.GetNodeUserInBtnBottom(self.item, true)
    self.user_bottom:AddChild(panel_btn_plus)
    panel_btn_plus:SetNodeName("panel_btn_plus")
end

function CommonItemWithPlus:Start(data, show_plus, selectFunc)
	self:SetItem(data, show_plus, selectFunc)
end

function CommonItemWithPlus:Over()
end

function CommonItemWithPlus:SetItem(data, show_plus, selectFunc)
	self.user_bottom:SetVisible(show_plus and true or false)
	UIicon.SetItem(self.item, data, function()
		if not self.user_bottom:IsVisible() and self.touch_cancel then
			UIicon.SetItem(self.item, UIicon.CultivateEquipIconData({}))
			self.user_bottom:SetVisible(true)
			if "function" == type(self.touch_cancel) then
				self.touch_cancel()
				self:ClearUserNodeOnBtn()
			end
		else
	        if selectFunc and "function" == type(selectFunc) then
	        	selectFunc()
        	end
        end
    end)
end

function CommonItemWithPlus:SetUserNodeOnBtn(create_func, node_name)
	local on_btn = UIicon.GetNodeUserInBtnTop(self.item, false)
	local child = on_btn:GetChildByName(node_name)
	child = create_func(child)
	child:SetNodeName(node_name)
	on_btn:AddChild(child)
end

function CommonItemWithPlus:ClearUserNodeOnBtn()
	UIicon.GetNodeUserInBtnTop(self.item, false):ClearChild()
end

function CommonItemWithPlus:GetItem()
	return self.item
end

return CommonItemWithPlus