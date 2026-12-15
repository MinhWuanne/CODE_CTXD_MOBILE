local TownHallTaskInfo = class("TownHallTaskInfo")

function TownHallTaskInfo:ctor()
    self.task_info = wolf.UnitUIMgr:GetUINode(TownHallMgr.ui_root, "layout_task_info")
end

function TownHallTaskInfo:Start(taskItem)
    local function BackCallback()
        TownHallMgr.RefreshTownHall()
        self:HideTaskInfo()
    end
    UITitle.SetTitleUIBack(BackCallback)
    
    self:RankHeroList(TownHallMgr.hero_list)
    self:RefreshTaskInfo(taskItem)

    TownHallMgr.info_view = self
end

function TownHallTaskInfo:Over()
    if TownHallMgr.info_view ~= nil then
        self.task_info:Hide()
    end

    TownHallMgr.info_view = nil
end

--任务信息
function TownHallTaskInfo:RefreshTaskInfo(taskItem)
    if nil == self.task_info then return end

    self.task_info:Show()

    TownHallMgr.view_ctrl:RefreshTaskItem(wolf.UnitUIMgr:GetUINode(self.task_info, "panel_info_1"), taskItem, true)
    TownHallMgr.view_ctrl:RefreshTaskItemReward(wolf.UnitUIMgr:GetUINode(self.task_info, "panel_info_2"), taskItem)

    local intro = wolf.UnitUIMgr:GetUINode(self.task_info, "panel_info_1/intro")
    intro:SetTextStr(taskItem.intro)

    TownHallMgr.view_ctrl:ResetSelectedHero()
    self:RefreshTaskInfoHero(taskItem)
end

function TownHallTaskInfo:HideTaskInfo()
    PageMgr.CloseView()
end

function TownHallTaskInfo:RefreshTaskInfoHero(taskItem)
    TownHallMgr.CheckHero(taskItem.ngaId, TownHallMgr.view_ctrl:GetHeroIds(), function(targets) self:RefreshAdditionalCondition(targets) end)
    
    --武将信息
    local selected_hero = TownHallMgr.view_ctrl:GetSelectedHero()

    local info_2 = wolf.UnitUIMgr:GetUINode(self.task_info, "panel_info_2")
    wolf.UnitUIMgr:GetUINode(info_2, "info_num"):SetTextStr(#selected_hero .. "/" .. taskItem.needHeroNum)

    local function BeginTask()
        if #selected_hero < taskItem.needHeroNum then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("town_hall_hero_info_4"))
        else
            TownHallMgr.TaskBegin(taskItem.ngaId, TownHallMgr.view_ctrl:GetHeroIds())
            self:HideTaskInfo()
        end
    end
    local function AutoSelectHero()
        --自动选择武将
        TownHallMgr.view_ctrl:ResetSelectedHero()
        selected_hero = TownHallMgr.view_ctrl:GetSelectedHero()

        for i = 1, taskItem.needHeroNum do
            if nil == TownHallMgr.hero_list[i] then
                break
            elseif nil ~= TownHallMgr.hero_list[i].leftTime then --有其他任务
                break
            else
                table.insert(selected_hero, TownHallMgr.hero_list[i])
            end
        end
        --刷新
        self:RefreshTaskInfoHero(taskItem)
        TownHallMgr.CheckHero(taskItem.ngaId, TownHallMgr.view_ctrl:GetHeroIds(), function(targets) self:RefreshAdditionalCondition(targets) end)
        --没有选择到足够的武将
        if #selected_hero < taskItem.needHeroNum then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("town_hall_info_21"))
        end
    end
    UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(info_2, "ui_btn_blue"), "town_hall_button_info_1", AutoSelectHero)
    UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(info_2, "ui_btn_yellow"), "town_hall_button_info_2", BeginTask)

    local cd = wolf.UnitUIMgr:GetUINode(info_2, "cd/cd")
    cd:SetProgressTime(math.abs(taskItem.taskTime) / 1000)
    cd:SetMaxNum(math.abs(taskItem.taskTime))

    for i = 1, 5 do
        local hero = wolf.UnitUIMgr:GetUINode(info_2, "heros/town_hall_hero_" .. i)
        local heroInfo = selected_hero[i]
        if nil ~= heroInfo then
            wolf.UnitUIMgr:GetUINode(hero, "p1/clip/add"):Hide()
            wolf.UnitUIMgr:GetUINode(hero, "p1/role"):Show()
            UIicon.SetItem(wolf.UnitUIMgr:GetUINode(hero, "p1/role"), UIicon.TownHall_HeroItem2(heroInfo))
        else
            wolf.UnitUIMgr:GetUINode(hero, "p1/clip/add"):Show()
            wolf.UnitUIMgr:GetUINode(hero, "p1/role"):Hide()
        end
        if i > taskItem.needHeroNum then
            hero:Hide()
        else
            hero:Show()
        end
        local function HeroClick()
            --先排序
            self:RankHeroList(TownHallMgr.hero_list)
            TownHallMgr.ShowTownHallHeroInfo(taskItem)
        end
        hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, HeroClick)
    end
end

--俩个额外条件
function TownHallTaskInfo:RefreshAdditionalCondition(targets)
    local ui = wolf.UnitUIMgr:GetUINode(self.task_info, "panel_info_2")
    if nil ~= ui and self.task_info:IsVisible() then
        TownHallMgr.view_ctrl:RefreshAddtionalConditionItem(ui, targets)
    end
end

--对英雄列表进行排序
function TownHallTaskInfo:RankHeroList(heroList)
    local function SortHero(hero1, hero2)
        --判断是否在进行其他任务
        if nil == hero1.leftTime and nil ~= hero2.leftTime then
            return true
        elseif nil ~= hero1.leftTime and nil == hero2.leftTime then
            return false
        else
            --判断是否选中
            if true == self:IsSelectedHero(hero1.heroId) and false == self:IsSelectedHero(hero2.heroId) then --一个选中一个没有选中
                return true
            elseif false == self:IsSelectedHero(hero1.heroId) and true == self:IsSelectedHero(hero2.heroId) then
                return false
            else --俩个都没有选中或者俩个都选中了
                --判断是否有推荐
                if true == hero1.recommend and false == hero2.recomend then
                    return true
                elseif false == hero1.recommend and true == hero2.recomend then
                    return false
                else
                --判断战力
                    if hero1.fightPower > hero2.fightPower then
                        return true
                    elseif hero1.fightPower < hero2.fightPower then
                        return false
                    else
                        --判断品质
                        if hero1.quality > hero2.quality then
                            return true
                        else
                            return false
                        end
                    end
                end
            end
        end
    end
    table.sort(heroList, SortHero)
end

function TownHallTaskInfo:IsSelectedHero(heroId)
    return TownHallMgr.view_ctrl:IsSelectedHero(heroId)
end

return TownHallTaskInfo