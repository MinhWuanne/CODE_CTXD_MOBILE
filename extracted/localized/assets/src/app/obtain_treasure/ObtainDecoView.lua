local ObtainDecoView = class("ObtainDecoView")

function ObtainDecoView:ctor()
	self.layout 		= nil
	self.root 			= nil
	self.treasure 		= nil
	self.attr 			= nil
	self.img_treasure 	= nil
	self.decoInfo 	= nil

	self.offX = 15
	self.dis = 20

	self.layout = Utils.GetUI("Data/Art/Layout/obtain_treasure.layout")
	wolf.UnitUIMgr:GetInstance():ShowUI(self.layout)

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

	self.root:Hide()
	self.treasure:Hide()
	-- self.deco:Hide()
	self.img_treasure:Hide()
	self.btn_share:Hide()

	UITitle.SetTitle("ObtainDecoView", "obtain_treasure.layout", 0, "", function()
		PageMgr.CloseView()
	end)
	UITitle.HideCoin()
	UITitle.HideTitle()
end

function ObtainDecoView:Start(id, calback)
	self.calback = calback
	AudioMgr.PlaySound(AudioMgr.UISound.treasure_obtain)

	wolf.UnitUIMgr:GetUINode(self.root, "attr/treasure_info/btn_quit"):Hide()
	wolf.UnitUIMgr:GetUINode(self.root, "treasure/txt_quit"):Hide()

	local function Quit()
		PageMgr.CloseView()
	end
	self.btn_quit:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Quit)

	local index = 1
	local function TreasureAppear()
	end
	local function PlayEffect()
		local img_shine = wolf.UnitUIMgr:GetUINode(self.eff, "shine_" .. index)
		if 1 == index then
			img_shine:SetLocalPos(cc.p(-20, 140))
		elseif 2 == index then
			img_shine:SetLocalPos(cc.p(-20, 30))
		elseif 3 == index then
			img_shine:SetLocalPos(cc.p(-20, -20))
		elseif 4 == index then
			img_shine:SetLocalPos(cc.p(-20, -55))
		elseif 5 == index then
			img_shine:SetLocalPos(cc.p(-20, -90))
		elseif 6 == index then
			img_shine:SetLocalPos(cc.p(-20, -125))
		elseif 7 == index then
			img_shine:SetLocalPos(cc.p(-20, -160))
		end
		UIHelper.RunImageDB2(wolf.UnitUIMgr:GetUINode(self.eff, "shine_" .. index))
		index = index + 1
	end
	local function ShowCloseBtn()
		wolf.UnitUIMgr:GetUINode(self.root, "attr/treasure_info/btn_quit"):Show()
		wolf.UnitUIMgr:GetUINode(self.root, "treasure/txt_quit"):Show()
	end
	local function PlaySkillEff()
		wolf.UnitUIMgr:GetUINode(self.eff, "shine_8"):SetLocalPos(cc.p(-20, -211))
		wolf.UnitUIMgr:GetUINode(self.eff, "shine_9"):SetLocalPos(cc.p(-20, -255))
		UIHelper.RunImageDB2(wolf.UnitUIMgr:GetUINode(self.eff, "shine_8"))
		UIHelper.RunImageDB2(wolf.UnitUIMgr:GetUINode(self.eff, "shine_9"))
		DoAction.RunAction(self.root, DoActionConfig.obtainDecoEff, {}, {ShowCloseBtn})
	end
	local function PlayRandomEff()
		if 4 == #self.decoInfo.extraAttr.attrs then
			DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue_random, {}, {PlayEffect, PlayEffect, PlayEffect, PlayEffect, PlayEffect, PlaySkillEff})
		elseif 6 == #self.decoInfo.extraAttr.attrs then
			DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue_random_six, {}, {PlayEffect, PlayEffect, PlayEffect, PlayEffect, PlayEffect, PlayEffect, PlayEffect, PlaySkillEff})
		end
	end

	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.decoInfo = recv_data.data
            self:Update()
            self.root:Show()
			DoAction.RunAction(self.root, DoActionConfig.obtainDeco, {}, {PlayEffect, PlayRandomEff})
		else
			Quit()
        end
	end
    Network.Send_A("set@getDecorationInfoByItemId", {itemId = id}, Recv)
end

function ObtainDecoView:Over()
	if self.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
		self.layout = nil
	end
	if self.calback then
		self.calback()
	end
end

function ObtainDecoView:Update()
	self:UpdateTreasure()
	self:UpdateAttr()
end

function ObtainDecoView:UpdateTreasure()
	self.decoItem = require("src.app.suits.view.SuitsDeocItem").new(self.deco)
	self.decoItem:Start(self.decoInfo, self.decoInfo.pos, 3)
	self.deco:Show()
end

function ObtainDecoView:UpdateAttr()
    Utils.UpdateFontColorByQuality(self.name, self.decoInfo.quality, "new_", self.decoInfo.name)

    self.attr_page:ClearPage()
    local baseAttr = self:GetBaseAttrNode()
    local extraAttr = self:GetExtraAttrNode()
    local effAttr = self:GetEffAttrNode()
    for k, attr in ipairs({baseAttr, extraAttr, effAttr}) do
        self.attr_page:AddPage(attr)
        attr:SetNodeName(k)
    end
end

function ObtainDecoView:GetBaseAttrNode()
    local list = {}
    local base_title = wolf.UnitUIMgr:CreateUITemplate("obtain_treasure_attr_title", true)
    wolf.UnitUIMgr:GetUINode(base_title, "lbl_name"):SetTextStr("suits_attr_info_9")
    wolf.UnitUIMgr:GetUINode(base_title, "bg"):Hide()
    table.insert(list, base_title)

    local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
    attrDef:SetData(self.decoInfo.mainAttr.currMainStr)
    local text = UIHelper.CreateUIRichText(556, {attrDef:GetNameString()..attrDef:GetValueString(), "new_common", 24})
	text:SetLocalDeltaPos(cc.p(self.offX, 0))
	table.insert(list, text)

    local base_attr = UIHelper.InitWithSize(list, nil, 0, -6, 0, self.dis)
    return base_attr
end

function ObtainDecoView:GetExtraAttrNode()
    local list = {}
    local extra_title = wolf.UnitUIMgr:CreateUITemplate("obtain_treasure_attr_title", true)
    wolf.UnitUIMgr:GetUINode(extra_title, "lbl_name"):SetTextStr("suits_attr_info_10")
    -- wolf.UnitUIMgr:GetUINode(extra_title, "bg"):Hide()
    table.insert(list, extra_title)

    for _, attr in ipairs(self.decoInfo.extraAttr.attrs) do
	    local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
    	attrDef:SetData(attr.delta)
	    local template = attr.isActivated and "new_zhanli" or "new_common2"
	    local text = UIHelper.CreateUIRichText(556, {attrDef:GetNameString()..attrDef:GetValueString(), template, 24})
		text:SetLocalDeltaPos(cc.p(self.offX, 0))
		table.insert(list, text)
	end

    local extra_attr = UIHelper.InitWithSize(list, nil, 0, -6, 0, self.dis)
    return extra_attr
end

function ObtainDecoView:GetEffAttrNode()
    local list = {}
    local eff_title = wolf.UnitUIMgr:CreateUITemplate("obtain_treasure_attr_title", true)
    wolf.UnitUIMgr:GetUINode(eff_title, "lbl_name"):SetTextStr("suits_attr_info_11")
    -- wolf.UnitUIMgr:GetUINode(eff_title, "bg"):Hide()
    table.insert(list, eff_title)

    for _, str in ipairs(self.decoInfo.setDesc) do
	    local text = UIHelper.CreateUIRichText2(556, {str, "new_common2", 24})
		text:SetLocalDeltaPos(cc.p(self.offX, 0))
		table.insert(list, text)
	end

    local eff_attr = UIHelper.InitWithSize(list, nil, 0, -6, 0, self.dis)
    return eff_attr
end



return ObtainDecoView