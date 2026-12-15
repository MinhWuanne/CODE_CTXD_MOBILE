local addictionView = class("addictionView")

function addictionView:ctor( )
	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/addiction.layout", true)

	self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")

	self.text_name = ""
	self.text_id = ""

	wolf.UnitUIMgr:GetUINode(self.root, "ui_btn_yellow/btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
		self:SetRealName()
	end)
	wolf.UnitUIMgr:GetUINode(self.root, "close"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
		PageMgr.CloseView()
	end)

    local edit_name = wolf.UnitUIMgr:GetUINode(self.root, "Panel_name/Select_area/edit_name")
    edit_name:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End, function (  )
        self.text_name = edit_name:GetText()
    end)

    local edit_id = wolf.UnitUIMgr:GetUINode(self.root, "Panel_id/Select_area/edit_id")
    edit_id:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        self.text_id = edit_id:GetText()
    end)
end

function addictionView:Start( is_need_exit )
	self.root:Show()
	self.is_need_exit = is_need_exit
end

function addictionView:Over()
	self.root:Hide()
	--
	wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/addiction.layout")
	if self.is_need_exit then
		os.exit(0)
	end
end

function addictionView:SetRealName()
	if     self.text_name == "" then
		MessageInfo.ShowMsgError("请输入姓名！")
	elseif self.text_id == "" then
		MessageInfo.ShowMsgError("请输入您的身份证号！")
	else
		SdkMgr.CallSetRealName(self.text_name, self.text_id, function ( ... )
			MessageInfo.ShowMsgError("即将发送认证通知")
			self.is_need_exit = false
			SdkMgr.GetRoleInfoComplete()
			PageMgr.CloseView()
			MessageInfo.ShowMsgError("同步成功")
		end)
	end
end

return addictionView