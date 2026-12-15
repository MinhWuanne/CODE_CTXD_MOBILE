local DecoItemInfo = class("DecoItemInfo")

function DecoItemInfo:ctor()
	self.item = wolf.UnitUIMgr:CreateUITemplate("panel_deco_info_item", true)

	self.baseAttr 	= wolf.UnitUIMgr:GetUINode(self.item, "base")
	self.extraAttr 	= wolf.UnitUIMgr:GetUINode(self.item, "extra")
	self.skill 		= wolf.UnitUIMgr:GetUINode(self.item, "skill")
	self.rich_name  = wolf.UnitUIMgr:GetUINode(self.item, "rich_name")
	self.btn_close  = wolf.UnitUIMgr:GetUINode(self.item, "btn_close")
	self.bg 	    = wolf.UnitUIMgr:GetUINode(self.item, "bg")
	self.bg_title   = wolf.UnitUIMgr:GetUINode(self.item, "bg_title")
	self.btn_left	= wolf.UnitUIMgr:GetUINode(self.item, "panel_btns/left")
	self.btn_mid	= wolf.UnitUIMgr:GetUINode(self.item, "panel_btns/mid")
	self.btn_right	= wolf.UnitUIMgr:GetUINode(self.item, "panel_btns/right")
	--
	self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SetVisible(false)
	end)
	--
	self:SetVisible(false)
end

function DecoItemInfo:Start(decoInfo)
	self.decoInfo = decoInfo
	--
	self.rich_name:SetTextStr(string.format(Utils.GetString("deco_manager_info_1"), "new_"..Utils.GetQuality(self.decoInfo.quality), self.decoInfo.name, self.decoInfo.champId and Utils.GetString("equip_treasure_equip_also") or ""))
	--
	self:UpdateBaseAttr()
	self:UpdateExtraAttr()
	self:UpdateSkillAttr()
end

function DecoItemInfo:Over()
	self.item:UnActive()
	self.item = nil
end

function DecoItemInfo:SetBtns(text_1, func_1, text_2, func_2)
	if func_2 then
		self.btn_left:Show()
		self.btn_right:Show()
		self.btn_mid:Hide()
		UIbtn.MakeBtn(self.btn_left, text_1, func_1)
		UIbtn.MakeBtn(self.btn_right, text_2, func_2)
		self.bg:SetImageInfo("duihua_bg")
		self.bg_title:Hide()
	else
		self.btn_left:Hide()
		self.btn_right:Hide()
		self.btn_mid:Show()
		UIbtn.MakeBtn(self.btn_mid, text_1, func_1)
		self.bg:SetImageInfo("common_jiemian_bg")
		self.bg_title:Show()
	end
end

function DecoItemInfo:UpdateBaseAttr()
	local rich_lv 	= wolf.UnitUIMgr:GetUINode(self.baseAttr, "rich_lv")
	local rich_star = wolf.UnitUIMgr:GetUINode(self.baseAttr, "rich_star")
	local rich_base = wolf.UnitUIMgr:GetUINode(self.baseAttr, "rich_base")
	--
	rich_lv:SetTextStr(string.format(Utils.GetString("deco_manager_info_3"), self.decoInfo.lv))
	rich_star:SetTextStr(string.format(Utils.GetString("deco_manager_info_4"), self.decoInfo.star))
	rich_base:SetTextStr(string.format(Utils.GetString("deco_manager_info_5"), self.decoInfo.mainAttrStr:GetNameString(), self.decoInfo.mainAttrStr:GetValueString()))
end

function DecoItemInfo:UpdateExtraAttr()
	for i = 1, 4 do
		local rich_extra = wolf.UnitUIMgr:GetUINode(self.extraAttr, "rich_"..i)
        local attr = self.decoInfo.extraAttr.attrs[i]
        local attrDef = self.decoInfo.extraAttrStr[i]
        rich_extra:SetTextStr(Utils.GenerateHtmlStr({
            attrDef:GetNameString()..attrDef:GetValueString(),
            attr.isActivated and "new_zhanli2" or "new_common2", 20}))
	end
end

function DecoItemInfo:UpdateSkillAttr()
    local str = ""
    for i = 1, 2 do
        str = str ..  ((i==1) and "" or "\n") .. self.decoInfo.setDesc[i]
    end
    local lbl_skill = wolf.UnitUIMgr:GetUINode(self.skill, "lbl_skill")
    lbl_skill:SetTextStr(str)
end

function DecoItemInfo:GetNode()
	return self.item
end

function DecoItemInfo:SetParent(parent)
	parent:AddChild(self.item)
end

function DecoItemInfo:SetPos(poc)
	self.item:SetLocalPos(pos)
end

function DecoItemInfo:SetVisible(visible)
	-- if self.item:IsVisible() then
	-- 	if not visible then
	-- 		self.item:PlayHide()
	-- 	else
	-- 		self.item:PlayUser(UIAct.user_0)
	-- 	end
	-- else
	-- 	if visible then
	-- 		self.item:Hide()
	-- 		self.item:PlayShow()
	-- 	end
	-- end
	self.item:SetVisible(visible)
end

function DecoItemInfo:IsVisible()
	return self.item:IsVisible()
end

return DecoItemInfo