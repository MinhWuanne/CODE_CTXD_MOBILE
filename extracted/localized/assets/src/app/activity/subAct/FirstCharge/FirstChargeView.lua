local FirstChargeView = class("FirstChargeView")

function FirstChargeView:ctor()
	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/first_charge.layout")

	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "first_charge/root")
	self.btn_charge    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_charge")
	self.img_recved    = wolf.UnitUIMgr:GetUINode(self.ui, "img_recved")
	self.btn_close     = wolf.UnitUIMgr:GetUINode(self.ui, "btn_close")
	self.icon_hero     = wolf.UnitUIMgr:GetUINode(self.ui, "icon_hero")
	self.particle      = wolf.UnitUIMgr:GetUINode(self.ui, "particle")
	self.panel_rewards = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rewards")
	self.rich_give	   = wolf.UnitUIMgr:GetUINode(self.ui, "rich_give")
	self.rich_intro	   = wolf.UnitUIMgr:GetUINode(self.ui, "rich_intro")

	self.btn_charge:Hide()
	self.img_recved:Hide()
	self.ui:Hide()

	self.rewards = {}
	self.isCharged = false
	self.action = nil
	--
	UIbtn.MakeBtn(self.btn_charge, "san_slg_common_to_charge", function()
		if not self.isCharged then
	        --
			if self.action then
				wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
				self.particle:SetLocalPos(cc.p(108, -117))
				self.action = nil
			end
			PageMgr.CloseStackView("FirstChargeView")
			PageMgr.OpenMgr("ChargeMgr")
		else
			self:RecvReward()
		end
	end)

	self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)

	local forceId = tonumber(PlayerData and (PlayerData.force or PlayerData.forceId)) or 2
	local giveStr = Utils.GetString("first_charge_give_soldier")
	local bgPath  = "Data/Art/UI_new/first_charge_bg_vn.jpg"
	if forceId == 1 then
		giveStr = "Nạp lần đầu #1 KNB# nhận ngay# Độc Nhãn Hạ Hầu Đôn"
		bgPath  = "Data/Art/UI_new/first_charge_bg_wei.jpg"
	elseif forceId == 3 then
		giveStr = "Nạp lần đầu #1 KNB# nhận ngay# Giang Đông Lục Tốn"
		bgPath  = "Data/Art/UI_new/first_charge_bg_wu.jpg"
	end

	self.rich_give:SetTextStr(Utils.GenerateOtherHtmlStr(
		giveStr,
		{temp = "new_common", size = 19},
		{temp = "new_zhanli", size = 22},
		{temp = "new_common", size = 19},
		{temp = "new_zhanli", size = 22}
	))
	local rgPos = self.rich_give:GetLocalPos()
	if rgPos then self.rich_give:SetLocalPos(cc.p(rgPos.x, rgPos.y + 18)) end

	-- Áp dụng banner Nạp Lần Đầu theo Quốc Gia (Ngụy: Hạ Hầu Đôn, Thục: Triệu Vân, Ngô: Lục Tốn)
	local bgNode = wolf.UnitUIMgr:GetUINode(self.ui, "bg")
	if bgNode then bgNode:SetImage(bgPath) end
	local lblTitle = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")
	if lblTitle then lblTitle:SetTextStr("Quà Nạp Lần Đầu") end
	for _, hideName in ipairs({"img_dialog", "lbl_dia1", "lbl_dia2", "lbl_intro1", "rich_intro", "clip"}) do
		local nd = wolf.UnitUIMgr:GetUINode(self.ui, hideName)
		if nd then nd:Hide() end
	end

    self.modal = Utils.AddModal(self.ui, 200)
end

function FirstChargeView:Start()
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.reward_list = recv_data.data.rewards or {}
			self.isCharged = recv_data.data.isCharged
			self.isParticipated = recv_data.data.isParticipated
			if self.isCharged then
				self.img_recved:SetVisible(self.isParticipated)
				self.btn_charge:SetVisible(not self.isParticipated)
				if not self.isParticipated then
					UIbtn.MakeBtn(self.btn_charge, "san_slg_ui_btn_lingqu")
				end
			else
				self.btn_charge:Show()
				UIbtn.MakeBtn(self.btn_charge, "san_slg_common_to_charge")
			end
			self:UpdateRewardItems()
			--
			self.ui:Show()
		end
	end
	Network.Send_A("activity@getFirstChargeBag", {}, Recv)
end

function FirstChargeView:Over()
	if self.action then
		wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
		self.action = nil
	end
	if self.modal then
		Utils.RemoveModal(self.modal)
		self.modal = nil
	end
	if self.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
		self.layout = nil
	end
end

function FirstChargeView:UpdateRewardItems()
    local cnt = #(self.reward_list) > 4 and 4 or #(self.reward_list)

    local function CompleteEffect()
        local timer = 0.5
        --
        local moveAction1 = wolf.DoMoveBy:Create(timer, cc.p(72, 0))
        local mvoeActoin2 = wolf.DoMoveBy:Create(timer, cc.p(0, 72))
        local moveAction3 = wolf.DoMoveBy:Create(timer, cc.p(-72, 0))
        local mvoeActoin4 = wolf.DoMoveBy:Create(timer, cc.p(0, -72))
        local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
        local repeatForver = wolf.DoRepeatForever:Create(sequence)
        return repeatForver
    end

    for i = 1, 4 do
    	local icon = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "reward"..i)
    	icon:SetVisible(i <= cnt)
    	if i <= cnt then
    		local data = self.reward_list[i]
			if data.type == 9 then
		        data.lv = data.heroInfo.lv
		        data.itemId = data.heroInfo.heroId
		        data.pic = data.heroInfo.pic
		        data.name = data.heroInfo.name
		        local fid = tonumber(PlayerData and (PlayerData.force or PlayerData.forceId)) or 2
		        if fid == 1 then
		            data.itemId = 34; data.pic = "xiahoudun"; data.name = "Hạ Hầu Đôn"
		        elseif fid == 3 then
		            data.itemId = 194; data.pic = "luxun"; data.name = "Lục Tốn"
		        end
		        data.num = -1
		        data.quality = tonumber(Config.tHERO_ID[tostring(data.itemId)].aptitude)
		        --
		        self.action = self.particle:RunAction(CompleteEffect())
		    end
    		UIicon.SetItem(icon, UIicon.FirstChargeIconData(data))
    	end
    end
end

function FirstChargeView:RecvReward()
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			if ProductLine.useMobo then
				HwSdkMgr.CallFunc("recvFristChargeGift")
			end
			
			self.img_recved:Show()
			self.btn_charge:Hide()
			Utils.ShowRewards(self.reward_list)
			PlayerData.firstChargeBag = true
			MainUI.RemoveActivety(4)
		end
	end
	Network.Send_A("activity@receiveFirstChargeBag", {}, Recv)	
end

return FirstChargeView