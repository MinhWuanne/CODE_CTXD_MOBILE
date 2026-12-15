local TabHeroStar = class("TabHeroStar")

function TabHeroStar:ctor(ui)
	self.ui = ui
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.funid_copper_listener = nil

	self.panel_elevate 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_elevate")
	self.panel_hero	   	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero")
	self.panel_attr	   	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr")
	self.panel_title   	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")

	self.panel_star		= wolf.UnitUIMgr:GetUINode(self.panel_title, "panel_star")
	self.rich_name		= wolf.UnitUIMgr:GetUINode(self.panel_title, "rich_name")
	self.icon_arms		= wolf.UnitUIMgr:GetUINode(self.panel_title, "icon_arms")
	self.panel_name		= wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_name")
	self.panel_val		= wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_val")
	self.img_hero		= wolf.UnitUIMgr:GetUINode(self.panel_hero, "img_hero")
	self.btn_upstar		= wolf.UnitUIMgr:GetUINode(self.panel_elevate, "panel_btns/ui_btn_yellow")
	self.prog_bar 		= wolf.UnitUIMgr:GetUINode(self.panel_elevate, "panel_cost/prog_bar")
	self.lbl_exp		= wolf.UnitUIMgr:GetUINode(self.panel_elevate, "panel_cost/lbl_exp")
    self.panel_coin     = wolf.UnitUIMgr:GetUINode(self.panel_elevate, "panel_cost/panel_coin")
	self.panel_prog		= wolf.UnitUIMgr:GetUINode(self.panel_elevate, "panel_prog")
    self.img_red        = wolf.UnitUIMgr:GetUINode(self.panel_elevate, "panel_btns/img_red")

    self.ui:Hide()

	local btn_convert	= wolf.UnitUIMgr:GetUINode(self.panel_elevate, "panel_btns/ui_btn_blue")
    UIbtn.MakeBtn(btn_convert, "hero_upgrade_star_generic_piece", function()
        local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
        if self.upgrade_star_data.upstar_index > 3 then
            MessageInfo.ShowMsgError("solider_can_up_star")
        elseif heroDef.star >= HeroMgr.HERO_MAX_STAR then
            MessageInfo.ShowMsgError("hero_max_star")
        else
            self:ConvertPieces() 
        end
    end)
	local btn_add		= wolf.UnitUIMgr:GetUINode(self.panel_elevate, "panel_btns/btn_add")
	btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:GetPiecesAccess() end)
end

function TabHeroStar:Start(hero_vid, refreshData)
	self.hero_vid = hero_vid

	self:UpdateHeroInfo(hero_vid)

    DoEvent.RequestEvent(Evt.Evt_Heros_Star_Info, function(hero_vid)
        self.upgrade_star_data = HeroMgr.heroStarCtrl:GetHeroStarData(hero_vid)
        self:UpdateHeroProg(hero_vid)
        self.ui:Show()
    end, {hero_vid, refreshData})
    
    if not self.funid_copper_listener then
        self.funid_copper_listener = ValueModify.AddEventListen(ValueModify.type.gold, function() self:UpdateUpgradeCostLabel() end)
    end
end

function TabHeroStar:Over()
    if self.funid_copper_listener then
        ValueModify.RemoveEventListen(ValueModify.type.gold, self.funid_copper_listener)
        self.funid_copper_listener = nil
    end
    self.hero_vid = HeroMgr.HERO_VID_NONE
end

function TabHeroStar:UpdateHeroInfo(hasAction)
	local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
	if not heroDef then return end

    local attr = {"att", "def", "maxHp"}
    for i = 0, self.panel_name:GetChildNum()-1 do
        local child = self.panel_name:GetChildByName("panel_" .. attr[i+1])
        Utils.CreateHeroAttrNode(child, attr[i+1])
    end
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_att"):SetTextStr(heroDef.att)
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_def"):SetTextStr(heroDef.def)
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_hp"):SetTextStr(heroDef.hp_max)

    Utils.SetHeroFrameAction(self.img_hero, heroDef.pic)
    Utils.ShowStar(self.panel_star, heroDef.star, false)
    local hero_name = heroDef.quality_sub_lv == 0 and heroDef.name or heroDef.name .. "+" .. heroDef.quality_sub_lv
    local lv_str = "   " .. Utils.GetString("san_slg_common_lv") .. " "

    local html_str = Utils.GenerateHtmlStr({hero_name, "new_" .. Utils.GetQuality(heroDef.quality), 24}, 
                                           {"", "new_common", 24}, 
                                           {lv_str .. heroDef.lv, "new_" .. Utils.GetQuality(heroDef.quality), 24, 2})    
    self.rich_name:SetTextStr(html_str)
    --
    self.icon_arms:SetImageInfo(Utils.GetHeroArms(heroDef.role, "icon_bingzhong_"))
end

function TabHeroStar:UpdateHeroProg()
    local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    if not heroDef then return end
    self.img_red:SetVisible(false and heroDef.canUpStar)
    
    if self.upgrade_star_data.upstar_index <= 3 then
        if heroDef.star >= HeroMgr.HERO_MAX_STAR then
            UIbtn.MakeBtn(self.btn_upstar, "equip_star_full")
            UIbtn.ForbidBtn(self.btn_upstar)
        else
            UIbtn.ActiveBtn(self.btn_upstar)
            UIbtn.MakeBtn(self.btn_upstar, "solider_up_rank", function()
                self:ActiveCondition(self.upgrade_star_data.upstar_index)
                GuideMgr.CheckShow(true)
            end)
        end

        if not self.upgrade_star_data.conditions[self.upgrade_star_data.upstar_index] then return end

        local materials = self.upgrade_star_data.conditions[self.upgrade_star_data.upstar_index].material
        local has_num = self.upgrade_star_data.conditions[self.upgrade_star_data.upstar_index].has_num
        local num = materials.num
        self.prog_bar:SetPercentage(has_num/num, true)
		self.lbl_exp:SetTextTemplate("new_number")
        self.lbl_exp:SetTextStr(has_num .. '/' .. num)
    elseif self.upgrade_star_data.upstar_index > 3 then
        self.lbl_exp:SetTextStr("solider_can_up_star")
        self.lbl_exp:SetTextTemplate("new_common")
        self.prog_bar:SetPercentage(100)
        UIbtn.MakeBtn(self.btn_upstar, "solider_up_star", function() self:UpStar() end)
    end

    for i = 1, 3 do
        condition_def = self.upgrade_star_data.conditions[i]
        if nil == condition_def then return end
    	local icon = self.panel_prog:GetChildByName(i)
        local img_circle = wolf.UnitUIMgr:GetUINode(icon, "img_bg/img_circle")
        local img_icon = wolf.UnitUIMgr:GetUINode(icon, "img_bg/img_icon")
        img_icon:SetUIState(false)

        if condition_def.load_num >= condition_def.material.num then    --actived
            img_circle:RemoveAllAction()
            img_circle:SetLocalAlpha(255)
            img_circle:Show()
            img_icon:SetUIState(true)
        elseif condition_def.has_num >= condition_def.material.num then -- can active
            img_circle:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(wolf.DoFadeOut:Create(1), wolf.DoFadeIn:Create(1))))
        else
            img_circle:Hide()
        end
    end
    if self.upgrade_star_data.upstar_index <= 2 then
        self.panel_prog:GetChildByName("prog_bar1"):SetPercentage(0, true)
        self.panel_prog:GetChildByName("prog_bar2"):SetPercentage(0, true)
    elseif self.upgrade_star_data.upstar_index == 3 then
        self.panel_prog:GetChildByName("prog_bar1"):SetPercentage(100, true)
        self.panel_prog:GetChildByName("prog_bar2"):SetPercentage(0, true)
    else
        self.panel_prog:GetChildByName("prog_bar1"):SetPercentage(100, true)
        self.panel_prog:GetChildByName("prog_bar2"):SetPercentage(100, true)
    end
end

function TabHeroStar:OnConditionActived(hero_vid, index, attr_add)	
    if nil == self.ui or not self.ui:IsVisible() or hero_vid ~= self.hero_vid then return end

    self:UpdateHeroInfo(true)
    self:UpdateHeroProg()
end

-- 升阶
function TabHeroStar:ActiveCondition(index)
	HeroMgr.LoadUpgradeMaterial("star", self.hero_vid, index-1, function(hero_vid, index, attr_add)
		self:OnConditionActived(hero_vid, index, attr_add)
	end)
end

-- 升星
function TabHeroStar:UpStar()
    local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    if self.upgrade_star_data.upgrade_copper_cost > ValueModify.GetValue(ValueModify.type.gold) then
        MessageInfo.ShowMsgError("equip_strength_coin_shortage")
    elseif heroDef.star >= HeroMgr.HERO_MAX_STAR then
        MessageInfo.ShowMsgError("hero_max_star")
    else
        HeroMgr.UpgradeHeroStar(self.hero_vid, function(hero_vid, before) self:OnStarUpgraded(hero_vid, before) end)
    end
end

function TabHeroStar:OnStarUpgraded(hero_vid, hero_def_before)
    if nil == self.ui or not self.ui:IsVisible() or hero_vid ~= self.hero_vid then return end
    self:UpdateHeroInfo(true)
    self:UpdateHeroProg()
    HeroMgr.heroTopCtrl:ShowHeroStarUpdated(hero_vid, hero_def_before, HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid), nil)
end

function TabHeroStar:ConvertPieces()
    local need_num = 0
    local has_num = 0
    for _, condition_def in pairs(self.upgrade_star_data.conditions) do
        need_num = need_num + condition_def.material.num
        if condition_def.load_num >= condition_def.material.num then
            has_num = has_num + condition_def.material.num
        else
            has_num = has_num + condition_def.has_num
        end
    end
    local condition_def = self.upgrade_star_data.conditions[self.upgrade_star_data.upstar_index]
    need_num = condition_def.material.num
    has_num = condition_def.has_num
    HeroMgr.heroTopCtrl:ShowConvertHeroPieceView(self.hero_vid, need_num, has_num, function(hero_vid, has_num)
        self:OnPieceConverted(hero_vid, has_num)
        Utils.Delay(function ()
            HeroMgr.heroView:RegistTabRp()
        end,1)
    end)
end

function TabHeroStar:OnPieceConverted(target_hero_vid, has_num)
    if nil == self.ui or not self.ui:IsVisible() then return end
    if target_hero_vid ~= self.hero_vid then return end
    local condition_def = self.upgrade_star_data.conditions[self.upgrade_star_data.upstar_index]
    condition_def.has_num = has_num
    self:UpdateHeroProg()
end

function TabHeroStar:GetPiecesAccess()
    local condition_def = self.upgrade_star_data.conditions[1]
    if nil == condition_def then return end

    local data = condition_def.material
    PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpstarData(data)))
end

function TabHeroStar:UpdateUpgradeCostLabel()
    local labels_upgrade_cost = wolf.UnitUIMgr:GetUINode(self.panel_coin, "Labels_upgrade_cost")
    local copper = ValueModify.GetValue(ValueModify.type.gold)
    local index = 0
    if copper < self.upgrade_star_data.upgrade_copper_cost then
        index = 1
    end
    labels_upgrade_cost:SetIndex(index)
    labels_upgrade_cost:GetControlByIndex(index):SetTextStr(tostring(self.upgrade_star_data.upgrade_copper_cost))
end

return TabHeroStar