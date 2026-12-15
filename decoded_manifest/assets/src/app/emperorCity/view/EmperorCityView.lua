local EmperorCityView = class("EmperorCityView")

function EmperorCityView:ctor()
    self.ui = EmperorCityMgr.ui_root
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)

    self.buildings = {}
    self.building_flags = {}
    self.building_pics = {}
    self.touch_building = nil
    self.pay = {payType = {}, payNum = {}}
    --记录当前玩家的头像信息
    self.player_pic = nil
    --用来完成移动的玩家头像
    self.player_move_pic = nil
    self.timer = nil

    --map
    self.map = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_touch")
    self.map:Show()
    self.bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_touch/Image_bg")
    for i = 1, EmperorCityData.TotalBuildingNum do
        local building = wolf.UnitUIMgr:GetUINode(self.bg, "Image_" .. i)
        building:SetAnchorPoint(cc.p(0.5, 0.5))
        local size = building:GetSize()
        building:SetLocalDeltaPos(cc.p(size.x/2, size.y/2))
        table.insert(self.buildings, i, building)
        --building flags
        local buildingFlag = wolf.UnitUIMgr:GetUINode(building, "Panel_building_info")
        table.insert(self.building_flags, i, buildingFlag)
        --building pics 只有一品国王有头像 还有自己
        if i >= 1 and i <= 5 then
            local buildingPic = wolf.UnitUIMgr:GetUINode(building, "Panel_building_pic")
            table.insert(self.building_pics, i, buildingPic)
        end
    end

    --main
    self.main = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main/Panel_main")
    self.main:Show()
    self.layout_lt = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main_lt/")
    self.layout_rt = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main_rt/")
    self.layout_rb = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main_rb/")

    self.jue = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/label_pow")
    self.challenge_time = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/Panel_challenge/Label_time")
    self.challenge_time_color = wolf.FontMgr:GetInstance():GetFTColor("ui_number_special2")
    local addChallengeTime = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/Panel_challenge/PushButton_add")
    addChallengeTime:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, EmperorCityMgr.ShowBuyChallengeTime)
    self.label_grade = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/Panel_level/Label_grade")
    self.label_rank = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/Panel_level/Label_rank")
    local image_coin = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/Panel_sal/Image_coin")
    local label_coin = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/Panel_sal/Image_coin/Label_coin")
    local image_yuanbao = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/Panel_sal/Image_yuanbao")
    local label_yuanbao = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/Panel_sal/Image_yuanbao/Label_yuanbao")
    table.insert(self.pay.payType, 1, image_coin)
    table.insert(self.pay.payNum, 1, label_coin)
    table.insert(self.pay.payType, 2, image_yuanbao)
    table.insert(self.pay.payNum, 2, label_yuanbao)
    local pri = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/PushButton_pri")
    local function PriPress()
        local officialLevel = EmperorCityMgr.self_info.officialLevel
        if 0 == officialLevel then
            officialLevel = EmperorCityData.MaxOfficialLevel
        end
        EmperorCityMgr.ShowPrivilege(officialLevel)
    end
    UIbtn.MakeBtn(pri, "emperor_privilege", PriPress)

    local reportButton = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_report")
    local rankButton = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_rank")
    local shopButton = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_shop")
    local ruleButton = wolf.UnitUIMgr:GetUINode(self.layout_lt, "Panel_info/PushButton_rule")
    local rewardButton = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_reward")
    reportButton:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:ShowReport() end)
    rankButton:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, EmperorCityMgr.ShowRank)
    shopButton:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:ShowShop() end)
    ruleButton:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, EmperorCityMgr.ShowRule)
    rewardButton:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:ShowReward() end)
end

function EmperorCityView:Start()
    
end

function EmperorCityView:Over()
    DownloadMgr.DeleteAllDownload("EmperorCityView")

    if self.timer ~= nil then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end
end

--map
function EmperorCityView:CheckClick(touchType, clickPos)
    if TouchType.Touch_Push == touchType then
        for index, building in ipairs(self.buildings) do
            local rect = {}
            local size = building:GetSize()
            rect.x = building:GetLocalPos().x - size.x/2
            rect.y = building:GetLocalPos().y - size.y/2
            rect.w = size.x
            rect.h = size.y
            if self:ContainsPoint(rect, clickPos) then
                local grade, rank = self:GetGradeRank(index)
                EmperorCityMgr.touch_index = index
                if self.touch_building == nil then
                    self.touch_building = building
                else
                    self.touch_building = nil
                end
                building:RunAction(wolf.DoScaleTo:Create(0.2,0.85))
                return
            end
        end
    elseif TouchType.Touch_Release_Move == touchType then
        if nil ~= self.touch_building then
            self.touch_building:RunAction(wolf.DoScaleTo:Create(0.2,1))
            self.touch_building = nil
        end
    elseif TouchType.Touch_Release == touchType then
        if nil ~= self.touch_building then
            local scaleTo = wolf.DoScaleTo:Create(0.2,1)
            local function Over()
                self.touch_building = nil
            end
            scaleTo:AddEventLua(Evt.Evt_Core_DoAction_Over, Over)
            self.touch_building:RunAction(scaleTo)

            EmperorCityMgr.ShowChallenge()
        end
    end
end

function EmperorCityView:ContainsPoint(rect, point)
    local bRet = false

    if point.x >= rect.x and point.x <= (rect.x + rect.w) and point.y >= rect.y and point.y <= (rect.y + rect.h) then
        bRet = true
    end

    return bRet
end

function EmperorCityView:GetGradeRank(index)
    if 1 == index then
        return 0, 1
    end
    
    local grade = math.ceil((index - 1) / 4)
    local rank = index - (grade - 1) * 4 - 1

    return grade, rank
end

--selfinfo
function EmperorCityView:ShowMainUI()
    self:RefreshSelfInfo()

    --房子信息
    local buildingInfo = EmperorCityMgr.building_info
    for index, buildingFlag in ipairs(self.building_flags) do
        local labelInfo = wolf.UnitUIMgr:GetUINode(buildingFlag, "Label_info")
        labelInfo:SetTextStr(buildingInfo[index]["officialName"])
        local labelNum = wolf.UnitUIMgr:GetUINode(buildingFlag, "Label")
        --local gradeNum = wolf.TranslateMgr:GetInstance():GetText("emperor_grade_num_" .. buildingInfo[index]["officialLevel"])
        local gradeNum = buildingInfo[index]["frontName"]
        labelNum:SetTextStr(gradeNum)
    end
    for index, buildingPic in ipairs(self.building_pics) do
        local picInfo = wolf.UnitUIMgr:GetUINode(buildingPic, "Image_avatar")
        UIicon.SetItem(picInfo, UIicon.RolePicsWithName(buildingInfo[index]), nil)
        DownloadMgr.AddDownloadPic("EmperorCityView", buildingInfo[index].pic, picInfo, index)
        buildingPic:PlayUser(UIAct.user_0)
        local function ActionOver()
            buildingPic:PlayUser(UIAct.user_0)
        end
        buildingPic:AddEventLua(Evt.Evt_Core_UI_Action_Over, ActionOver)
    end
    --自己不在前五名 并且不是平民
    if 0 ~= EmperorCityMgr.self_current_index and EmperorCityMgr.self_current_index > 5 then
        local node = wolf.UnitUIMgr:CreateUITemplate("Panel_building_pic")
        local building = self.buildings[EmperorCityMgr.self_current_index]
        building:AddChild(node)
        local build_text = wolf.UnitUIMgr:GetUINode(building, "Panel_building_info")
        local size = build_text:GetSize()
        local pos = build_text:GetLocalPos()
        node:SetLocalDeltaPos(cc.p((size.x/2 + pos.x) - 42, (size.y/2 + pos.x) + 100))
        local picInfo = wolf.UnitUIMgr:GetUINode(node, "Image_avatar")
        UIicon.SetItem(picInfo, UIicon.RolePicsWithName(EmperorCityMgr.self_info), nil)
        DownloadMgr.AddDownloadPic("EmperorCityView", EmperorCityMgr.self_info.pic, picInfo, 6)
        node:PlayUser(UIAct.user_0)
        local function ActionOver()
            node:PlayUser(UIAct.user_0)
        end
        node:AddEventLua(Evt.Evt_Core_UI_Action_Over, ActionOver)
        self.player_pic = node
    elseif 0 ~= EmperorCityMgr.self_current_index then --自己在一品或者是国王
        self.player_pic = self.building_pics[EmperorCityMgr.self_current_index]
    end

    --将地图移动到自己的头像所在的位置
    local function MoveMap()
        local selfPic = nil
        if 0 ~= EmperorCityMgr.self_current_index then
            selfPic = self.buildings[EmperorCityMgr.self_current_index]
        else --平民移动到九品
            selfPic = self.buildings[EmperorCityData.TotalBuildingNum]
        end
        local pos1 = selfPic:GetWorldPos()
        local pos2 = cc.p(wolf.SystemData:GetScreenW() / 2, wolf.SystemData:GetScreenH() / 2)
        local deltaPos = cc.p(pos2.x - pos1.x, pos2.y - pos1.y)
        deltaPos =  cc.pAdd(self.bg:GetWorldPos(), deltaPos)
        local max_x = 0
        local min_x = - self.bg:GetRect().w * wolf.SystemData:GetScaleMin() + wolf.SystemData:GetScreenW()
        local max_y = 0
        local min_y = - self.bg:GetRect().h * wolf.SystemData:GetScaleMin() + wolf.SystemData:GetScreenH()
        if deltaPos.x > max_x then
            deltaPos.x = max_x
        elseif deltaPos.x < min_x then
            deltaPos.x = min_x
        end
        if deltaPos.y > max_y then
            deltaPos.y = max_y
        elseif deltaPos.y < min_y then
            deltaPos.y = min_y
        end
        self.bg:SetWorldPos(deltaPos)
    end
    MoveMap()

    --之前所在的位置创建一个节点出来 来完成官位上升的动画
    if 0 ~= EmperorCityMgr.self_before_index and EmperorCityMgr.self_before_index > EmperorCityMgr.self_current_index then
        --创建一个新的节点用来完成移动
        local node = wolf.UnitUIMgr:CreateUITemplate("Panel_building_pic")
        --设置节点的属性，和新的品信息相同
        local picInfo = wolf.UnitUIMgr:GetUINode(node, "Image_avatar")
        UIicon.SetItem(picInfo, UIicon.Emperor_ReportHero(EmperorCityMgr.self_info), nil)
        DownloadMgr.AddDownloadPic("EmperorCityView", EmperorCityMgr.self_info.pic, picInfo, 6)
        --通过添加到之前的节点，获得移动的原始位置
        self.buildings[EmperorCityMgr.self_before_index]:AddChild(node)
        local size = self.buildings[EmperorCityMgr.self_before_index]:GetSize()
        node:SetLocalDeltaPos(cc.p(-size.x/2 + 85, -size.y/2 + 100))
        local originPos = node:GetWorldPos()
        --将node重新添加到一个上层节点中，这样层级是最高的，避免了遮挡问题
        local building = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_touch/Image_bg/Image_player_move")
        building:AddChild(node)
        node:SetWorldPos(originPos)
        --隐藏应该节点
        self.player_move_pic = node
        self.player_pic:Hide()
        self.player_move_pic:Show()
        if EmperorCityMgr.self_before_index <= 5 then
            self.building_pics[EmperorCityMgr.self_before_index]:Hide()
        end
        self:PlayUpDownAction(node)
    end

    -- 国王模型
    local king = wolf.UnitUIMgr:GetUINode(self.bg, "img_guowang")
    king:SetImageFileInfo("Data/Art/Action/role/hero_world/" .. buildingInfo[1]["pic"] .. ".action")
    king:SetImageInfo("idle_5")
    local king_name = wolf.UnitUIMgr:GetUINode(king, "Label_info")
    king_name:SetTextStr(buildingInfo[1]["name"])
    local nodeDialog = wolf.UnitUIMgr:GetUINode(king, "fb_dialog")
    nodeDialog:Hide()
    nodeDialog:PlayShow()
    local dialogLabel = wolf.UnitUIMgr:GetUINode(nodeDialog, "dialog")
    dialogLabel:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("emperor_king_speak_" .. math.random(1, 10)))
    local function OnHideOver()
        dialogLabel:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("emperor_king_speak_" .. math.random(1, 10)))
        nodeDialog:PlayShow()
    end
    local function OnShowOver()
        nodeDialog:PlayHide()
    end
    nodeDialog:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
    nodeDialog:AddEventLua(Evt.Evt_Core_UI_Hide_Over, OnHideOver)

    -- 指向下一个要攻打的品
    local selfOfficialLevel = EmperorCityMgr.self_info.officialLevel
    local targetOfficialLevel = EmperorCityData.MaxOfficialLevel
    -- 平民
    if 0 == selfOfficialLevel then
        targetOfficialLevel = EmperorCityData.MaxOfficialLevel
    -- 国王
    elseif EmperorCityData.MinOfficialLevel == selfOfficialLevel then
        targetOfficialLevel = 0
    else
        targetOfficialLevel = selfOfficialLevel - 1
    end
    local flags = self:GetBuildingPicByLevel(targetOfficialLevel)
    local challengeTip1 = wolf.UnitUIMgr:GetUINode(self.bg, "challenge_tip_1")
    local challengeTip2 = wolf.UnitUIMgr:GetUINode(self.bg, "challenge_tip_2")
    challengeTip1:Hide()
    challengeTip2:Hide()
    if targetOfficialLevel <= 3 then --需要显示头像
        for index, buildingPic in ipairs(self.building_pics) do
            local challengeTip = wolf.UnitUIMgr:GetUINode(buildingPic, "avatar_bg")
            if challengeTip ~= nil then
                if EmperorCityMgr.building_info[index].officialLevel == targetOfficialLevel then
                    challengeTip:Show()
                else
                    challengeTip:Hide()
                end
            end
        end
    else
        local challengeTip = {}
        table.insert(challengeTip, challengeTip1)
        table.insert(challengeTip, challengeTip2)
        for index, flag in ipairs(flags) do
            local temTip = challengeTip[index]
            local function TipAction()
                local fm = temTip:GetLocalPos()
                local to = cc.pAdd(fm,cc.p(0,-20))
                local a = wolf.DoMoveTo:Create(0.8, to)
                local b = wolf.DoMoveTo:Create(0.8, fm)
                temTip:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
            end
            local pos = flag:GetWorldPos()
            challengeTip[index]:Show()
            challengeTip[index]:SetWorldPos(cc.p(pos.x + 35, pos.y + 120))
            TipAction()
        end
    end

    -- 最低战力
    local panel_powers = {}
    local power_index = 1
    table.insert(panel_powers, wolf.UnitUIMgr:GetUINode(self.bg, "panel_power_1"))
    table.insert(panel_powers, wolf.UnitUIMgr:GetUINode(self.bg, "panel_power_2"))
    panel_powers[1]:Hide()
    panel_powers[2]:Hide()
    -- for index, info in ipairs(EmperorCityMgr.building_info) do
    --     if info.officialLevel == targetOfficialLevel then
    --         wolf.UnitUIMgr:GetUINode(panel_powers[power_index], "label_pow"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("emperor_min_power") .. Utils.NumberFormat(tostring(info.minFightPower)))
    --         panel_powers[power_index]:Show()

    --         local pos = self.building_flags[index]:GetWorldPos()
    --         panel_powers[power_index]:SetWorldPos(cc.p(pos.x - 25, pos.y - 30))
    --         power_index = power_index + 1
    --     end
    -- end
end

-- 根据officiallevel获得对应的建筑
function EmperorCityView:GetBuildingPicByLevel(officialLevel)
    local flags = {}
    local buildingInfo = EmperorCityMgr.building_info
    for index, info in ipairs(buildingInfo) do
        if info.officialLevel == officialLevel then
            table.insert(flags, self.building_flags[index])
        end
    end
    return flags
end

--图片上线移动的动画
function EmperorCityView:PlayUpDownAction(node)
    --播放动画
    local function ActionOver()
        node:PlayUser(UIAct.user_0)
    end
    node:PlayUser(UIAct.user_0)
    node:AddEventLua(Evt.Evt_Core_UI_Action_Over, ActionOver)
end

--官品上升时候加一个动画
function EmperorCityView:ResetSelfPicPos()
    --官位奖励动画
    local function RewardEffect()
        local first_reward = wolf.UnitUIMgr:GetUINode(self.main, "first_reward")
        local btn_close = wolf.UnitUIMgr:GetUINode(self.main, "first_reward/btn")
        local official_name = string.gsub(Utils.GetString("emperor_reward_first"), "{1}", Utils.GetString("emperor_grade_" .. EmperorCityMgr.self_info.officialLevel))
        wolf.UnitUIMgr:GetUINode(self.main, "first_reward/first_reward"):SetTextStr(official_name)

        UIicon.SetItem(wolf.UnitUIMgr:GetUINode(self.main, "first_reward/common_item"), UIicon.EmperorFristReward(EmperorCityMgr.first_official_reward[1]))

        local function ActionOver()
            first_reward:Hide()
        end

        local function ActionHide()
            btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ActionOver)
        end

        DoAction.RunAction(first_reward, DoActionConfig.Emperorcity_LevelUpReward, nil, {ActionHide, ActionOver})
    end

    --官位提升动画
    local function LevelUpEffect()
        local official_up = wolf.UnitUIMgr:GetUINode(self.main, "official_up")
        local btn_close = wolf.UnitUIMgr:GetUINode(self.main, "official_up/btn")
        local official_up_label = wolf.UnitUIMgr:GetUINode(self.main, "official_up/label_lv")
        local str_official_level = string.gsub(Utils.GetString("emperor_grade_words_2"), "{1}", Utils.GetString("emperor_bt_grade_" .. EmperorCityMgr.self_info.officialLevel))
        official_up_label:SetTextStr(str_official_level)
        official_up_label:Hide()
        official_up_label:PlayShow()

        local function ActionOver()
            official_up:Hide()

            if nil ~= EmperorCityMgr.first_official_reward then
                RewardEffect()
                EmperorCityMgr.first_official_reward = nil
            end
        end

        local function ActionHide()
            btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ActionOver)
        end

        DoAction.RunAction(official_up, DoActionConfig.Emperorcity_LevelUp, nil, {ActionHide})
    end
    
    --官位必须是上升
    if 0 ~= EmperorCityMgr.self_before_index and EmperorCityMgr.self_before_index > EmperorCityMgr.self_current_index then
        local function UpDownActonOver()
            --创建移动的动作
            local originPos = self.player_move_pic:GetWorldPos()
            local desPos = self.player_pic:GetWorldPos()
            local distance = cc.pGetDistance(originPos, desPos)
            local offsetPos = cc.pSub(desPos , originPos)
            local moveAction = wolf.DoMoveBy:Create(distance / EmperorCityData.AvatarSpeed, cc.p(offsetPos.x / wolf.SystemData:GetScaleMin(), offsetPos.y / wolf.SystemData:GetScaleMin()))
            self.player_move_pic:RunAction(moveAction)
            wolf.UnitUIMgr:GetUINode(self.player_move_pic, "effect_tuowei"):Show()
            local function ActionOver()
                wolf.UnitUIMgr:GetUINode(self.player_move_pic, "effect_tuowei"):Hide()
                wolf.UnitUIMgr:GetUINode(self.player_move_pic, "effect_frame"):Show()
                local function DelayTime()
                    wolf.UnitUIMgr:GetUINode(self.player_move_pic, "effect_frame"):Hide()
                    self.player_move_pic:Hide()
                    self.player_pic:Show()
                    self:PlayUpDownAction(self.player_pic)
                    if EmperorCityMgr.self_before_index <= 5 then
                        self.building_pics[EmperorCityMgr.self_before_index]:Show()
                        self:PlayUpDownAction(self.building_pics[EmperorCityMgr.self_before_index])
                    end
                    self.timer = nil
                end
                self.timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.5, true)
                LevelUpEffect()
            end
            moveAction:AddEventLua(Evt.Evt_Core_DoAction_Over, ActionOver)
        end
        self.player_move_pic:AddEventLua(Evt.Evt_Core_UI_Action_Over, UpDownActonOver)
    end

    if 0 == EmperorCityMgr.self_before_index and EmperorCityData.TotalBuildingNum == EmperorCityMgr.self_current_index then
        LevelUpEffect()
    end
end

function EmperorCityView:RefreshSelfInfo()
    --个人信息面板
    local selfInfo = EmperorCityMgr.self_info
    local jueName = wolf.TranslateMgr:GetInstance():GetText("emperor_fight_num") .. Utils.NumberFormat(selfInfo.fightPower)
    self.jue:SetTextStr(jueName)
    self.challenge_time:SetTextStr(selfInfo.times .. "/" .. selfInfo.maxTimes)
    --设置字体颜色
    if 0 == selfInfo.times then 
        self.challenge_time:SetTextColor(self.challenge_time_color)
    else
    self.challenge_time_color = self.challenge_time:GetLocalColor()
        self.challenge_time:SetTextColor(cc.c4b(255, 255, 255, 255))
    end
    --local gradeName = wolf.TranslateMgr:GetInstance():GetText("emperor_grade_" .. selfInfo.officialLevel)
    local gradeName = wolf.TranslateMgr:GetInstance():GetText("emperor_grade_left")
    gradeName = gradeName .. selfInfo.frontName
    gradeName = gradeName .. wolf.TranslateMgr:GetInstance():GetText("emperor_grade_right")
    self.label_grade:SetTextStr(gradeName)
    self.label_rank:SetTextStr(selfInfo.officialName)
    for index, data in ipairs(selfInfo.pay) do
        UIicon.SetIcon(self.pay.payType[index], data.type)
        self.pay.payNum[index]:SetTextStr(data.num)
    end

    --商店有奖励时候的显示
    local haveNew = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_shop/new")
    if true == RedPointMgr.GetStoreState(RedPointType.HuangChengOneShangDian) then
        haveNew:Show()
    else
        haveNew:Hide()
    end

    haveNew = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_report/new")
    if true == RedPointMgr.GetFuncState(RedPointType.HuangChengZhanBao) then
        haveNew:Show()
    else
        haveNew:Hide()
    end

    haveNew = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_reward/new")
    if true == RedPointMgr.GetFuncState(RedPointType.HuangChengJiangLi) then
        haveNew:Show()
    else
        haveNew:Hide()
    end

    -- 始终显示国王和一品的信息 选择前5个
    local buildingInfo = EmperorCityMgr.building_info
    for index, tempInfo in ipairs(buildingInfo) do
        if index > 5 then break end
        local officialName = tempInfo.frontName .. "    "
        local name = tempInfo.name
        if index == 1 then
            officialName = Utils.GenerateHtmlStr({officialName, "new_zhandou_3", 24})
            name = Utils.GenerateHtmlStr({name, "new_zhandou_3", 24})
        else
            officialName = Utils.GenerateHtmlStr({officialName, "new_zhandou_3", 22})
            name = Utils.GenerateHtmlStr({name, "new_common", 22})
        end
        local richText = wolf.UnitUIMgr:GetUINode(self.layout_rt, "panel_king/info_" .. index)
        richText:SetTextStr(officialName .. name)
    end
end

function EmperorCityView:ShowReport()
    EmperorCityMgr.ShowReport()
    
    local haveNew = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_report/new")
    haveNew:Hide()
end

function EmperorCityView:ShowShop()
    local args = {StoreMgr.GetAllStoreType().imperialDisposableStore, function() self:HideShop() end}
    PageMgr.OpenMgr("StoreMgr", Common.Pack(args))
end

function EmperorCityView:HideShop()
    UITitle.SetTitle("EmperorCityMgr", "emperor_city_new.layout", 0, "title_huangcheng")

    local haveNew = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_shop/new")
    if true == RedPointMgr.GetStoreState(RedPointType.HuangChengOneShangDian) then
        haveNew:Show()
    else
        haveNew:Hide()
    end
end

function EmperorCityView:ShowReward()
    local args = {function() self:HideReward() end}
    PageMgr.OpenMgr("EmperorRewardMgr", Common.Pack(args))
end

function EmperorCityView:HideReward()
    UITitle.SetTitle("EmperorCityMgr", "emperor_city_new.layout", 0, "title_huangcheng")

    local haveNew = wolf.UnitUIMgr:GetUINode(self.layout_rb, "Panel_bt/PushButton_reward/new")
    if true == RedPointMgr.GetFuncState(RedPointType.HuangChengJiangLi) then
        haveNew:Show()
    else
        haveNew:Hide()
    end
end

return EmperorCityView