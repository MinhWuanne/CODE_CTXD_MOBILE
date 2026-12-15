local FinalGodGeneralsExchangeView = class("FinalGodGeneralsExchangeView")

function FinalGodGeneralsExchangeView:ctor(ui)
    self.panel_task = ui

    local btn_help = wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        FinalGodGeneralsMgr.ShowRuleView()
    end)
end

function FinalGodGeneralsExchangeView:Over()
end

function FinalGodGeneralsExchangeView:LoadViewInfo(tasks_data, target_hero)
    self.tasks_data = tasks_data

    local btn_accept = wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_accept")
    local img_start = wolf.UnitUIMgr:GetUINode(self.panel_task, "img_start")
    if tasks_data.taskGoingOn then
        img_start:Show()
        btn_accept:Hide()
    else
        btn_accept:Show()
        img_start:Hide()
        -- wolf.UnitUIMgr:GetUINode(btn_accept, "btn"):SetUIState(tasks_data.canDoTask)


        UIbtn.MakeBtn(btn_accept, "red_generals_accept_task", function ( ... )
            if tasks_data.ownedHeroChipNum < tasks_data.godlikeHeroChip.num then
                local data = UIicon.SacrificeRwdData( tasks_data.godlikeHeroChip)
                PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, data))
            else
                FinalGodGeneralsMgr.StartDoTask(target_hero.champ_id)
            end
        end)
    end

    local btn_switch = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_heros/btn_switch")
    wolf.UnitUIMgr:GetUINode(btn_switch, "btn"):SetUIState(tasks_data.canCompose)
    UIbtn.MakeBtn(btn_switch, "town_hall_info_8", function ( ... )
        FinalGodGeneralsMgr.RequestExChangeGenerals(target_hero.champ_id)
    end)

    local hero_recv = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_heros/panel_hero_recv/hero_recv")
    self:UpdateHeroCard(hero_recv, target_hero)
    hero_recv:SetUIState(true)

    local btn_card_hero = wolf.UnitUIMgr:GetUINode(hero_recv, "btn_card_hero")
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(target_hero.champ_id))
    end)
    self:ShowHeroIcons()

    local task_item = wolf.UnitUIMgr:GetUINode(self.panel_task, "task_item")
    local _data = UIicon.SacrificeRwdData(tasks_data.godlikeHeroChip)
    _data.need = _data.num
    _data.num = tasks_data.ownedHeroChipNum
    UIicon.SetItem(task_item, _data)

    local datas = FinalGodGeneralsMgr.dataMgr:GetListDatas()
    local has_heros = 0
    for i=1,#datas.hero_infos do
        if datas.hero_infos[i].recruit then
            has_heros = has_heros + 1
        end
    end

    local label_task_rule = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_heros/label_task_rule")
    if self.tasks_data.cannotRecruitReason ~= nil then
        label_task_rule:Show()
        label_task_rule:SetTextStr(self.tasks_data.cannotRecruitReason)
    else
        label_task_rule:Hide()
    end
end

function FinalGodGeneralsExchangeView:UpdateHeroCard( panel,data )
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
        img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(9))
        icon:Hide()
    else
        label_lv:Show()
        label_name:Show()
        label_name_n:Show()
        icon:Show()
        UIHeroCard.SetPanelCardUI(panel_card, data)
    end
end

function FinalGodGeneralsExchangeView:ShowHeroIcons()
    for i=1,6 do
        local panel_hero_icon = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_heros".."/panel_hero_icon"..i)
        local panel_common_hero = wolf.UnitUIMgr:GetUINode(panel_hero_icon, "panel_final_god_hero_icon/item/common_hero")

        local data = self.tasks_data.taskHeroes[i]

        local hero_lock = data.hasHero
        if not self.tasks_data.taskGoingOn then
            hero_lock = false
        end

        local hero_data = {
            heroId     = data.heroId,
            name       = data.name,
            pic        = data.pic,
            quality    = data.aptitude,
            hasHero    = hero_lock,
        }

        local panel_line = wolf.UnitUIMgr:GetUINode(panel_hero_icon, "panel_line")
        panel_line:Hide()
        UIicon.SetItem(panel_common_hero, UIicon.FinalGodExchangeData(hero_data), function()
            -- panel_line:Show()
        end)

        local img_shine = wolf.UnitUIMgr:GetUINode(panel_common_hero, "img_shine")
        panel_hero_icon:SetUIState(hero_lock)
        if hero_lock then
            img_shine:Show()
            panel_line:Show()
        else
            img_shine:Hide()
            panel_line:Hide()
        end
    end
end

return FinalGodGeneralsExchangeView