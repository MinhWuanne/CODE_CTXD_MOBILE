local TabRecycleTreasureClear = class("TabRecycleTreasureClear")

function TabRecycleTreasureClear:ctor(ui)
	self.ui = ui

	self.bagVid = nil
	self.treasureID = nil
	--
	self.panel_detail 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
	self.panel_intro 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")

	self.btn_select 	= wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_btn/btn")
	self.btn_reSelect   = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/btn")
	--
	self.btn_rule = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/btn_detail")

	self.cur_selected_idx = 1
	self.cur_streasure_data = nil

	self.treasureList = {}
    self.treasureStars = {}

	self.show_img_shine = false
end

function TabRecycleTreasureClear:Start()
	self:SetUI(false)
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_treasure_clear_resources")

	self:ConfigBtnEvent()
	self:UpdateCurSelectAttr(self.cur_selected_idx)
	self.ui:Show()
end

function TabRecycleTreasureClear:Over()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure_clear"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_treasure_clear"):Hide()
	--
    self.ui:Hide()
    self.treasureList = {}
    self.show_img_shine = false
    self.btn_rule:Hide()
end

function TabRecycleTreasureClear:SetUI(isSelect)
	if not isSelect then
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure_clear"):Hide()
		--
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_treasure_clear"):Hide()

		self.btn_rule:Show()
	else
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure_clear"):Show()
		--
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_treasure_clear"):Show()
	end
end

function TabRecycleTreasureClear:ConfigBtnEvent()
	self.btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:GetTreasureList()
	end)
	self.btn_reSelect:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:ShowSelectTreasure()
	end)

	local btn_intro_rule = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_treasure_clear/btn_detail")
	btn_intro_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		RecycleMgr.ShowRule(RecycleMgr.SHOW_TAB.TREASURECLEAR)
	end)
	
	self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		RecycleMgr.ShowRule(RecycleMgr.SHOW_TAB.TREASURECLEAR)
	end)

    local panel_treasure_clear = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure_clear")
	for i=1, 4 do
		local btn_attr = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "panel_attr/btn_attr_"..i)
		btn_attr:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
			self.cur_selected_idx = i
			self:UpdateCurSelectAttr()
		end)
	end

	local btn_primary = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_treasure_clear/btn_primary")
	btn_primary:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:ToTreasureClear(0)
	end)

	local btn_senior = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_treasure_clear/btn_senior")
	btn_senior:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:ToTreasureClear(1)
	end)
end

function TabRecycleTreasureClear:GetTreasureList()
	local function Recv(evt_data)
    	local recv_data = Network.RecvEvt(evt_data)
    	if UserDefine.MsgRecvOK == recv_data.state then
    		self.treasureList = recv_data.data.treasures
			self:ShowSelectTreasure()

			self:UpdateSelectIntro(recv_data.data)
    	end
    end
	if #self.treasureList == 0 then
		Network.Send_A("treasure@refreshInfo", {}, Recv)
	else
		self:ShowSelectTreasure()
	end
end

function TabRecycleTreasureClear:ShowSelectTreasure()
	if #self.treasureList == 0 then
		return
	end

    local function ConfirmSelect(selectVids)
        self.bagVid = selectVids[1]
        self.cur_streasure_data = nil
        self:UpdateSelectTreasure(selectVids[1])
        self:SetUI(true)
    end
    PageMgr.OpenView("src.app.equipment.view.TreasureSelectView", Common.Pack(
        "recycle_recycle_select_treasure_clear", 
        nil,
        self.treasureList,
        1,
        nil,
        ConfirmSelect))
end

function TabRecycleTreasureClear:UpdateSelectIntro(data)
	--显示宝物洗练的洗练石、消耗相关信息

	local panel_treasure_clear = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_treasure_clear")

	local panel_stone_primary = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "panel_stone_primary")
	local primary_data = data.primaryStone
	primary_data.hasNum = primary_data.num
	primary_data.num = data.primaryStoneNeedNum
    UIicon.SetItem(panel_stone_primary, UIicon.TreasureClearStoneItemData(primary_data))

	local panel_stone_senior = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "panel_stone_senior")
	local super_data = data.superStone
	super_data.hasNum = super_data.num
	super_data.num = data.superStoneNeedNum
    UIicon.SetItem(panel_stone_senior, UIicon.TreasureClearStoneItemData(super_data))

    if data.diamondNum ~= nil then
    	local label_coin = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "icon_coin/label_coin")
    	label_coin:SetTextStr(data.diamondNum)
    end
end

function TabRecycleTreasureClear:UpdateSelectTreasure(bagVid)
	--更新选择的宝物的信息

    local panel_treasure_clear = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure_clear")
    local lbl_name = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "img_name/lbl_name")
    local icon_treasure = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "icon_treasure")
    --
    if self.cur_streasure_data == nil then
	    for _, v in ipairs(self.treasureList) do
	        if v.bagVid == bagVid then
	            self.cur_streasure_data = v
	            break
	        end
	    end
    end

    Utils.UpdateFontColorByQuality(lbl_name, self.cur_streasure_data.quality, "new_", self.cur_streasure_data.name)
    UIicon.SetIcon(icon_treasure, self.cur_streasure_data.type, self.cur_streasure_data.pic)

    if #self.cur_streasure_data.randomAttr ~= 0 then
    	for i=1, #self.cur_streasure_data.randomAttr do
    		local info = self.cur_streasure_data.randomAttr[i]

    		local lable_attr_name = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "panel_attr/btn_attr_"..i.."/label_attr_name")
    		lable_attr_name:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("recycle_treasure_clear_level"), info.star))
    		self.treasureStars[i] = info.star

    		local lable_attr_intro = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "panel_attr/btn_attr_"..i.."/label_attr_intro")

            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(info.effect)
            local attr_name = attribute_def:GetNameString()
            local attr_value = attribute_def:GetValueString()
            local quality = info.quality

            local color_name = "new_" .. Utils.GetColorByAptitude(quality+1)
            local str = Utils.GenerateHtmlStr({attr_name, color_name, 22}, {attr_value, color_name, 22})
            lable_attr_intro:SetTextStr(str)

        	if self.show_img_shine and i == self.cur_selected_idx then
        		self.show_img_shine = false

	        	local img_shine = wolf.UnitUIMgr:GetUINode(lable_attr_intro, "img_shine")
    			UIHelper.RunImageDB2(img_shine)
        	end

            local img_selected = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "panel_attr/btn_attr_"..i.."/img_selected")
            if self.cur_selected_idx == i then
            	img_selected:Show()
            else
            	img_selected:Hide()
            end
    	end
    end
end

function TabRecycleTreasureClear:UpdateCurSelectAttr()
    local panel_treasure_clear = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure_clear")
	for i=1, 4 do
        local img_selected = wolf.UnitUIMgr:GetUINode(panel_treasure_clear, "panel_attr/btn_attr_"..i.."/img_selected")
        if self.cur_selected_idx == i then
        	img_selected:Show()
        else
        	img_selected:Hide()
        end
	end
end

function TabRecycleTreasureClear:ToTreasureClear(tcType)
	--宝物洗练接口

	local function Recv(evt_data)
    	local recv_data = Network.RecvEvt(evt_data)
    	if UserDefine.MsgRecvOK == recv_data.state then
			self:UpdateSelectIntro(recv_data.data)

        	for i=1, #self.treasureList do
        		if self.treasureList[i].bagVid == recv_data.data.treasure.bagVid then
		            self.treasureList[i] = recv_data.data.treasure
		            self.cur_streasure_data = recv_data.data.treasure
        			self.show_img_shine = true
		            self:UpdateSelectTreasure()
		            break
		        end
        	end

        	--显示洗练属性变化
    	end
    end
	Network.Send_A("treasure@refresh", {type = tcType, treasureBagVid  = self.cur_streasure_data.bagVid, 
												treasureStar = self.treasureStars[self.cur_selected_idx]}, Recv)
end

return TabRecycleTreasureClear