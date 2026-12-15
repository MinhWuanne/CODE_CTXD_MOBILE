local YunYouShenZhouView = class("YunYouShenZhouView")

function YunYouShenZhouView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/activity_yysz.layout")
    self.layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")

    self.panel_enter = wolf.UnitUIMgr:GetUINode(self.layout, "panel_enter")
    self.panel_random = wolf.UnitUIMgr:GetUINode(self.layout, "panel_random_dice")
    self.panel_appoint = wolf.UnitUIMgr:GetUINode(self.layout, "panel_appoint_dice")
    self.panel_reset_tips = wolf.UnitUIMgr:GetUINode(self.layout, "panel_reset_tips")

    self.ladders_arr = {}
    self.img_hero = nil
    self.hero_runing = false
    self.cur_floor_idx = 0          --当前进行中的层
    self.selected_floor_idx = 1     --选中的层
    self.unlock_floor_index = 0
    self.cur_hero_idx = 0
    self.floor_reward_list = {}

    self.box_floor = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_left/box")
    self.box_floor:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:UpdateFloorBoxItem(event)
    end)

    self.box_times = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_bottom/box")
    self.box_times:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:UpdateTimesBoxItem(event)
    end)

    self.btn_random = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_right/panel_dice/img_random/btn")
    self.btn_random:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        if self.hero_runing or self.cur_hero_idx == #self.ladders_arr then
            return
        end
        YunYouShenZhouMgr.ShowRandomDiceView()
    end)

    self.btn_appoint = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_right/panel_dice/img_appoint/btn")
    self.btn_appoint:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        if self.hero_runing or self.cur_hero_idx == #self.ladders_arr  then
            return
        end
        YunYouShenZhouMgr.ShowAppointDiceView()
    end)

    self.img_hero = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_ladder/img_hero")
    self.img_hero:SetAnchorPoint(cc.p(0.5, 0.5))

    local btn_reset = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_right/panel_reset/btn_reset")
    btn_reset:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        if self.hero_runing then
            return
        end

        PageMgr.OpenView("src.app.common.view.UIDialogNew", Common.Pack(self.panel_reset_tips, "message_box_title", true, true),{DialogType.tishi})
        PageMgr.GetCurPage():SetBtn(nil, function ( ... )
            PageMgr.CloseView()
            YunYouShenZhouMgr.ResetData()
        end)
    end)

    local btn_buy_reset = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_right/panel_reset/panel_num/buy")
    btn_buy_reset:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        local data = UIicon.SacrificeRwdData(self.enter_datas.resetCoin)
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, data))
    end)
end

function YunYouShenZhouView:Over()
    self:ClearTimer()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end


function YunYouShenZhouView:ClearTimer()
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
end

function YunYouShenZhouView:ResetData()
    self.cur_hero_idx = 0
    self.floor_reward_list = {}
end

function YunYouShenZhouView:ShowEnterView(data, type)
    --1. 初始化 2. 掷骰子角色移动 3. 领取宝箱 nil. 其他
    self.panel_enter:Show()
    self.enter_datas = data
    table.sort(self.enter_datas.useDiceRewardList,function(a,b) return a.id<b.id end )
    table.sort(self.enter_datas.mapInfo,function(a,b) return a.floor<b.floor end )

    if type == 1 then
        self.img_hero:SetImageFileInfo(string.format("Data/Art/Action/role/hero/%s.action", self.enter_datas.modelHeroName))
    end

    if self.cur_hero_idx == 0 or self.cur_hero_idx == 25 then
        for i=1,#self.enter_datas.mapInfo do
            local data = self.enter_datas.mapInfo[i]
            if data.state == RewardsState.available then
                self.cur_floor_idx = i
                self.cur_hero_idx = data.currPosition
                break
            end
        end
        if self.cur_floor_idx == 0 then
            self.cur_floor_idx = #self.enter_datas.mapInfo
            self.cur_hero_idx = 25
        end
        self.selected_floor_idx = self.cur_floor_idx
    end

    self.box_times:SetItemNum(#self.enter_datas.useDiceRewardList)
    if type ~= 2 and  type ~= 3 then
        self:ShowCurSelectFloor()

        self:ClearTimer()
        local label_time = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_bottom/label_time")
        self.timer = Utils.SetTextTimerUI( label_time, self.enter_datas.leftMilliseconds,function ()
            PageMgr.CloseMgr()
        end , nil,"recycle_rein_time")
    end
    local label_reset = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_right/panel_reset/panel_num/num")
    label_reset:SetTextStr(self.enter_datas.resetCoin.num)

    self:ShowDiceInfo(dice_data)
end

function YunYouShenZhouView:ShowDiceInfo(dice_data)
    local label_used_times = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_bottom/label_used_times")
    label_used_times:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("yysz_used_dice_times"), self.enter_datas.useTimes))

    local panel_dice = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_right/panel_dice")
    local label_random_num = wolf.UnitUIMgr:GetUINode(panel_dice, "img_random/label_num")
    label_random_num:SetTextStr(self.enter_datas.randomDice.num)

    local label_appoint_num = wolf.UnitUIMgr:GetUINode(panel_dice, "img_appoint/label_num")
    label_appoint_num:SetTextStr(self.enter_datas.controlDice.num)
end

function YunYouShenZhouView:ShowCurSelectFloor(select)
    local offset = self.box_floor:GetCurScroll()
    self.box_floor:SetItemNum(#self.enter_datas.mapInfo)

    if not select then
        local cellH = 170
        offset = self.selected_floor_idx * cellH - self.box_floor:GetSize().y / 2 - cellH / 2
        if offset < 0 then
            offset = 0
        elseif offset > #self.enter_datas.mapInfo * cellH - self.box_floor:GetSize().y then
            offset = #self.enter_datas.mapInfo * cellH - self.box_floor:GetSize().y
        end
    end
    self.box_floor:SetCurScroll(offset)
    self:ShowLaddersInfo()

    local matte_unlock = wolf.UnitUIMgr:GetUINode(self.panel_enter, "matte_unlock")
    matte_unlock:Hide()
    self.img_hero:Hide()

    if self.selected_floor_idx == self.cur_floor_idx then
        self:ChangeHeroAction()
        self.img_hero:Show()
    elseif self.selected_floor_idx > self.cur_floor_idx then
        matte_unlock:Show()
    end

    local floor_data = self.enter_datas.mapInfo[self.selected_floor_idx]
    local label_floor_desc = wolf.UnitUIMgr:GetUINode(self.panel_enter, "label_floor_desc")
    label_floor_desc:Hide()
    self.btn_random:SetUIState(true)
    self.btn_appoint:SetUIState(true)
    if floor_data.state == 2 then
        self.btn_random:SetUIState(false)
        self.btn_appoint:SetUIState(false)

        label_floor_desc:Show()
        if self.enter_datas.mapInfo[#self.enter_datas.mapInfo].state == 2 then
            label_floor_desc:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("yysz_all_floor_passed"))
        else
            label_floor_desc:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("yysz_floor_passed"))
        end
    end
end

function YunYouShenZhouView:ShowLaddersInfo()
    if #self.ladders_arr == 0 then
        for i=1,25 do
            local ladder = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_ladder/ladder"..i)
            table.insert(self.ladders_arr, ladder)
        end
    end

    local datas = self.enter_datas.mapInfo[self.selected_floor_idx].rewardList
    local function isExistReward(index)
        for _, v in ipairs(datas) do
            if v.rewardPosition == index then
                return v
            end
        end
        return nil
    end

    for i=1,#self.ladders_arr do
        local img_ladder = wolf.UnitUIMgr:GetUINode(self.ladders_arr[i], "img_ladder")
        img_ladder:SetImageInfo("yysz_ladder_"..self.selected_floor_idx)

        local img_cur = wolf.UnitUIMgr:GetUINode(self.ladders_arr[i], "img_cur")
        img_cur:Hide()

        local btn_box = wolf.UnitUIMgr:GetUINode(self.ladders_arr[i], "btn_box")
        local box_data = isExistReward(i)
        if nil ~= box_data then
            if nil == self.floor_reward_list[self.selected_floor_idx] then
                self.floor_reward_list[self.selected_floor_idx] = {}
            end
            self.floor_reward_list[self.selected_floor_idx][i] = box_data

            btn_box:Show()
            local img_box = wolf.UnitUIMgr:GetUINode(btn_box, "img_box")
            if box_data.state == RewardsState.unavailable then
                img_box:SetImageInfo(box_data.pic)
            else
                img_box:SetImageInfo(box_data.picOpen)
            end

            btn_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
                PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", 
                    Common.Pack(box_data.rewards, box_data.state, "mission_reward_chest", "", DialogSign.none, nil))
            end)
        else
            btn_box:Hide()
        end
    end
end

function YunYouShenZhouView:ChangeHeroAction()
    if self.cur_hero_idx == 0 then
        return
    end

    self.img_hero:SetLocalScale(cc.p(1, 1))
    local pos = self:GetLadderPos(self.cur_hero_idx)
    local next_pos = nil
    if self.cur_hero_idx == #self.ladders_arr then
        next_pos = pos
    else
        next_pos = self:GetLadderPos(self.cur_hero_idx + 1)
    end
    if pos.y >= next_pos.y then
        if self.hero_runing then
            self.img_hero:SetImageInfo("run_5")
        else
            self.img_hero:SetImageInfo("idle_5")
        end
        if pos.x <= next_pos.x and pos.y >= next_pos.y then
            self.img_hero:SetLocalScale(cc.p(-1, 1))
        end
    else
        if self.hero_runing then
            self.img_hero:SetImageInfo("run_1")
        else
            self.img_hero:SetImageInfo("idle_1")
        end
        if pos.y < next_pos.y and pos.x > next_pos.x then
            self.img_hero:SetLocalScale(cc.p(-1, 1))
        end
    end
    self.img_hero:SetLocalPos(pos)

    local img_cur = wolf.UnitUIMgr:GetUINode(self.ladders_arr[self.cur_hero_idx], "img_cur")
    img_cur:Show()

    if self.cur_hero_idx > 1 then
        local img_last = wolf.UnitUIMgr:GetUINode(self.ladders_arr[self.cur_hero_idx - 1], "img_cur")
        img_last:Hide()
    end
end

function YunYouShenZhouView:ShowHeroRunAction(data)
    if self.hero_runing or self.cur_hero_idx == #self.ladders_arr  then
        return
    end
    self.hero_runing = true

    local dice_num = data.diceValue
    if self.cur_hero_idx + dice_num > #self.ladders_arr then
        dice_num = #self.ladders_arr - self.cur_hero_idx
    end
    local cur_action_idx = 1
    local action_arr = {}
    local function ActionCallBack(idx)
        self.cur_hero_idx = self.cur_hero_idx + 1
        cur_action_idx = cur_action_idx + 1

        if cur_action_idx <= #action_arr then
            self:ChangeHeroAction()
            self.img_hero:RunAction(action_arr[cur_action_idx])
        elseif cur_action_idx > #action_arr then
            self.hero_runing = false
            self:ShowCurSelectFloor()
            self:ChangeHeroAction()
            self:GetFloorMoveReward()
            if self.cur_hero_idx == #self.ladders_arr and self.cur_floor_idx < #self.enter_datas.mapInfo then
                self.unlock_floor_index = self.cur_floor_idx + 1
                MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("yysz_unlock_next_floor_tips"), self.unlock_floor_index))
                YunYouShenZhouMgr.LoadViewInfo()
            end
        end
    end
    for i=self.cur_hero_idx, self.cur_hero_idx + dice_num - 1 do
        local move = wolf.DoMoveTo:Create(0.8, self:GetLadderPos(i + 1))
        local callback = wolf.DoCallFunc:Create(ActionCallBack)
        local action = wolf.DoSequence:Create(move, callback)
        table.insert(action_arr, action)
    end

    self:ChangeHeroAction()
    self.img_hero:RunAction(action_arr[cur_action_idx])
end

function YunYouShenZhouView:GetFloorMoveReward()
    local reward_data = self.floor_reward_list[self.selected_floor_idx][self.cur_hero_idx]
    if nil ~= reward_data then
        Utils.ShowRewards(reward_data.rewards, function ( ... )
            YunYouShenZhouMgr.LoadViewInfo()
        end)
    end
end

function YunYouShenZhouView:GetLadderPos(idx)
    local ladder = self.ladders_arr[idx]
    local x = ladder:GetLocalPos().x + ladder:GetSize().x / 2
    local y = ladder:GetLocalPos().y + ladder:GetSize().x / 2
    return cc.p(x, y)
end

function YunYouShenZhouView:UpdateFloorBoxItem( evt )
    local objectData = evt:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()
    local data = self.enter_datas.mapInfo[index]
    
    local lock = false
    if data.state == RewardsState.unavailable then
        lock = true
    end

    local btn_box =  wolf.UnitUIMgr:GetUINode(item, "panel_box/img_box_bg/btn_box")
    btn_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        if self.hero_runing then
            return
        end
        self.selected_floor_idx = index
        self:ShowCurSelectFloor(true)
    end)

    local img_box = wolf.UnitUIMgr:GetUINode(btn_box, "img_box")
    img_box:SetImageInfo("yysz_box_"..index)
    img_box:SetUIState(not lock)

    local img_floor_bg = wolf.UnitUIMgr:GetUINode(item, "img_floor_bg")
    img_floor_bg:SetVisible(not lock)
    local label_floor = wolf.UnitUIMgr:GetUINode(img_floor_bg, "label_floor")
    label_floor:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("yysz_floors"), index))

    local label_unlocked = wolf.UnitUIMgr:GetUINode(item, "label_unlocked")
    label_unlocked:SetVisible(lock)
    
    local img_cur = wolf.UnitUIMgr:GetUINode(item, "panel_box/img_box_bg/img_box_selected")
    if index == self.selected_floor_idx then
        img_cur:Show()
    else
        img_cur:Hide()
    end

    local img_open_effect = wolf.UnitUIMgr:GetUINode(item, "img_open_effect")
    if self.unlock_floor_index > 0 and index == self.unlock_floor_index then
        self.unlock_floor_index = 0
        img_open_effect:Show()

        Utils.Delay(function ( ... )
            img_open_effect:Hide()
        end, 1.0)
    else
        img_open_effect:Hide()
    end
end

function YunYouShenZhouView:UpdateTimesBoxItem( evt )
    local objectData = evt:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()
    local data = self.enter_datas.useDiceRewardList[index]

    local render_order = self.box_times:GetItemNum() - index
    item:SetCreateRenderLayer(true)
    item:SetRenderLayer(render_order)

    local img_bar_bg1 = wolf.UnitUIMgr:GetUINode(item, "img_bar_bg1")
    local img_bar_bg2 = wolf.UnitUIMgr:GetUINode(item, "img_bar_bg2")
    local bar = nil
    if index == 1 then
        img_bar_bg1:Show()
        bar = wolf.UnitUIMgr:GetUINode(img_bar_bg1, "bar")
    else
        img_bar_bg2:Show()
        bar = wolf.UnitUIMgr:GetUINode(img_bar_bg2, "bar")
    end

    local before_value = 0
    if index > 1 then
        before_value = self.enter_datas.useDiceRewardList[index - 1].requireCount 
    end
    local next_value = data.requireCount
    local delta_value = next_value - before_value
    local current_delta_value = self.enter_datas.useTimes - before_value
    if current_delta_value < 0 then current_delta_value = 0 end
    bar:SetMaxNum(delta_value)
    bar:SetCurNum(current_delta_value)

    local panel_box = wolf.UnitUIMgr:GetUINode(item, "panel_box")
    local label_num = wolf.UnitUIMgr:GetUINode(panel_box, "label_num")
    label_num:SetTextStr(data.requireCount)


    if data.state == RewardsState.available then
        panel_box:PlayUser(UIAct.user_0)
        panel_box:AddEventLua(Evt.Evt_Core_UI_Action_Over, function ( ... )
            panel_box:PlayUser(UIAct.user_0)
        end)
    else
        panel_box:AddEventLua(Evt.Evt_Core_UI_Action_Over, function ( ... )
        end)
        panel_box:BreakPlay()
    end

    wolf.UnitUIMgr:GetUINode(item, "panel_box/btn_box"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        if data.state == RewardsState.available then
            YunYouShenZhouMgr.GetUseDiceTimesBoxReward(data.id)
        else
            local list = {}
            for _, v in pairs(data.rewards) do
                table.insert(list, UIicon.SacrificeRwdData(v))
            end
            local tips = string.format(wolf.TranslateMgr:GetInstance():GetText("yysz_used_dice_times_reward_tips"), data.requireCount)
            PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(list, data.state, "mission_reward_chest", tips, DialogSign.none, nil))
        end
    end)
end

return YunYouShenZhouView