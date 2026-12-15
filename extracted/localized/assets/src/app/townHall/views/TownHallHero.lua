local TownHallHero = class("TownHallHero", require("src.app.common.view.UIDialogNew"))

function TownHallHero:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.hero_info = wolf.UnitUIMgr:GetUINode(TownHallMgr.ui_root, "layout_hero/panel_hero")
end

function TownHallHero:Start(taskItem)
    self.super.Start(self, self.hero_info, "town_hall_hero_info_1", true, true, false)

    self:RefreshHeroInfo(taskItem)
end

function TownHallHero:Over()
    self.hero_info:Hide()

    self.super.Over(self)
end

function TownHallHero:RefreshAdditionalCondition(targets)
    local ui = self.hero_info
    if nil ~= ui and self.hero_info:IsVisible() then
        TownHallMgr.view_ctrl:RefreshAddtionalConditionItem(ui, targets)
        for i = 1, 2 do
            if true == targets[i].complete then
                wolf.UnitUIMgr:GetUINode(ui, "extra_reward_" .. i .. "/bg_state"):SetIndex(0)
            else
                wolf.UnitUIMgr:GetUINode(ui, "extra_reward_" .. i .. "/bg_state"):SetIndex(1)
            end
        end
    end
end

--武将信息
function TownHallHero:RefreshHeroInfo(taskItem)
    if nil == self.hero_info then return end
    self.hero_info:Show()

    local selected_hero = TownHallMgr.view_ctrl:GetSelectedHero()

    TownHallMgr.RefreshAdditionalCondition(function(targets) self:RefreshAdditionalCondition(targets) end)

    local function OkButton()
        PageMgr.CloseView()
    end
    UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(self.hero_info, "ui_btn_yellow"), "town_hall_button_info_3", OkButton)

    local role_num = wolf.UnitUIMgr:GetUINode(self.hero_info, "role_num")
    role_num:SetTextStr(#selected_hero .. "/" .. taskItem.needHeroNum)
    if #selected_hero == taskItem.needHeroNum then
        role_num:SetTextTemplate("new_green")
    else
        role_num:SetTextTemplate("ui_number_special2")
    end

    local function SetHeroBoxItem(event)
        local item = event:GetData_object()
        local index = item:GetIndex()
        local ui = item:GetUIControl()
        index = index + 1

        local heroData = TownHallMgr.hero_list[index]

        --刷新UI
        local recommendImag = wolf.UnitUIMgr:GetUINode(ui, "recommend")
        if true == heroData.recommend then
            recommendImag:Show()
        else
            recommendImag:Hide()
        end

        wolf.UnitUIMgr:GetUINode(ui, "power_num"):SetTextStr(heroData.fightPower)
        wolf.UnitUIMgr:GetUINode(ui, "lv"):SetTextStr(heroData.lv .. wolf.TranslateMgr:GetInstance():GetText("san_slg_common_lv_2"))

        local yes = wolf.UnitUIMgr:GetUINode(ui, "img_yes")
        local isSelect = TownHallMgr.view_ctrl:IsSelectedHero(heroData.heroId)
        if true == isSelect then
            yes:Show()
        else
            yes:Hide()
        end
        local function SelectedHero()
            --选择或者取消选择
            if true == TownHallMgr.view_ctrl:IsSelectedHero(heroData.heroId) then
                yes:Hide()
                for i = 1, #selected_hero do
                    if selected_hero[i].heroId == heroData.heroId then
                        table.remove(selected_hero, i)
                        break
                    end
                end
            else
                --英雄满了
                if taskItem.needHeroNum == #selected_hero then
                    MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("town_hall_hero_info_9"))
                    return
                end
                yes:Show()
                table.insert(selected_hero, heroData)
            end
            TownHallMgr.CheckHero(taskItem.ngaId, TownHallMgr.view_ctrl:GetHeroIds(), function(targets) self:RefreshAdditionalCondition(targets) end)
            role_num:SetTextStr(#selected_hero .. "/" .. taskItem.needHeroNum)
            TownHallMgr.RefreshTaskInfoHero(taskItem)
        end
        local selectHeroBt = wolf.UnitUIMgr:GetUINode(ui, "ui_btn_select")
        if nil ~= heroData.leftTime then
            selectHeroBt:Hide()
        else
            selectHeroBt:Show()
            selectHeroBt:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectedHero)
        end

        local quality = heroData.aptitude
        quality = math.min(quality,6)
        wolf.UnitUIMgr:GetUINode(ui, "name_quality"):SetIndex(quality - 1)
        if heroData.qualLv == 1 then
            wolf.UnitUIMgr:GetUINode(ui, "name_quality/" .. quality):SetTextStr(heroData.name)
        else
            wolf.UnitUIMgr:GetUINode(ui, "name_quality/" .. quality):SetTextStr(heroData.name .. "+" .. tostring(heroData.qualLv - 1))
        end
        if not ProductLine.useMobo then
            wolf.UnitUIMgr:GetUINode(ui, "nation"):SetIndex(heroData.nation - 1)
        else
            wolf.UnitUIMgr:GetUINode(ui, "nation"):SetIndex(heroData.nation - 1 + 4)
        end
        wolf.UnitUIMgr:GetUINode(ui, "arm"):SetIndex(heroData.soldierType - 1)
        wolf.UnitUIMgr:GetUINode(ui, "hero_type"):SetIndex(heroData.role - 1)
        UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "icon"), UIicon.TownHall_HeroItem(heroData), nil)

        --英雄正在升级
        if nil ~= heroData.leftTime then
            wolf.UnitUIMgr:GetUINode(ui, "tasking"):Show()
            local time = TownHallMgr.view_ctrl:GetCdTime(heroData.ngaId)
            local cdTime = wolf.UnitUIMgr:GetUINode(ui, "tasking/cd")
            local taskItem = TownHallMgr.GetTaskItemByTaskId(heroData.ngaId)
            cdTime:SetProgressTime(math.abs(taskItem.taskTime) / 1000)
            cdTime:SetMaxNum(math.abs(taskItem.taskTime))
            cdTime:SetCurNum(time, true)
            cdTime:SetCurNum(0, false)
        else
            wolf.UnitUIMgr:GetUINode(ui, "tasking"):Hide()
        end
    end
    local hero_box = wolf.UnitUIMgr:GetUINode(self.hero_info, "box_hero")
    hero_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, SetHeroBoxItem)
    hero_box:SetItemNum(#TownHallMgr.hero_list)
end

return TownHallHero
