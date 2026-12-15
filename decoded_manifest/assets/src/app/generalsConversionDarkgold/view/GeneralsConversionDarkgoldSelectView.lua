local GeneralsConversionDarkgoldSelectView =  class("GeneralsConversionDarkgoldSelectView", require "src.app.common.view.UIDialogNew")

function GeneralsConversionDarkgoldSelectView:ctor(ui,callback)
    self.ui = ui
    self.panel_chariot  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_chariot")

    self.panel_aweaking = wolf.UnitUIMgr:GetUINode(self.ui, "panel_aweaking")
    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowHeroCard(event)
    end)

    local btn_left = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    local btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    UIHelper.SetBoxLRBtnActive(btn_left, btn_right, self.box, 257)
    self._cb = callback
    self.super.ctor(self, DialogType.tishi)
    self.select_idx = -1
end

function GeneralsConversionDarkgoldSelectView:Start( datas )
    self.super.Start(self, self.ui, "town_hall_hero_info_1", nil, nil, nil)
    self:SetBtn("san_slg_common_ok",function()
        PageMgr.CloseView()
        if self._cb then
            local data = self.datas[self.select_idx]
            self._cb(data)
        end
    end)
    self.datas = datas
    self.box:SetItemNum(#datas)
end

function GeneralsConversionDarkgoldSelectView:Over( )
    self.super.Over(self)
end


function GeneralsConversionDarkgoldSelectView:ShowHeroCard( evt )
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    local data = self.datas[index]

    local lbl_fate      = wolf.UnitUIMgr:GetUINode(ui, "lbl_fate")
    lbl_fate:Hide()
    local img_yes       = wolf.UnitUIMgr:GetUINode(ui, "img_circle/img_yes")
    if self.select_idx == index then
        self.img_yes = img_yes
        img_yes:Show()
    else
        img_yes:Hide()
    end

    local btn_card_hero = wolf.UnitUIMgr:GetUINode(ui, "btn_card_hero")
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local result = self:Select(index)
        if result then
            img_yes:Show()
            self.img_yes = img_yes
        else
            img_yes:Hide()
        end
    end)
    local panel_battle = wolf.UnitUIMgr:GetUINode(ui, "btn_card_hero/panel_battle")
    panel_battle:Hide()
    local img_yuanfen = wolf.UnitUIMgr:GetUINode(ui, "btn_card_hero/img_yuanfen")
    img_yuanfen:Hide()
    local panel_card = wolf.UnitUIMgr:GetUINode(ui, "btn_card_hero/panel_card/panel_hero_card")
    UIHeroCard.SetPanelCardUI(panel_card, data)
    panel_card:SetUIState(true)    
end

function GeneralsConversionDarkgoldSelectView:Select( idx )
    local result = false
    if self.select_idx == idx then
        self.select_idx = -1
    else
        self.select_idx = idx
        if self.img_yes then
            self.img_yes:Hide()
        end
        result = true
    end
    self.img_yes = nil
    return result
end

return GeneralsConversionDarkgoldSelectView