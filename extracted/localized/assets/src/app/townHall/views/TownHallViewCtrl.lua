--管理view的公用信息
local TownHallViewCtrl = class("TownHallViewCtrl")

function TownHallViewCtrl:ctor()
    self.selected_hero = {}
    self.cd_item = {}
end

function TownHallViewCtrl:Start()

end

function TownHallViewCtrl:Over()

end

--公共用到的
function TownHallViewCtrl:GetSelectedHero()
    return self.selected_hero
end

function TownHallViewCtrl:ResetSelectedHero()
    self.selected_hero = {}
end

--判断该英雄是否被选中
function TownHallViewCtrl:IsSelectedHero(heroId)
    for _, hero in ipairs(TownHallMgr.view_ctrl.selected_hero) do
        if hero.heroId == heroId then
            return true
        end
    end
    return false
end

function TownHallViewCtrl:SetCdItem(key, cd)
    self.cd_item[key] = cd
end

function TownHallViewCtrl:GetCdTime(ngaId)
    for id, cd in pairs(self.cd_item) do
        if tostring(id) == tostring(ngaId) then
            return cd:GetMaxNum()*cd:GetPercentage()
        end
    end
end

function TownHallViewCtrl:GetHeroIds()
    local heroIds = {}
    for _,hero in ipairs(self.selected_hero) do
        table.insert(heroIds, hero.heroId)
    end

    return heroIds
end

function TownHallViewCtrl:RefreshAddtionalConditionItem(ui, targets)
    for i = 1, 2 do
        local target = wolf.UnitUIMgr:GetUINode(ui, "extra_reward_" .. i)
        local complete = targets[i].complete

        if true == complete then
            wolf.UnitUIMgr:GetUINode(target, "reach"):Show()
            wolf.UnitUIMgr:GetUINode(target, "bg"):Show()
            if wolf.UnitUIMgr:GetUINode(target, "CC_state") ~= nil then
                wolf.UnitUIMgr:GetUINode(target, "CC_state"):SetIndex(1)
            end
        else
            wolf.UnitUIMgr:GetUINode(target, "reach"):Hide()
            wolf.UnitUIMgr:GetUINode(target, "bg"):Hide()
            if wolf.UnitUIMgr:GetUINode(target, "CC_state") ~= nil then
                wolf.UnitUIMgr:GetUINode(target, "CC_state"):SetIndex(0)
            end
        end

        local str = targets[i].name
        local richText_condition = wolf.UnitUIMgr:GetUINode(target, "condition")
        richText_condition:SetTextStr(str)
        
        local str_2 = targets[i].process .. "/" .. targets[i].needVal
        local richText_condition_num = wolf.UnitUIMgr:GetUINode(target, "condition_num")
        richText_condition_num:SetTextStr(str_2)

        --奖励
        for i = 1, 2 do
            local rewardItem = wolf.UnitUIMgr:GetUINode(target, "reward_" .. i)
            rewardItem:Hide()
        end
        for index, rewardInfo in ipairs(targets[i].rewards) do
            local rewardItem = wolf.UnitUIMgr:GetUINode(target, "reward_" .. index)
            rewardItem:Show()

            if true == complete then
                rewardItem:UIActive()
            else
                rewardItem:UIForbid()
            end

            UIicon.SetItem(rewardItem, UIicon.TownHall_Reward(rewardInfo), nil)

            if 2 == index then break end --ui上的奖励最多俩个
        end
    end
end

function TownHallViewCtrl:RefreshTaskItem(ui, taskItem, no_action)
    local quality = taskItem.quality

    if no_action == nil then
        UIHelper.RunImageDB2(wolf.UnitUIMgr:GetUINode(ui, "panel_animate/img_animate1"), function()
            if quality < 4 then
                self:RefreshTaskItem(ui, taskItem, true)
            else
                self:RefreshTaskItem(ui, taskItem, false)
            end
        end)
    else
        if not no_action then
            UIHelper.RunImageDB2(wolf.UnitUIMgr:GetUINode(ui, "panel_animate/img_animate2"),  function()
                self:RefreshTaskItem(ui, taskItem, true)
            end)
        else
            -- 任务品质
            wolf.UnitUIMgr:GetUINode(ui, "quality"):SetIndex(quality - 1)

            -- 图片框
            local picKuange = wolf.UnitUIMgr:GetUINode(ui, "pic_kuang")
            picKuange:SetIndex(self:GetQualityKuangImage(quality))

            local bg = wolf.UnitUIMgr:GetUINode(ui, "pic")
            bg:SetImageInfo(taskItem.pic)

            --title
            local text  = string.format("<FONT template=new_common_24>%s</FONT><FONT template=new_common2_24>%s</FONT>", self:GetTypeName(tonumber(taskItem.type)), taskItem.taskName)
            local title = wolf.UnitUIMgr:GetUINode(ui, "title")
            title:SetTextStr(text)
        end
    end
end

function TownHallViewCtrl:RefreshTaskItemReward(ui, taskItem)
    local quality = taskItem.quality

    --奖励
    local chestImage = wolf.UnitUIMgr:GetUINode(ui, "container_chest")
    chestImage:SetIndex(self:GetQualityChestImage(quality))
    --功绩
    wolf.UnitUIMgr:GetUINode(ui, "town_hall_rl_1/num"):SetTextStr(taskItem.rewards[1].num)
    wolf.UnitUIMgr:GetUINode(ui, "town_hall_rl_2/num"):SetTextStr(taskItem.rewards[2].num)
    --宝箱
    UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "town_hall_r1"), UIicon.TownHall_Reward(taskItem.rewards[1]))
    UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "town_hall_r2"), UIicon.TownHall_Reward(taskItem.rewards[2]))
end

function TownHallViewCtrl:GetQualityTemplateName(quality)
    if TownHallMgr.TaskQuality.White == quality then
        return "ui_white"
    elseif TownHallMgr.TaskQuality.Green == quality then
        return "ui_green"
    elseif TownHallMgr.TaskQuality.Blue == quality then
        return "ui_blue"
    elseif TownHallMgr.TaskQuality.Purple == quality then
        return "ui_purple"
    elseif TownHallMgr.TaskQuality.Orange == quality then
        return "ui_orange"
    end
end

function TownHallViewCtrl:GetQualityName(quality)
    if TownHallMgr.TaskQuality.White == quality then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_quality_1")
    elseif TownHallMgr.TaskQuality.Green == quality then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_quality_2")
    elseif TownHallMgr.TaskQuality.Blue == quality then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_quality_3")
    elseif TownHallMgr.TaskQuality.Purple == quality then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_quality_4")
    elseif TownHallMgr.TaskQuality.Orange == quality then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_quality_5")
    end
end

function TownHallViewCtrl:GetQualityImage(quality)
    if TownHallMgr.TaskQuality.White == quality then
        return "yizheng_renwu_title_bg6"
    elseif TownHallMgr.TaskQuality.Green == quality then
        return "yizheng_renwu_title_bg4"
    elseif TownHallMgr.TaskQuality.Blue == quality then
        return "yizheng_renwu_title_bg3"
    elseif TownHallMgr.TaskQuality.Purple == quality then
        return "yizheng_renwu_title_bg1"
    elseif TownHallMgr.TaskQuality.Orange == quality then
        return "yizheng_renwu_title_bg2"
    end
end

function TownHallViewCtrl:GetQualityKuangImage(quality)
    if TownHallMgr.TaskQuality.White == quality then
        return 0
    elseif TownHallMgr.TaskQuality.Green == quality then
        return 0
    elseif TownHallMgr.TaskQuality.Blue == quality then
        return 1
    elseif TownHallMgr.TaskQuality.Purple == quality then
        return 1
    elseif TownHallMgr.TaskQuality.Orange == quality then
        return 2
    end
end

function TownHallViewCtrl:GetQualityChestImage(quality)
    if TownHallMgr.TaskQuality.White == quality then
        return 0
    elseif TownHallMgr.TaskQuality.Green == quality then
        return 1
    elseif TownHallMgr.TaskQuality.Blue == quality then
        return 2
    elseif TownHallMgr.TaskQuality.Purple == quality then
        return 3
    elseif TownHallMgr.TaskQuality.Orange == quality then
        return 4
    end
end

function TownHallViewCtrl:GetTypeName(type)
    if TownHallMgr.TaskType.JiMou == type then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_type_4")
    elseif TownHallMgr.TaskType.JunBei == type then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_type_3")
    elseif TownHallMgr.TaskType.NeiZheng == type then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_type_2")
    elseif TownHallMgr.TaskType.ChuZheng == type then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_type_5")
    elseif TownHallMgr.TaskType.ZhanYi == type then
        return wolf.TranslateMgr:GetInstance():GetText("town_hall_type_1")
    end
end

return TownHallViewCtrl
