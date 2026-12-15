local TabGemAttr = class("TabGemAttr")

function TabGemAttr:ctor(ui)
	self.ui = ui

	self.rich_title = wolf.UnitUIMgr:GetUINode(self.ui, "rich_title")
	self.panel_attr = wolf.UnitUIMgr:GetUINode(self.ui, "attr")
	self.btn_switch = wolf.UnitUIMgr:GetUINode(self.ui, "btn_switch")
	self.btn_unload = wolf.UnitUIMgr:GetUINode(self.ui, "btn_unload")
    --
    UIbtn.MakeBtn(self.btn_unload, "suits_attr_info_4", function()
        self:UnLoadGem(self.decoPos)
    end)
    UIbtn.MakeBtn(self.btn_switch, "suits_attr_info_5", function()
        self:SwitchGem(self.decoPos)
    end)

    self.ui:Hide()
end

function TabGemAttr:Start(heroVid, equipVid, equipPos, gemPos)
	self.heroVid, self.equipVid, self.equipPos, self.gemPos = heroVid, equipVid, equipPos, gemPos
	--
	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
	self.gemInfo = GemMgr.gemInfoCtrl:GetGemInfoDef(self.equipPos, self.gemPos)
	self:UpdateUI()
	--
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:DoFpTips()
        end)
    end
end

function TabGemAttr:Over()
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
	self.ui:Hide()
end

function TabGemAttr:UpdateUI()
	local status = GemMgr.gemListCtrl:GetGemholeState(self.equipVid, self.gemPos)
	if GemMgr.GemItemStatus.DRESS == status then
	    local str = string.format(Utils.GetString("gem_info_2"), "new_"..Utils.GetQuality(self.gemInfo.quality).."2", self.gemInfo.itemInfo.name, self.gemInfo.lv)
	    self.rich_title:SetTextStr(str)
		self:UpdateAttr()
    	UIbtn.ActiveBtn(self.btn_unload)
	else
		self:ResetView()
	end
	self.ui:Show()
end

function TabGemAttr:UpdateAttr()
	local lbl_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_attr")
	lbl_attr:SetTextStr(self.gemInfo.attrs[1].attrDef:GetNameString()..self.gemInfo.attrs[1].attrDef:GetValueString())
	--
	for i = 1, 3 do
		local lbl_addition = wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_addition"..i)
		lbl_addition:SetTextStr(self.gemInfo.attrs[i+1].attrDef:GetNameString()..self.gemInfo.attrs[i+1].attrDef:GetValueString())
        if self.gemInfo.attrs[i+1].isActivated then
            lbl_addition:SetTextTemplate("new_tuzhang4")
        else
            lbl_addition:SetTextTemplate("new_tuzhang3")
        end
	end
end

function TabGemAttr:ResetView()
    self.rich_title:SetTextStr(Utils.GenerateHtmlStr({"--", "new_common2", 22}))
	wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_attr"):SetTextStr("--")
    for i = 1, 3 do
        wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_addition"..i):SetTextStr("--")
    end
    UIbtn.ForbidBtn(self.btn_unload)
end

-- 卸载宝石
function TabGemAttr:UnLoadGem()
	local function Callback()
		GemMgr.gemInfoCtrl:RemoveGemInfoDef(self.equipPos, self.gemPos)
		GemMgr.gemListCtrl:RemvoeGem(self.equipVid, self.gemPos)
		--
		self:ResetView()
		GemMgr.gemView:UpdateGem(self.gemPos)
	end
	GemMgr.UnLoadGem(self.heroVid, self.equipVid, self.gemPos, Callback)
end

-- 更换宝石
function TabGemAttr:SwitchGem()
	GemMgr.gemView:ShowGemSelectView(self.gemPos)
end

-- 战力提升飘字
function TabGemAttr:DoFpTips()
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
            TipsType = 2,
            callback = function()
                self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            end
        }
        TipsMgr.AddTips(_t_tips)
        --
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    end
end

return TabGemAttr