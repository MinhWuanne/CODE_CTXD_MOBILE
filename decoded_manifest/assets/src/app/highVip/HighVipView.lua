local HighVipView = class("HighVipView")

function HighVipView:ctor()
	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/highVip.layout")

	self.vip_limit = 7
	self.getInfoID = nil
	self.setInfoID = nil

	self.telInfo = ""
	self.birthInfo = ""
	self.qqInfo = ""
	self.setStatus = false

	self.ui 		 = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root")
	self.con 		 = wolf.UnitUIMgr:GetUINode(self.ui, "con")
	--
	self.modal = Utils.AddModal(self.ui, 220)
end

function HighVipView:Start()
	if 76 == LoginFileServer.product_id then
		self.con:SetIndex(1)
		self.product = wolf.UnitUIMgr:GetUINode(self.con, tostring(LoginFileServer.product_id))
		self:ConfigProductID_76()
	else
		self.con:SetIndex(0)
		self.product = wolf.UnitUIMgr:GetUINode(self.con, tostring(1))
		self:ConfigProductID_nor()
	end
end

function HighVipView:Over()
	if self.getInfoID then
		Network.Remove_B(self.getInfoID)
		self.getInfoID = nil
	end
	if self.setInfoID then
		Network.Remove_B(self.setInfoID)
		self.setInfoID = nil
	end
	Utils.RemoveModal(self.modal, true)
	wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/highVip.layout")
end

function HighVipView:ConfigProductID_nor()
	self.img_qr 	 = wolf.UnitUIMgr:GetUINode(self.product, "img_qr")
	self.btn_concern = wolf.UnitUIMgr:GetUINode(self.product, "btn_concern")
	self.btn_save 	 = wolf.UnitUIMgr:GetUINode(self.product, "btn_save")
	self.btn_close 	 = wolf.UnitUIMgr:GetUINode(self.product, "btn_close")

	self.lbl_condition = wolf.UnitUIMgr:GetUINode(self.product, "lbl_condition")
	self.edit_tel      = wolf.UnitUIMgr:GetUINode(self.product, "edit_tel")
	self.edit_birth    = wolf.UnitUIMgr:GetUINode(self.product, "edit_birth")
	self.edit_qq       = wolf.UnitUIMgr:GetUINode(self.product, "edit_qq")
	self.rich_vip      = wolf.UnitUIMgr:GetUINode(self.product, "rich_vip")

	self.rich_vip:SetTextStr(Utils.GenerateOtherHtmlStr(
		Utils.GetString("high_vip_privilege_title"),
		{temp = "new_special2", size = 46},
		{temp = "new_special2", size = 38},
		{temp = "new_special2", size = 46}
	))

	self.edit_tel:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End, function()
		self.telInfo = self.edit_tel:GetText()
	end)
	self.edit_birth:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End, function()
		self.birthInfo = self.edit_birth:GetText()
	end)
	self.edit_qq:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End, function()
		self.qqInfo = self.edit_qq:GetText()
	end)

	UIbtn.MakeBtn(self.btn_concern, "high_vip_save_qr_code", function()
		SdkMgr.CallSaveImageToAlbum(true, self.img_qr, function()
			MessageInfo.ShowMsgNormal("high_vip_save_qr_success")
		end)
	end)
	--
	UIbtn.MakeBtn(self.btn_save, "high_vip_save_self_info", function()
		self:SetInfo(self.telInfo, self.birthInfo, self.qqInfo)
	end)
	--
	self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)
	--
	for i = 1, 3 do
		local rich = wolf.UnitUIMgr:GetUINode(self.product, "rich_package"..i)
		local str = Utils.GenerateOtherHtmlStr(Utils.GetString("high_vip_package_"..i),
			{temp = "new_chengchi_caozuo4", size = 20},
			{temp = "new_touxiang_caozuo", size = 20}
		)
		rich:SetTextStr(str)
	end
	self.lbl_condition:SetTextStr(string.format(Utils.GetString("high_vip_concern_condition"), self.vip_limit))
	local function SetEdit()
		self.edit_tel:SetText(self.telInfo)
		self.edit_birth:SetText(self.birthInfo)
		self.edit_qq:SetText(self.qqInfo)
	end
	self:GetInfo(SetEdit)
end

function HighVipView:ConfigProductID_76()
	self.img_qr = wolf.UnitUIMgr:GetUINode(self.product, "img_qr")
	self.btn_close = wolf.UnitUIMgr:GetUINode(self.product, "btn_close")
	self.btn_save = wolf.UnitUIMgr:GetUINode(self.product, "btn_save")
	self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.CloseView()
	end)
	self.btn_save:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		SdkMgr.CallSaveImageToAlbum(true, self.img_qr, function()
			MessageInfo.ShowMsgNormal("high_vip_save_qr_success")
		end)
	end)
end

function HighVipView:GetInfo(callback)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
			self.setStatus = recv_data.data.status
			self.telInfo = recv_data.data.phoneNumber or ""
			self.birthInfo = recv_data.data.birthday or ""
			self.qqInfo = recv_data.data.imNumber or ""
        	if callback then
        		callback()
        	end
        end
	end
	self.getInfoID = Network.Send_B("vip@getGoldenVip", {}, Recv)
end

function HighVipView:SetInfo(tel, birth, qq)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	MessageInfo.ShowMsgNormal("high_vip_save_info_success")
        end
	end
	self.setInfoID = Network.Send_B("vip@addGoldenVip", {phoneNumber=tel, birthday=birth, imNumber = qq}, Recv)
end

return HighVipView