local BagTreasureAttrIntro = class("BagTreasureAttrIntro")

function BagTreasureAttrIntro:Init()
	self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_bag_treasure_info")
	--
	self.ATTR_TYPE = {
		Treasure = 1,
		Chariot = 2,
		Deco = 3,
		Gem = 4,
	}
	self.attrType = self.ATTR_TYPE.Treasure

	self.ui:SetLocalScale(wolf.SystemData:GetScaleMin())
	--
	self.page = wolf.UnitUIMgr:GetUINode(self.ui, "page")

	self.arrowLeft = wolf.UnitUIMgr:GetUINode(self.ui, "left")
	self.arrowRight = wolf.UnitUIMgr:GetUINode(self.ui, "right")
	self.arrowTop = wolf.UnitUIMgr:GetUINode(self.ui, "top")	
	self.arrowBottom = wolf.UnitUIMgr:GetUINode(self.ui, "bottom")
end

function BagTreasureAttrIntro:Free()
    self.ui:UnActive()
    self.ui = nil
end

function BagTreasureAttrIntro:Start(info, arrowTarget, arrowDir, arrowDelta, autoHide)
	self.info = info

	self.arrowDir = arrowDir	
	self.arrowTarget = arrowTarget
	self.arrowDelta = arrowDelta

	display.getRootTop():AddChild(self.ui)

	self:SetPos()
	self:SetAttr()

	if autoHide then
		TouchEffect.AddTouchFunc(Touch.release, "TreasureTips", function(x, y)
			local rect = self.ui:GetAABBRect()
			if not (x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h) then
				self:Over()
			end
		end)
	else
		TouchEffect.RemoveTouchFunc(Touch.release, "TreasureTips")
	end
end

function BagTreasureAttrIntro:Over()
	TouchEffect.RemoveTouchFunc(Touch.release, "TreasureTips")
	
	self.ui:LeaveParent()
end

function BagTreasureAttrIntro:SetType(type)
	self.attrType = type
end

function BagTreasureAttrIntro:SetAttr()
	self.page:ClearPage()
	--
	self.page:AddPage(self:GetBaseAttr())
	self.page:AddPage(self:GetLine())
	self.page:AddPage(self:GetRandomAttr())
	if self.ATTR_TYPE.Gem ~= self.attrType then
		self.page:AddPage(6)
		self.page:AddPage(self:GetLine())
		self.page:AddPage(self:GetSkillAttr())
	end
end

function BagTreasureAttrIntro:GetBaseAttr()
	if self.ATTR_TYPE.Treasure == self.attrType or self.ATTR_TYPE.Deco == self.attrType or self.ATTR_TYPE.Gem == self.attrType then
		local base = wolf.UnitUIMgr:CreateUITemplate("panel_bag_treasure_base_attr")
		local rich_lv = wolf.UnitUIMgr:GetUINode(base, "rich_lv")
		local rich_jl = wolf.UnitUIMgr:GetUINode(base, "rich_jl")
		local rich_attr1 = wolf.UnitUIMgr:GetUINode(base, "rich_attr1")
		local rich_attr2 = wolf.UnitUIMgr:GetUINode(base, "rich_attr2")
		--
		if self.ATTR_TYPE.Treasure == self.attrType then
			rich_lv:SetTextStr(string.format(Utils.GetString("bag_item_treasure_info_1"), self.info.current.lv))
			rich_jl:SetTextStr(string.format(Utils.GetString("bag_item_treasure_info_2"), self.info.current.star))
			--
			local idx = 1
		    if self.info.current.attr.att then
		        local rich_attr = wolf.UnitUIMgr:GetUINode(base, "rich_attr"..idx)
				rich_attr:SetTextStr(string.format(Utils.GetString("bag_item_treasure_info_3"), Utils.GetString("san_slg_attribute_att"), self.info.current.attr.att))
				idx = idx + 1
		    end
		    if self.info.current.attr.def then
		        local rich_attr = wolf.UnitUIMgr:GetUINode(base, "rich_attr"..idx)
				rich_attr:SetTextStr(string.format(Utils.GetString("bag_item_treasure_info_3"), Utils.GetString("san_slg_attribute_def"), self.info.current.attr.def))
				idx = idx + 1
		    end
		    if self.info.current.attr.maxHp then
		        local rich_attr = wolf.UnitUIMgr:GetUINode(base, "rich_attr"..idx)
				rich_attr:SetTextStr(string.format(Utils.GetString("bag_item_treasure_info_3"), Utils.GetString("san_slg_attribute_hp"), self.info.current.attr.maxHp))
		    end
		elseif self.ATTR_TYPE.Deco == self.attrType then
			rich_lv:SetTextStr(string.format(Utils.GetString("player_info_deco_info_1"), self.info.currLv))
			rich_jl:SetTextStr(string.format(Utils.GetString("player_info_deco_info_2"), self.info.currStar))
			local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
			attrDef:SetData(self.info.mainAttr.currMainStr)
			rich_attr1:SetTextStr(string.format(Utils.GetString("bag_item_treasure_info_3"), attrDef:GetNameString(), attrDef:GetValueString(true)))
			rich_attr2:SetTextStr(Utils.GenerateHtmlStr({"", "new_common2", 22}))
		elseif self.ATTR_TYPE.Gem == self.attrType then
			rich_lv:SetTextStr(string.format(Utils.GetString("player_info_deco_info_1"), self.info.lv))
			rich_jl:SetTextStr(Utils.GenerateHtmlStr({"", "new_common2", 24}))
			local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
			attrDef:SetData(self.info.attrs[1].delta)
			rich_attr1:SetTextStr(string.format(Utils.GetString("bag_item_treasure_info_3"), attrDef:GetNameString(), attrDef:GetValueString(true)))
			rich_attr2:SetTextStr(Utils.GenerateHtmlStr({"", "new_common2", 22}))
		end
	    return base
	elseif self.ATTR_TYPE.Chariot == self.attrType then
		local base = wolf.UnitUIMgr:CreateUITemplate("panel_chariot_base_attr")
		local rich_lv = wolf.UnitUIMgr:GetUINode(base, "rich_lv")
		local panel_star = wolf.UnitUIMgr:GetUINode(base, "panel_star")
		rich_lv:SetTextStr(string.format(Utils.GetString("player_info_deco_info_1"), self.info.lv))
		Utils.ShowStarEx(panel_star, self.info.star, false)
		return base
	end
end

function BagTreasureAttrIntro:GetRandomAttr()
	if self.ATTR_TYPE.Treasure == self.attrType then
		if 0 == #self.info.randomAttr then
		    local rich_text = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
		    rich_text:SetTextStr(Utils.GenerateHtmlStr({"equip_random_attr_limit", "new_common2_18"}))
		    UIHelper.SetUISize(rich_text, 220)
		    local size = rich_text:GetRichText():GetContentSize()
		    UIHelper.SetUISize(rich_text, nil, size.y)
		    rich_text:GetRichText():SetHorAligment(0)
		    return rich_text
		else
			local firstSection, secondSection = {}, {}
			for _, random in ipairs(self.info.randomAttr) do
				local isReach = self.info.current.star >= random.star
				local template = isReach and "new_"..Utils.GetQuality(random.quality+1) or "new_common2"
				local str = string.format(Utils.GetString("equip_refine_random_attr"), random.star)
				local first = Utils.GenerateHtmlStr({str, template, 18})
	            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
	            attribute_def:SetData(random.effect)
	            local attr_name = attribute_def:GetNameString()
	            local attr_value = attribute_def:GetValueString()
				local second = Utils.GenerateHtmlStr({attr_name..attr_value, "new_"..Utils.GetQuality(random.quality+1), 18})
				table.insert(firstSection, first)
				table.insert(secondSection, second)
			end
		    --
		    local rule = require("src.app.hero.view.CommonRuleIntro").new()
		    rule:SetParams(0, 6)
		    rule:Start(180, firstSection, secondSection)
		    return rule:GetNode()
		end
	elseif self.ATTR_TYPE.Deco == self.attrType then
		local firstSection = {}
		for _, info in ipairs(self.info.extraAttr.attrs) do
			local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
			attrDef:SetData(info.delta)
			local template = "new_common2"
			if info.isActivated then
				template = "new_zhanli"
			end
			local str = Utils.GenerateHtmlStr({attrDef:GetNameString()..attrDef:GetValueString(), template, "20"})
			table.insert(firstSection, str)
		end
	    --
	    local rule = require("src.app.hero.view.CommonRuleIntro").new()
	    rule:SetParams(0, 6)
	    rule:Start(180, firstSection)
		return rule:GetNode()
	elseif self.ATTR_TYPE.Gem == self.attrType then
		local firstSection = {}
		for i = 2, #self.info.attrs do
			local attr = self.info.attrs[i]
			local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
			attrDef:SetData(attr.delta)
			local template = "new_common2"
			if attr.isActivated then
				template = "new_zhanli"
			end
			local str = Utils.GenerateHtmlStr({attrDef:GetNameString()..attrDef:GetValueString(), template, "20"})
			table.insert(firstSection, str)
		end
	    --
	    local rule = require("src.app.hero.view.CommonRuleIntro").new()
	    rule:SetParams(0, 6)
	    rule:Start(180, firstSection)
		return rule:GetNode()
	elseif self.ATTR_TYPE.Chariot == self.attrType then
		local firstSection = {}
		for _, attr in ipairs({"att", "def", "hp"}) do
		    local str = string.format(Utils.GetString("player_info_chariot_info_1"), Utils.GetString("san_slg_attribute_"..attr), "new_"..Utils.GetQuality(self.info[attr.."Color"]), self.info[attr.."Aptitude"])
			table.insert(firstSection, str)
		end
	    --
	    local rule = require("src.app.hero.view.CommonRuleIntro").new()
	    rule:SetParams(0, 6)
	    rule:Start(180, firstSection)
		return rule:GetNode()
	end
end

function BagTreasureAttrIntro:GetSkillAttr()
	if self.ATTR_TYPE.Treasure == self.attrType then
	    local html_string = ""
	    if self.info.current.skill then
	        html_string = Utils.GenerateHtmlStr({"equip_trigger_skill", "new_ts1", 18}, {self.info.current.skill.intro, "new_common2_18"})
	    else
	        html_string = Utils.GenerateHtmlStr({"equip_skill_attr_limit", "new_common2_18"})
	    end
	    local rich_text = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
	    rich_text:SetTextStr(html_string)
	    UIHelper.SetUISize(rich_text, 220)
	    local size = rich_text:GetRichText():GetContentSize()
	    UIHelper.SetUISize(rich_text, nil, size.y+12)
	    rich_text:GetRichText():SetHorAligment(0)
	    return rich_text
	elseif self.ATTR_TYPE.Deco == self.attrType then
		local str = ""
		for i, info in ipairs(self.info.setAdd.setNumAddList) do
			str = str ..  ((i==1) and "" or "\n") .. info.intro
		end
	    local richText = UIHelper.CreateUIRichText2(220, {str, "new_common2", 18})
	    richText:GetRichText():SetHorAligment(HorAligment.left)
		return richText
	elseif self.ATTR_TYPE.Gem == self.attrType then
	    local richText = UIHelper.CreateUIRichText2(220, {"", "new_common2", 18})
	    richText:GetRichText():SetHorAligment(HorAligment.left)
		return richText
	elseif self.ATTR_TYPE.Chariot == self.attrType then
	    local html_string = ""
	    if self.info.skillDo then
	        html_string = Utils.GetString("player_info_chariot_info_2")..self.info.skillDo.intro
	    else
	        html_string = Utils.GenerateHtmlStr({"chariot_develop_none_skill_tip", "new_common2", 18})
	    end
	    local rich_text = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
	    rich_text:SetTextStr(html_string)
	    UIHelper.SetUISize(rich_text, 230)
	    local size = rich_text:GetRichText():GetContentSize()
	    UIHelper.SetUISize(rich_text, nil, size.y+12)
	    rich_text:GetRichText():SetHorAligment(0)
	    return rich_text
	end
end

function BagTreasureAttrIntro:GetLine()
	local line = display.newScale9()	
    line:SetFileInfo("Data/Art/UI_new/func_common_scale9.plist")
    line:SetFrame("common_jiemian_fenge", {x = 5, y = 0, w = 40, h = 2})
    line:SetContentSize(cc.p(220, 2))
    line:SetAnchorPoint(cc.p(0, 0))
    return line
end

function BagTreasureAttrIntro:SetPos()
	local uiSize = self.ui:GetSize()
	local arrowLen = 35
	local minDistFromScreen = 20

	uiSize = cc.pMul(uiSize, self.ui:GetLocalScale().x)

	self.arrowLeft:Hide()
	self.arrowRight:Hide()
	self.arrowTop:Hide()	
	self.arrowBottom:Hide()

	if nil ~= self.arrowTarget and nil ~= self.arrowDir then
		local arrowPos
		local arrowTargetSize = self.arrowTarget:GetSize()
		if "left" == self.arrowDir then
			arrowPos = self.arrowTarget:PosLocal2World(cc.p(arrowTargetSize.x, arrowTargetSize.y / 2))
		elseif "right" == self.arrowDir then
			arrowPos = self.arrowTarget:PosLocal2World(cc.p(0, arrowTargetSize.y / 2))
		elseif "top" == self.arrowDir then
			arrowPos = self.arrowTarget:PosLocal2World(cc.p(arrowTargetSize.x / 2, 0))
		elseif "bottom" == self.arrowDir then
			arrowPos = self.arrowTarget:PosLocal2World(cc.p(arrowTargetSize.x / 2, arrowTargetSize.y))
		end

		if "left" == self.arrowDir or "right" == self.arrowDir then
			local posY = arrowPos.y - uiSize.y / 2 + (self.arrowDelta or 0) * self.ui:GetLocalScale().x

			if "left" == self.arrowDir then
				if arrowPos.x + uiSize.x > wolf.SystemData:GetScreenW() - minDistFromScreen then
					self.arrowDir = "right"
					self:SetPos();
					return
				end
				self.ui:SetWorldPos(cc.p(arrowPos.x + arrowLen, posY))

			elseif "right" == self.arrowDir then
				if arrowPos.x < minDistFromScreen then
					self.arrowDir = "left"
					self:SetPos();
					return
				end
				self.ui:SetWorldPos(cc.p(arrowPos.x - uiSize.x - arrowLen, posY))
			end

			if self.ui:GetWorldPos().y < minDistFromScreen then
				self.ui:SetWorldPos(cc.p(self.ui:GetWorldPos().x, minDistFromScreen))
			elseif self.ui:GetWorldPos().y + uiSize.y > wolf.SystemData:GetScreenH() - minDistFromScreen then
				self.ui:SetWorldPos(cc.p(self.ui:GetWorldPos().x, wolf.SystemData:GetScreenH() - minDistFromScreen - uiSize.y))
			end
		
		elseif "top" == self.arrowDir or "bottom" == self.arrowDir then
			local posX = arrowPos.x - uiSize.x / 2 + (self.arrowDelta or 0) * self.ui:GetLocalScale().x

			if "top" == self.arrowDir then
				if arrowPos.y < minDistFromScreen then
					self.arrowDir = "bottom"
					self:SetPos();
					return
				end
				self.ui:SetWorldPos(cc.p(posX, arrowPos.y - uiSize.y - arrowLen))

			elseif "bottom" == self.arrowDir then
				if arrowPos.y + uiSize.y > wolf.SystemData:GetScreenH() - minDistFromScreen then
					self.arrowDir = "top"
					self:SetPos();
					return
				end
				self.ui:SetWorldPos(cc.p(posX, arrowPos.y + arrowLen))
			end

			if self.ui:GetWorldPos().x < minDistFromScreen then
				self.ui:SetWorldPos(cc.p(minDistFromScreen, self.ui:GetWorldPos().y))
			elseif self.ui:GetWorldPos().x + uiSize.x > wolf.SystemData:GetScreenW() - minDistFromScreen then
				self.ui:SetWorldPos(cc.p(wolf.SystemData:GetScreenW() - minDistFromScreen - uiSize.x, self.ui:GetWorldPos().y))
			end
		end

		if "left" == self.arrowDir then
			self.arrowLeft:Show()
			self.arrowLeft:SetWorldPos(cc.p(self.arrowLeft:GetWorldPos().x, arrowPos.y))
		elseif "right" == self.arrowDir then
			self.arrowRight:Show()
			self.arrowRight:SetWorldPos(cc.p(self.arrowRight:GetWorldPos().x, arrowPos.y))
		elseif "top" == self.arrowDir then
			self.arrowTop:Show()
			self.arrowTop:SetWorldPos(cc.p(arrowPos.x, self.arrowTop:GetWorldPos().y))
		elseif "bottom" == self.arrowDir then
			self.arrowBottom:Show()
			self.arrowBottom:SetWorldPos(cc.p(arrowPos.x, self.arrowBottom:GetWorldPos().y))
		end
	
	else
		self.ui:SetWorldPos(cc.pAdd(cc.p(wolf.SystemData:GetScreenW() / 2, wolf.SystemData:GetScreenH() / 2), cc.pMul(uiSize, -0.5)))
	end
end

function BagTreasureAttrIntro:GetNode()
	return self.ui
end

return BagTreasureAttrIntro