local ObtainTreasureView = class("ObtainTreasureView")

function ObtainTreasureView:ctor()
	self.layout 		= nil
	self.root 			= nil
	self.treasure 		= nil
	self.attr 			= nil
	self.img_treasure 	= nil
	self.treasure_data 	= nil

	self.layout = Utils.GetUI("Data/Art/Layout/obtain_treasure.layout")
	wolf.UnitUIMgr:GetInstance():ShowUI(self.layout)
	UITitle.SetTitle("ObtainTreasureView", "obtain_treasure.layout", 0, "", function()
		PageMgr.CloseView()
	end)
	UITitle.HideCoin()
	UITitle.HideTitle()
end

function ObtainTreasureView:Start(id,calback)
	self.root 			= wolf.UnitUIMgr:GetUINode(self.layout, "root")
	self.treasure 		= wolf.UnitUIMgr:GetUINode(self.root, "treasure")
	self.attr 			= wolf.UnitUIMgr:GetUINode(self.root, "attr")
    self.btn_share 		= wolf.UnitUIMgr:GetUINode(self.root, "btn_share")
	self.img_treasure 	= wolf.UnitUIMgr:GetUINode(self.treasure, "img_treasure")
	self.deco 			= wolf.UnitUIMgr:GetUINode(self.treasure, "deco")
	self.treasure_info 	= wolf.UnitUIMgr:GetUINode(self.attr, "treasure_info")
	self.attr_page		= wolf.UnitUIMgr:GetUINode(self.treasure_info, "page_attr")
	self.name 			= wolf.UnitUIMgr:GetUINode(self.treasure_info, "lbl_name")
	self.btn_quit		= wolf.UnitUIMgr:GetUINode(self.treasure_info, "btn_quit")
	self.eff 			= wolf.UnitUIMgr:GetUINode(self.root, "eff")
	self.calback 		= calback

	self.root:Hide()
	self.deco:Hide()
	self.treasure:Hide()

	AudioMgr.PlaySound(AudioMgr.UISound.treasure_obtain)

	wolf.UnitUIMgr:GetUINode(self.root, "attr/treasure_info/btn_quit"):Hide()
	wolf.UnitUIMgr:GetUINode(self.root, "treasure/txt_quit"):Hide()

	local function Quit()
		PageMgr.CloseView()
	end
	self.btn_quit:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Quit)
	--
    UIbtn.MakeBtn(self.btn_share, "bag_share_chat", function()
        ChatMgr.ShowOffTreasure(self.treasure_data.bagVid, self.treasure_data.current.name, self.treasure_data.current.quality)
    end)

	local index = 1
	local function TreasureAppear()		
		-- UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.eff, "l_lightning"))
		-- UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.eff, "r_lightning"))
		-- UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.treasure, "bomb"))
	end
	local function PlayEffect()
		UIHelper.RunImageDB2(wolf.UnitUIMgr:GetUINode(self.eff, "shine_" .. index))
		index = index + 1
	end
	local function ShowCloseBtn()
		wolf.UnitUIMgr:GetUINode(self.root, "attr/treasure_info/btn_quit"):Show()
		wolf.UnitUIMgr:GetUINode(self.root, "treasure/txt_quit"):Show()
	end
	local function PlaySkillEff()
		UIHelper.RunImageDB2(wolf.UnitUIMgr:GetUINode(self.eff, "shine_6"))
		if index == 5 then
			wolf.UnitUIMgr:GetUINode(self.eff, "shine_6"):SetLocalPos(cc.p(-20, -240))
		else
			wolf.UnitUIMgr:GetUINode(self.eff, "shine_6"):SetLocalPos(cc.p(-20, -291))
		end
		DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue_skill, {}, {ShowCloseBtn})
	end
	local function PlayRandomEff()
		if 0 == #self.treasure_data.randomAttr or 1 == #self.treasure_data.randomAttr then
			DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue_random_one, {}, {PlayEffect, PlaySkillEff})
		elseif 2 == #self.treasure_data.randomAttr then
			DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue_random_two, {}, {PlayEffect, PlayEffect, PlaySkillEff})
		elseif 3 == #self.treasure_data.randomAttr then
			DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue_random_three, {}, {PlayEffect, PlayEffect, PlayEffect, PlaySkillEff})
		else
			DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue_random, {}, {PlayEffect, PlayEffect, PlayEffect, PlayEffect, PlaySkillEff})
		end
	end

	local function Recv(evt_data)
        local treasure_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == treasure_data.state then
            self.treasure_data = treasure_data.data
            self:Update()
            self.root:Show()
			DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue, {}, {PlayEffect, PlayEffect, PlayRandomEff})
		else
			Quit()
        end
	end
    Network.Send_A("treasure@getTreasureByItemId", {itemId = id}, Recv)
end

function ObtainTreasureView:Over()
	if self.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
		self.layout = nil
	end
	if self.calback then
		self.calback()
	end
end

function ObtainTreasureView:Update()
	self:UpdateTreasure()
	self:UpdateAttr()
end

function ObtainTreasureView:UpdateTreasure()
	self.img_treasure:SetImageInfo(self.treasure_data.current.pic)
end

function ObtainTreasureView:UpdateAttr()
    Utils.UpdateFontColorByQuality(self.name, self.treasure_data.current.quality, "new_", self.treasure_data.current.name)
    -- self.icon_treasure:SetImageInfo(self.treasure_data.current.pic)

    self.attr_page:ClearPage()
    local attr_list = NEquipmentData.InitTreasureAttrPage(576, self.treasure_data, 12, 24)
    for k, attr in pairs(attr_list) do
        self.attr_page:AddPage(attr)
        attr:SetNodeName(k)
    end
end

return ObtainTreasureView