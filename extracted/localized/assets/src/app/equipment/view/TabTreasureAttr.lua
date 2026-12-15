local TabTreasureAttr = class("TabTreasureAttr")

function TabTreasureAttr:ctor(ui)
	self.ui = ui
	self.ui:Hide()

	self.treasure_info = nil
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.equip_pos = EquipmentMgr.EQUIP_POS_NONE

	self.treasureID = nil
	self.action = nil
	self.fp_listener = nil
	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

	self.img_max = {}

	self.lbl_name 		= wolf.UnitUIMgr:GetUINode(self.ui, "lbl_name")
	self.panel_icon 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_icon")
	self.equip_icon 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_icon/common_icon_180")
	self.panel_attrs 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
	self.panel_activy 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_activy")
	self.panel_skill 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_skill")
	self.btn_replace	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/btn_replace")
	self.btn_unload		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/btn_unload")
    self.btn_share     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/btn_share")

	self.orignPos = self.equip_icon:GetLocalPos()

	UIbtn.MakeBtn(self.btn_unload, "equipment_btn_text_unload", function() self:_UnLoad() end)
	UIbtn.MakeBtn(self.btn_replace, "equip_equipment_replace", function() self:_Replace() end)
    UIbtn.MakeBtn(self.btn_share, "bag_share_chat", function()
        local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
        ChatMgr.ShowOffTreasure(equip_def.bagVid, self.treasure_info.current.name, self.treasure_info.current.quality)
    end)
end

function TabTreasureAttr:Start(hero_vid, equip_pos)
	self.hero_vid, self.equip_pos = hero_vid, equip_pos
	local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
	if not equip_def or not equip_def.heroVid then
		self:_ResetView()
		self.ui:Show()
	else
		local function RefreshUI(args)
            if not args then
            	print("--- server error ---")
            else  
			    self.treasure_info = args[2]
			    self:UpdateAttr(args[1])
			    self.ui:Show()
            end
		end
		self.treasureID = DoEvent.RequestEvent(Evt.Evt_Treasure_Info, RefreshUI, {hero_vid, equip_def.bagVid})
	end

    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
        	if self.pre_fp > ValueModify.GetValue(ValueModify.type.player_fight) then
        		self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        	end
            self:DoFpTips()
        end)
    end
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

    self:_ShowEquipIconMove()
end

function TabTreasureAttr:Over()
	self.ui:Hide()
	if self.action then
		wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
		self.action = nil
	end
	self.equip_icon:SetLocalPos(self.orignPos)
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
	DoEvent.RemoveEvent(Evt.Evt_Treasure_Info, self.treasureID)
end

function TabTreasureAttr:_ShowEquipIconMove()
 	if not self.action then
		self.action = UIHelper.FloatUpAndDown(self.equip_icon, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
	end
end

function TabTreasureAttr:_ResetView()
	for i = 1, 2 do
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        if 5 == self.equip_pos then
	        Utils.CreateHeroAttrNode(b_attr, "att", false)
        else
	        Utils.CreateHeroAttrNode(b_attr, "def", false)
        end
        lbl_val:SetTextStr("--")
	end
    for i = 1, 4 do    	
        wolf.UnitUIMgr:GetUINode(self.panel_activy, "rich_attr" .. i):SetTextStr(Utils.GenerateHtmlStr({"--", "new_common", 24}))

        if self.img_max[i] then
        	self.img_max[i]:Hide()
        end
    end
    UIbtn.ForbidBtn(self.btn_unload)
    wolf.UnitUIMgr:GetUINode(self.panel_skill, "rich_skill"):SetTextStr(Utils.GenerateHtmlStr({"--", "new_common", 24}))
	self.equip_icon:Hide()
	self.lbl_name:SetTextStr("--")
	wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_type/lbl_type"):SetTextStr("--")
	wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_lv/lbl_lv"):SetTextStr("--")
	wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_refine_lv/lbl_lv"):SetTextStr("--")
end

function TabTreasureAttr:_UnLoad()
	local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, tonumber(self.equip_pos))
	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	-- 同名宝物数量加1
        	if equipDef.current.star == 0 and equipDef.current.lv == 1 then
	        	local hasNum = EquipmentMgr.treasureInfoCtrl:GetHasNumByItemId(equipDef.itemId)
	        	EquipmentMgr.treasureInfoCtrl:SetHasNumByItemId(equipDef.itemId, hasNum+1)
	        end

            for pos, equip_info in pairs(recv_data.data.equip) do
                local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, tonumber(pos))
                if not equipDef then return end
                equipDef:SetData(equip_info)
            end
	        self:_ResetView()
	        EquipmentMgr.eqiupView:UpdateEquipItems(self.hero_vid)
            local heroDef = EquipmentMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
            HeroMgr.GetHeroInfo(heroDef, function()
                EquipmentMgr.eqiupView:UpdateHeroLeft(self.hero_vid)
            end)
	        MessageInfo.ShowMsgNormal("equipment_unload_success")
	    end
    end
    Network.Send_A("hero@loadEquip", {heroVid = self.hero_vid, itemVid = 0, pos = self.equip_pos}, Recv)
end

function TabTreasureAttr:_Replace()
	local equip_data = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    --
    HeroMgr.GetTreasureList(self.equip_pos, function(treasureList)
        self:SelectTreasure(self.hero_vid, self.equip_pos, treasureList)
    end)
end

function TabTreasureAttr:SelectTreasure(hero_vid, equip_pos, treasureList)
    local function ConfirmDress(selectVids)
    	if selectVids[1] then
	        EquipmentMgr.LoadEquip(hero_vid, equip_pos, selectVids[1], function()
	            EquipmentMgr.eqiupView:UpdateEquipItems(hero_vid)
	            EquipmentMgr.eqiupView:UpdateHeroAttr()
	            self:Start(hero_vid, equip_pos)
	        end)
	    end
    end
    PageMgr.OpenView("src.app.equipment.view.TreasureSelectView", Common.Pack(
        "equip_select_treasure_add", 
        "bag_item_equip",
        treasureList,
        1,
        nil,
        ConfirmDress))
end

function TabTreasureAttr:UpdateAttr(hero_vid)
	if self.hero_vid ~= hero_vid then return end
	local panel_lv    = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_lv")
	local panel_type  = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_type")
	local panel_refine= wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_refine_lv")
	local lbl_type    = wolf.UnitUIMgr:GetUINode(panel_type, "lbl_type")
	local lbl_lv	  = wolf.UnitUIMgr:GetUINode(panel_lv, "lbl_lv")
	local lbl_refine  = wolf.UnitUIMgr:GetUINode(panel_refine, "lbl_lv")
    UIbtn.ActiveBtn(self.btn_unload)
	if not self.treasure_info then
		self:_ResetView()
	else
		if 5 == self.equip_pos then
			lbl_type:SetTextStr("equip_att_treasure")
		elseif 6 == self.equip_pos then
			lbl_type:SetTextStr("equip_def_treasure")
		end
		lbl_lv:SetTextStr(self.treasure_info.current.lv)
		lbl_refine:SetTextStr(self.treasure_info.current.star)
		self.lbl_name:SetTextStr(self.treasure_info.current.name)
		Utils.UpdateFontColorByQuality(self.lbl_name, self.treasure_info.current.quality, "new_")
		self.equip_icon:Show()
		UIicon.SetIcon(self.equip_icon, self.treasure_info.current.type, self.treasure_info.current.pic)
		-- base attr
	    local i = 1
	    if self.treasure_info.current.attr.att then
	        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
	        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
	        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
	        Utils.CreateHeroAttrNode(b_attr, "att", false)
	        lbl_val:SetTextStr(math.floor(self.treasure_info.current.attr.att))
	        i = i + 1
	    end
	    if self.treasure_info.current.attr.def then
	        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
	        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
	        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
	        Utils.CreateHeroAttrNode(b_attr, "def", true)
	        lbl_val:SetTextStr(math.floor(self.treasure_info.current.attr.def))
	        i = i + 1
	    end
	    if self.treasure_info.current.attr.maxHp then
	        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
	        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
	        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
	        Utils.CreateHeroAttrNode(b_attr, "maxHp", true)
	        lbl_val:SetTextStr(math.floor(self.treasure_info.current.attr.maxHp))
	    end
	    -- activy
    	for i = 0, self.panel_activy:GetChildNum()-1 do
    		self.panel_activy:GetChildAt(i):SetTextStr(Utils.GenerateHtmlStr({"", "new_common2", 20}))
    	end
	    if #self.treasure_info.randomAttr == 0 then
	        local html_str = Utils.GenerateHtmlStr({"equip_random_attr_limit", "new_common2", 20})
	        wolf.UnitUIMgr:GetUINode(self.panel_activy, "rich_attr2"):SetTextStr(html_str)
	    else
	        local str_format = wolf.TranslateMgr:GetInstance():GetText("equip_refine_activation")
	        for i, v in pairs(self.treasure_info.randomAttr) do
	            local r_attr = wolf.UnitUIMgr:GetUINode(self.panel_activy, "rich_attr" .. i)

	            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
	            attribute_def:SetData(v.effect)
	            local attr_name = attribute_def:GetNameString()
	            local attr_value = attribute_def:GetValueString()
	            local quality = v.quality
             
	            local name_font_template = "new_" .. Utils.GetColorByAptitude(quality+1)
	            local star_activation = nil
	            if v.star > self.treasure_info.current.star then
	                star_activation = "new_common2"
	            else
	                star_activation = name_font_template
	            end

	            local str = Utils.GenerateHtmlStr( 
	                    {string.format(str_format, v.star), star_activation, 20},
	                    {" " .. attr_name, name_font_template, 20},
	                    {attr_value, name_font_template, 20})
	            r_attr:SetTextStr(str)

	            if not self.img_max[i] or self.img_max[i] == nil then
	            	self.img_max[i] = wolf.UnitUIMgr:CreateUITemplate("treasure_attr_max_effect")
	            	r_attr:AddChild(self.img_max[i])
	            end

	            if quality > 5 then
	            	self.img_max[i]:Show()
		            local text_size = UIHelper.CalcSizeRichText(str, r_attr:GetSize().x)
		            self.img_max[i]:SetLocalPos(cc.p(text_size.x, -text_size.y / 2))
		        else
	            	self.img_max[i]:Hide()
	            end
	        end
	    end
	    -- trigger
		local rich_skill = wolf.UnitUIMgr:GetUINode(self.panel_skill, "rich_skill")
	    if self.treasure_info.current.skill then
	        local str = Utils.GenerateHtmlStr({self.treasure_info.current.skill.intro, "new_common2", 20})
	        rich_skill:SetTextStr(str)
	    else
	        local str = Utils.GenerateHtmlStr({"equip_skill_attr_limit", "new_common2", 20})
	        rich_skill:SetTextStr(str)
	    end
	end
end

function TabTreasureAttr:DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = "",
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = true,
            attrs = {
                att = -1,
                def = -1,
                maxHp = -1,
            },
            TipsType = 1,
        }
        TipsMgr.AddTips(_t_tips)
    end
end

return TabTreasureAttr