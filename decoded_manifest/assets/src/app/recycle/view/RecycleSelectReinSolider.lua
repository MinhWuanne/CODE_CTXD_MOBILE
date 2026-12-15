local RecycleSelectReinSolider = class("RecycleSelectReinSolider", require "src.app.common.view.UIDialogNew")

function RecycleSelectReinSolider:ctor(ui)
	self.ui = ui

	self.selVid = -1

    self.super.ctor(self, DialogType.tishi, true)

	self.box 		= wolf.UnitUIMgr:GetUINode(self.ui, "box")
	self.btn_left 	= wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.btn_right 	= wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")

	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:SetBoxItem(evt)  end)
	UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box, 257)

end

function RecycleSelectReinSolider:Start(hero_array, callback,idx)
	self.heros_array = hero_array
	self.box:SetItemNum(#self.heros_array)

    local title = "recycle_btn_rein_select_hero_title"..idx
    local tip = "recycle_btn_rein_hero_tip"..idx
    local label_tip = wolf.UnitUIMgr:GetUINode(self.ui, "label_tip")
    label_tip:SetTextStr(tip)
    label_tip:Show()
    self.super.Start(self, self.ui, title)
    self.super.SetBtn(self, nil, function()
    	if callback then
    		callback(self.selVid)
    	end
    	PageMgr.CloseView()
    end)
end

function RecycleSelectReinSolider:Over()
    self.super.Over(self)
    local label_tip = wolf.UnitUIMgr:GetUINode(self.ui, "label_tip")
    label_tip:Hide()
end

function RecycleSelectReinSolider:SetBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local hero_def = self.heros_array[index]
    if not hero_def then return end

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn_recycle_hero")
    local img_yes = wolf.UnitUIMgr:GetUINode(btn, "img_circle/img_yes")
    local lbl_fate = wolf.UnitUIMgr:GetUINode(btn, "lbl_fate")
    local panel_hero_card = wolf.UnitUIMgr:GetUINode(btn, "panel_card/panel_hero_card")
    local label_lv = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_lv")
    local label_name = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_name")
    local label_name_n    = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_name_n")
    local img_bz = wolf.UnitUIMgr:GetUINode(panel_hero_card, "img_bz")
    local panel_star = wolf.UnitUIMgr:GetUINode(panel_hero_card, "star")
    local img_frame = wolf.UnitUIMgr:GetUINode(panel_hero_card, "img_frame")
    local img_hero = wolf.UnitUIMgr:GetUINode(panel_hero_card, "clip/icon")
    local img_juexing   = wolf.UnitUIMgr:GetUINode(btn, "img_juexing")

    if self.selVid == hero_def.champ_id then
    	img_yes:Show()
    else
    	img_yes:Hide()
    end

    label_name_n:Hide()
    lbl_fate:SetVisible(hero_def.showLink==true)
    label_lv:SetTextStr(hero_def.lv .. Utils.GetString("emperor_rule_info_7"))
    img_juexing:SetVisible(hero_def.isJuexing~=0)
    local lbl_statue = wolf.UnitUIMgr:GetUINode(btn, "lbl_statue")
    lbl_statue:Hide()
    if type(hero_def.ifOwn) ~= "nil" then
        if hero_def.ifOwn then
            lbl_statue:SetTextStr("soldier_recruit_also")
            lbl_statue:SetTextTemplate("new_ts2")
        else
            lbl_statue:SetTextStr("soldier_recruit_none")
            lbl_statue:SetTextTemplate("new_ts4")
        end
        lbl_statue:Show()
    end
    local hero_data = Config.tHERO_ID[tostring(hero_def.hero_id)]
    img_bz:SetImageInfo(Utils.GetHeroArms(tonumber(hero_data.role)))

    local ext_str = ""
    if tonumber(hero_data.aptitude) > 5 then
        ext_str = "_1"
    else

    end

    img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_data.aptitude)..ext_str)
    
    if hero_def.quality_lv-1 == 0 then
        label_name:SetTextStr(hero_def.name)
    else
        label_name:SetTextStr(hero_def.name .. "+" .. hero_def.quality_lv-1)
    end
    label_lv:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    label_name_n:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))

    img_hero:SetImageFileInfo("Data/Art/Frame/pic/miniCard.module")
    img_hero:SetImageInfo(hero_def.pic)
    img_hero:SetLocalScale(1.3)
    img_hero:SetLocalPos(cc.p(5, -15))

    local function Click()
        if hero_def.ifOwn then
            MessageInfo.ShowMsgError("recycle_btn_rein_select_hero_limit2")
            return
        end
    	self.selVid = hero_def.champ_id
    	self.box:RefreshItem()
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Click)
end

return RecycleSelectReinSolider