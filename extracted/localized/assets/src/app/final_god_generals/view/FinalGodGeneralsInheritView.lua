local FinalGodGeneralsInheritView = class("FinalGodGeneralsInheritView")

function FinalGodGeneralsInheritView:ctor(ui)
    self.panel_task = ui

    local label_task = wolf.UnitUIMgr:GetUINode(self.panel_task, "label_task")
    label_task:SetTextStr("final_god_generals_task")

    local label_task = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_bg/img_right_bg/img_bg1/label")
    label_task:SetTextStr("final_god_generals_task")

    for i=1,3 do
        local label_tip = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_tip"..i.."/label_tip")
        label_tip:SetTextStr("final_god_generals_inherit_tip"..i)
    end

    local label_select_tip = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn/label_select_tip")
    label_select_tip:SetTextStr("final_god_conversion_generals_exchange_tip")

    local btn_help = wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        FinalGodGeneralsMgr.ShowRuleView()
    end)

    local panel_btn = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn")
    local btn_select = wolf.UnitUIMgr:GetUINode(panel_btn, "btn_select")
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       FinalGodGeneralsMgr.LoadSelecltViewInfo()
    end)

    local btn_accept =  wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_accept")
    btn_accept:Hide()
end

function FinalGodGeneralsInheritView:Over()

end

function FinalGodGeneralsInheritView:LoadViewInfo(data, target_hero)
    local hero_recv = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_recv/hero_recv")
    self:UpdateHeroCard(hero_recv, target_hero)
    hero_recv:SetUIState(true)

    local btn_card_hero = wolf.UnitUIMgr:GetUINode(hero_recv, "btn_card_hero")
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(target_hero.champ_id))
    end)

    local hero_cost = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_cost/hero_cost")
    self:UpdateHeroCard(hero_cost)

    local btn_cost_hero = wolf.UnitUIMgr:GetUINode(hero_cost, "btn_card_hero")
    btn_cost_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       FinalGodGeneralsMgr.LoadSelecltViewInfo()
    end)

    self.cost_def = nil
    local btn_switch = wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_switch")
    UIbtn.MakeBtn(btn_switch, "town_hall_info_8", function ( ... )
        if not self.cost_def then
            MessageInfo.ShowMsgError("final_god_generals_exchange_error_tip3")
            return
        end

        if data.godlikeStoneNum < data.godlikeStone.num then
            local _data = UIicon.SacrificeRwdData( data.godlikeStone)
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, _data))
        else
            FinalGodGeneralsMgr.RequestExChangeGenerals(target_hero.champ_id, self.cost_def.champ_id)
        end
    end)

    local task_item = wolf.UnitUIMgr:GetUINode(self.panel_task, "task_item")
    local _data = UIicon.SacrificeRwdData(data.godlikeStone)
    _data.need = _data.num
    _data.num = data.godlikeStoneNum
    UIicon.SetItem(task_item, _data)
end

function FinalGodGeneralsInheritView:UpdateHeroCard( panel,data )
    local btn_card_hero = wolf.UnitUIMgr:GetUINode(panel, "btn_card_hero")
    local panel_piece = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_piece")
    panel_piece:Hide()
    local panel_battle = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_battle")
    panel_battle:Hide()
    local img_yuanfen = wolf.UnitUIMgr:GetUINode(btn_card_hero, "img_yuanfen")
    img_yuanfen:Hide()
    local panel_card = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_card/panel_hero_card")
    local label_lv = wolf.UnitUIMgr:GetUINode(panel_card, "label_lv")
    local label_name = wolf.UnitUIMgr:GetUINode(panel_card, "label_name")
    local label_name_n = wolf.UnitUIMgr:GetUINode(panel_card, "label_name_n")
    local img_frame = wolf.UnitUIMgr:GetUINode(panel_card, "img_frame")
    local icon = wolf.UnitUIMgr:GetUINode(panel_card, "clip/icon")
    if not data then
        label_lv:Hide()
        label_name:Hide()
        label_name_n:Hide()
        img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(8).."_1")
        icon:Hide()
    else
        label_lv:Show()
        label_name:Show()
        label_name_n:Show()
        icon:Show()
        UIHeroCard.SetPanelCardUI(panel_card, data)
    end
end

function FinalGodGeneralsInheritView:SelectHeroCallBack(data)
    local panel_btn = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn")
    local hero_cost = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_cost/hero_cost")

    if data then
        self:UpdateHeroCard(hero_cost,data)
        self.cost_def = data
        FinalGodGeneralsMgr.hero_def.quality_lv = 11
        if FinalGodGeneralsMgr.type == 2 then
            FinalGodGeneralsMgr.hero_def.quality_lv = 18
        elseif FinalGodGeneralsMgr.type == GeneralsEnterMgr.EnterType.Platinum then
            FinalGodGeneralsMgr.hero_def.quality_lv = 21
        end
        panel_btn:Hide()
    else
        self:UpdateHeroCard(hero_cost,nil)
        FinalGodGeneralsMgr.hero_def.quality_lv = 1
        panel_btn:Show()
    end
    -- local hero_recv = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_recv/hero_recv")
    -- self:UpdateHeroCard(hero_recv,FinalGodGeneralsMgr.hero_def)
    -- hero_recv:SetUIState(data ~= nil)
end

return FinalGodGeneralsInheritView