local TurnActView = class("TurnActView")

function TurnActView:ctor(owner)
    self.owner = owner

    self.MAX_RULE_CNT = 4
    self.TURN_ROTATE = {5, 45, 90, 135, 180, 225, 275, 320} -- 没个奖励的角度
    self.TURN_ROUND = 5 -- 5圈
    self.TURN_TIME = 2.4
    self.lotteryState = {COMPLETE = 2, REACH = 1, UNREACH = 0,}
    self.DRAWLOTTERYFINISH = true
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/turn_activity.layout")
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_turn")

    self.img_arrow      = wolf.UnitUIMgr:GetUINode(self.ui, "img_arrow")
    self.lbl_dia        = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_dia")
    self.lbl_join       = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_join")
    self.turn_rewards   = wolf.UnitUIMgr:GetUINode(self.ui, "turn_rewards")
    self.panel_rewards  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rewards")
    self.panel_time     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_time")
    self.lbl_time_dis   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_time/lbl_time_dis")

    self.lbl_day        = wolf.UnitUIMgr:GetUINode(self.panel_time, "lbl_day")
    self.prog_time      = wolf.UnitUIMgr:GetUINode(self.panel_time, "prog_time")

    self.btn_click = wolf.UnitUIMgr:GetUINode(self.ui, "btn_click")
    self.btn_rule = wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule")
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local first, second = self:GetRule()
        PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
    end)
    self.btn_click:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if self.DRAWLOTTERYFINISH then
            self:DrawLottery()
        end
    end)

    local btn_mult_trun = wolf.UnitUIMgr:GetUINode(self.ui, "btn_mult_trun")
    UIbtn.MakeBtn(btn_mult_trun, "activity_turn_recharge_info_18", function() 
            if self.DRAWLOTTERYFINISH then
                local times = math.min( self.baseInfo.dayMax - self.baseInfo.dayTimes ,10)
                times = math.max(1,times)
                self:DrawLottery(times)
            end
        end)
    --
    self.ui:Hide()
end

function TurnActView:Start()
    self:UpdateUI()
    ActivityMgr.SetTime(-1)

    self.ui:Show()
end

function TurnActView:Over()
    self.ui:Hide()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function TurnActView:UpdateUI()
    self.baseInfo = self.owner:GetBaseInfo()
    self.rewardList = self.owner:GetRewardList()
    self.prizeList = self.owner:GetPrizeList()
    --
    self.lbl_dia:SetTextStr(self.baseInfo.needDiamonds)
    -- wolf.UnitUIMgr:GetUINode(self.ui, "lbl_join"):SetTextStr(self.baseInfo.prompt)
    wolf.UnitUIMgr:GetUINode(self.ui, "lbl_cnt"):SetTextStr(string.format(Utils.GetString("activity_turn_recharge_info_2"), self.baseInfo.hasTimes))
    wolf.UnitUIMgr:GetUINode(self.ui, "lbl_total"):SetTextStr(string.format(Utils.GetString("activity_turn_recharge_info_15"), self.baseInfo.totalTimes..'/'..self.baseInfo.totalMax))
    local rich_turn = wolf.UnitUIMgr:GetUINode(self.ui, "rich_turn")
    if self.baseInfo.totalTimes >= self.baseInfo.totalMax then
        rich_turn:SetTextStr(Utils.GenerateHtmlStr({"activity_turn_recharge_info_8", "new_common2_24"}))
    else
        if self.baseInfo.dayMax*self.baseInfo.needDiamonds <= self.baseInfo.paidDiamonds then
            rich_turn:SetTextStr(Utils.GenerateHtmlStr({"activity_turn_recharge_info_14", "new_common2_24"}))
        else
            local need_dia = math.ceil((self.baseInfo.needDiamonds-self.baseInfo.paidDiamonds)%self.baseInfo.needDiamonds)
            if need_dia == 0 then need_dia = self.baseInfo.needDiamonds end
            rich_turn:SetTextStr(Utils.GenerateOtherHtmlStr(
                string.format(Utils.GetString("activity_turn_recharge_info_1"), need_dia), 
                {temp = "new_common2_24", size = 24},
                {temp = "new_common_24", size = 24},
                {temp = "new_common2_24", size = 24}
            ))
        end
    end

    self:UpdateTime()
    self:UpdateTurnRewards()
    self:UpdateLotteryRewards()
    self:UpdateTurnTimes()
end

-- 参与抽奖次数
function TurnActView:UpdateTurnTimes()
    wolf.UnitUIMgr:GetUINode(self.ui, "lbl_join"):SetTextStr(string.format(Utils.GetString("activity_turn_recharge_info_3"), self.baseInfo.prompt, self.baseInfo.dayTimes.."/"..self.baseInfo.dayMax))
    wolf.UnitUIMgr:GetUINode(self.ui, "rich_times"):SetTextStr(Utils.GenerateOtherHtmlStr(
        string.format(Utils.GetString("activity_turn_recharge_info_5"), self.baseInfo.hasTimes),
        {temp = "new_touxiang_caozuo", size = 24},
        {temp = "new_zhanli", size = 24},
        {temp = "new_touxiang_caozuo", size = 24}
    ))
end

function TurnActView:UpdateTime()
    self.lbl_time_dis:SetTextStr(
        os.date("%Y/%m/%d", Utils.TimeToGMT(self.baseInfo.startTime/1000)) .. "--" .. os.date("%Y/%m/%d", Utils.TimeToGMT(self.baseInfo.endTime/1000)))
    --
    local function UpdateTimer()
        local day = math.floor(self.baseInfo.leftTime / (3600*24*1000))
        local leftTime = self.baseInfo.leftTime - day*3600*24*1000
        if leftTime == 0 and day >= 1 then
            leftTime = 3600*24*1000
            day = day - 1
        end
        if leftTime > 0 then
            self.lbl_day:SetTextStr(string.format(Utils.GetString("activity_recharge_activity_day"), day))

            self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.prog_time:SetProgressTime(3600*24)
            self.prog_time:SetMaxNum(3600*24*1000)
            self.prog_time:SetCurNum(leftTime, true)
            self.prog_time:SetCurNum(0, false)
            --
            local function TimerOver()
                self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                self.baseInfo.leftTime = self.baseInfo.leftTime - leftTime
                self:UpdateTime()
                self.owner:LoadViewDatas()
            end
            self.prog_time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
        end
    end
    UpdateTimer()
end

-- 抽奖
function TurnActView:DrawLottery(times)
    times = times or 1
    if self.baseInfo.hasTimes < times then
        MessageInfo.ShowMsgError("activity_turn_recharge_info_12")
    elseif self.baseInfo.dayTimes + times > self.baseInfo.dayMax then
        MessageInfo.ShowMsgError("activity_turn_recharge_info_11")
    elseif self.baseInfo.totalTimes + times > self.baseInfo.totalMax then
        MessageInfo.ShowMsgError("activity_turn_recharge_info_13")
    else
        self.DRAWLOTTERYFINISH = false
        local function Callback(idx)
            local idxs = idx
            idx = idx[times]
            self:CalculateRotateRound(idxs)
            local rotate = (self.TURN_ROUND + 1) * 360+self.TURN_ROTATE[idx]+math.random(-10, 10)
            local rotateto = wolf.DoRotateTo:Create(self.TURN_TIME, rotate)
            local delay = wolf.DoDelayTime:Create(0.7)
            local handle = function ( ... )
                local rewards = {}
                for i=1,#idxs do
                    local idx = idxs[i]
                    local prize = self.prizeList[idx].prize
                    for j=1,#prize do
                        rewards[#rewards + 1] = prize[j]
                    end
                end
                Utils.ShowRewards(rewards)
                -- if self.prizeList[idx].prize.heroInfo then
                --     PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(rewards.heroInfo.champId))
                -- end
                if #idxs == 1 then
                    self:UpdateUI()
                    self.DRAWLOTTERYFINISH = true
                end
            end
            local callback = wolf.DoCallFunc:Create(handle)
            local sq = nil
            if times > 1 then
                sq = wolf.DoSequence:Create(rotateto, wolf.DoCallFunc:Create(function ( ... )
                    self:MultTurnEnd()
                end))
                self:SetMultTurnActions(self.TURN_TIME + 0.7,idxs,handle)
                self:StartUpdate()
            else 
                sq = wolf.DoSequence:Create(rotateto, delay,callback)
            end
            self.img_arrow:RunAction(wolf.DoEaseSineIn:Create(sq))
        end
        self.owner:TryToGetGambling(Callback,times)
    end
end

function TurnActView:CalculateRotateRound( idxs )
    local count = 0
    local idx_arr = {}
    local idx_info_arr = {}
    for i=1,#idxs do
        local idx = idxs[i]
        local info = idx_info_arr[idx]
        if not info then
            info = {["idx"] = idx, ["num"] = 0}
            idx_info_arr[idx] = info
            idx_arr[#idx_arr + 1] = info
        end
        info.num = info.num + 1
        if info.num > count then
            count = info.num
        end
    end

    self.TURN_ROUND = math.max(5,count + 1 )
end

function TurnActView:GetArrowRotate(  )
    local rotate = self.img_arrow:GetLocalRotate().x
    if rotate < 0 then
        rotate = 360 + rotate
    end
    return rotate
end

function TurnActView:StartUpdate(  )
    local function Update(  )
        self:MultTurnUpdate()
    end
    self.last_rotate = self:GetArrowRotate()
    self.rotation = 0
    MainUI.DelayCal( Update, 0.00001, self.ui, true )
end

function TurnActView:MultTurnUpdate(  )
    local cur_rotate = self:GetArrowRotate()
    local idx = self:GetItemIdxByRotate(cur_rotate)
    local valide = self.rotation > 360
    --触发
    if valide and ( not self.last_valid_idx or math.abs(self.last_valid_idx - idx) > 1 ) then
       local action = self:GetMultTurnActions(idx)
       if action then
            action()
       end
    end
    self.rotation = self.rotation + math.abs(cur_rotate - self.last_rotate)
    self.last_rotate = cur_rotate
end

function TurnActView:GetItemIdxByRotate( rotate )
    local idx = 8 
    for cur_idx =1,#self.TURN_ROTATE do
        local cur_rotate = self.TURN_ROTATE[cur_idx]
        if rotate < cur_rotate then
            break
        end
        idx = cur_idx
    end
    return idx
end

function TurnActView:SetMultTurnActions( durtion,idxs,callback )
    local idx_arr = idxs
    self.rotate_actions_info = {}
    self.last_valid_idx = nil
    local count = #idxs
    local interval = durtion / (count + 1)
    local time = interval
    local EffectsHide = function ( ... )
        local function Hide( ... )
            for idx=1,#idx_arr do
                local i = idx_arr[idx]
                local item = wolf.UnitUIMgr:GetUINode(self.turn_rewards, string.format("%s", i))
                local img_effect = wolf.UnitUIMgr:GetUINode(item,"img_effect")
                img_effect:Hide()
                local img_top_effect = wolf.UnitUIMgr:GetUINode(item,"img_top_effect")
                img_top_effect:Hide()
            end
            self:UpdateUI()
            self.DRAWLOTTERYFINISH = true
        end
        if callback then
            callback(idxs)
        end
        Utils.Delay(Hide,1.5)
    end

    for idx=1,#idx_arr do
        local i = idx_arr[idx]
        local item = wolf.UnitUIMgr:GetUINode(self.turn_rewards, string.format("%s", i))
        local img_effect = wolf.UnitUIMgr:GetUINode(item,"img_effect")
        local img_top_effect = wolf.UnitUIMgr:GetUINode(item,"img_top_effect")
        local function Call(  )
            UIHelper.RunImageAction(img_top_effect)
            Utils.Delay(function ( ... )
                img_effect:Show()
            end,0.5)
            if idx == #idx_arr then
                Utils.Delay(EffectsHide,0.7)
            end
        end
        local info = {["idx"] = i, ["cb"] = Call}
        self.rotate_actions_info[#self.rotate_actions_info + 1] = info
    end
end

function TurnActView:GetMultTurnActions( idx )
    local action = nil
    if #self.rotate_actions_info > 1 then
        for i=1,#self.rotate_actions_info - 1 do
            local info = self.rotate_actions_info[i]
            if info.idx == idx then
                table.remove(self.rotate_actions_info,i)
                action = info.cb
                break
            end
        end
    end
    return action
end

function TurnActView:MultTurnEnd( )
    local last_action_info = table.remove(self.rotate_actions_info,1)
    local cb = last_action_info.cb
    cb()
    while #self.rotate_actions_info > 0 do
        local last_action_info = table.remove(self.rotate_actions_info,1)
        local cb = last_action_info.cb
        cb()
    end
    self.ui:RemoveAllAction()
    self.pass_idxs = {}
    self.last_valid_idx = nil
end

function TurnActView:SetDragonBones( node,type )
    local parent = node
    local p_size = parent:GetSize()
    local infos = {{},{}}
    infos[1].node = "img_top_effect"
    infos[1][1] = {["offset"] = cc.p(0,0),["scale"] = 0.6,["file"] = "Data/Art/Action/effect/huode.action",["image"] = "effect_icon"}
    -- infos[1][2] = {["offset"] = cc.p(0,0),["scale"] = 0.8,["file"] = "Data/Art/Action/effect/xinzhangjiekaiqi.action",["image"] = "fuben"}
    infos[1][2] = infos[1][1]
    infos[2].node = "img_effect"
    infos[2][1] = {["offset"] = cc.p(2,3),["scale"] = 0.58,["file"] = "Data/Art/DragonBones/icon/icon.xml",["image"] = "export/icon/icon"}
    infos[2][2] = {["offset"] = cc.p(0,0),["scale"] = 0.7,["file"] = "Data/Art/DragonBones/chuji/chuji.xml",["image"] = "touxiangtex/chuji"}

    for i=1,2 do
        local info = infos[i]
        local img_effect = wolf.UnitUIMgr:GetUINode(node, info.node)
        local scale = 0
        local file = nil
        local image = nil
        local offset = cc.p(0,0)
        if SanItemType.TYPE_CHIP  == type then
            offset = info[1].offset
            scale = info[1].scale
            file = info[1].file
            image = info[1].image
        else
            offset = info[2].offset
            scale = info[2].scale
            file = info[2].file
            image = info[2].image
        end
        img_effect:SetImageFileInfo(file)
        img_effect:SetImageInfo(image)
        img_effect:SetLocalScale(scale)
        local size = img_effect:GetSize()
        size.x = size.x * scale
        size.y = size.y * scale
        local pos = cc.p(p_size.x / 2 , p_size.y / 2)
        pos.x = pos.x - size.x / 2 + offset.x
        pos.y = pos.y - size.y / 2 + offset.y
        img_effect:SetLocalPos(pos)
        img_effect:Hide()
    end
end

-- 转盘抽奖奖励
function TurnActView:UpdateTurnRewards()
    local function FormatNum(num)
        if num >= 10000 then
            return "x" .. math.floor(num/10000) .. Utils.GetString("san_slg_unit_wan")
        end
        return "x" .. num
    end
    for i = 1, 8 do
        local icon = wolf.UnitUIMgr:GetUINode(self.turn_rewards, string.format("%s/icon", i))
        local num = wolf.UnitUIMgr:GetUINode(self.turn_rewards, string.format("%s/num", i))
        local btn = wolf.UnitUIMgr:GetUINode(self.turn_rewards, string.format("%s/btn", i))
        local node = wolf.UnitUIMgr:GetUINode(self.turn_rewards, string.format("%s", i))
        local prize = self.prizeList[i]
        if prize then
            UIicon.SetIcon(icon, prize.prize[1].type, prize.prize[1].pic)
            num:SetTextStr(FormatNum(prize.prize[1].num))
            self:SetDragonBones(node,prize.prize[1].type)
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
            local data = UIicon.ActivityFestivalPropData(prize.prize[1])
            data.pos = cc.p(0, 0)
            UIInfoTip.ShowItemTip(data)
        end)
    end
end

-- 累计抽奖奖励
function TurnActView:UpdateLotteryRewards()
    local function CompleteEffect()
        local timer = 0.5
        --
        local moveAction1 = wolf.DoMoveBy:Create(timer, cc.p(72, 0))
        local mvoeActoin2 = wolf.DoMoveBy:Create(timer, cc.p(0, 72))
        local moveAction3 = wolf.DoMoveBy:Create(timer, cc.p(-72, 0))
        local mvoeActoin4 = wolf.DoMoveBy:Create(timer, cc.p(0, -72))
        local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
        local repeatForver = wolf.DoRepeatForever:Create(sequence)
        return repeatForver
    end
    --
    wolf.UnitUIMgr:GetUINode(self.panel_rewards, "lbl_total"):SetTextStr(self.baseInfo.totalTimes)
    wolf.UnitUIMgr:GetUINode(self.panel_rewards, "bar_bg/bar"):SetPercentage((self.baseInfo.achiveCnt-1)/4, true)
    for i = 1, 5 do
        local item = wolf.UnitUIMgr:GetUINode(self.panel_rewards, i)
        local img_gou = wolf.UnitUIMgr:GetUINode(item, "img_gou")
        local lbl_status = wolf.UnitUIMgr:GetUINode(item, "lbl_status")
        local particle = wolf.UnitUIMgr:GetUINode(item, "particle")
        local icon = wolf.UnitUIMgr:GetUINode(item, "icon")

        local state = self.rewardList[i].state
        img_gou:SetVisible(self.lotteryState.COMPLETE == state)
        particle:SetVisible(self.lotteryState.REACH == state)
        if self.lotteryState.COMPLETE == state then
            lbl_status:SetTextStr("activity_turn_recharge_reward_status_1")
            lbl_status:SetTextTemplate("new_touxiang_caozuo2")
        elseif self.lotteryState.REACH == state then
            lbl_status:SetTextStr("activity_turn_recharge_reward_status_2")
            lbl_status:SetTextTemplate("new_ts1")
            particle:RemoveAllAction()
            particle:SetLocalPos(cc.p(-30, -3))
            local action = particle:RunAction(CompleteEffect())
        elseif self.lotteryState.UNREACH == state then
            lbl_status:SetTextStr(string.format(Utils.GetString("activity_turn_recharge_reward_status_3"), self.rewardList[i].acquiredTimes))
            lbl_status:SetTextTemplate("new_touxiang_caozuo")
        end
        UIicon.SetItem(icon, UIicon.BagItemData(self.rewardList[i].reward[1]), function() 
            if self.lotteryState.COMPLETE == state then
                MessageInfo.ShowMsgError("activity_turn_recharge_info_6")
            elseif self.lotteryState.UNREACH == state then
                MessageInfo.ShowMsgError("activity_turn_recharge_info_7")
            elseif self.lotteryState.REACH == state then
                self.owner:TryToGetRewards(self.rewardList[i].rewardId, function()
                    self:UpdateUI()
                end)
            end
        end)
    end
end

function TurnActView:GetRule()
    local firstSection = {}
    local secondSection = {}
    local pre_fix = "activity_turn_recharge_rule_"
    for i = 1, self.MAX_RULE_CNT do    
        local str_rule = Utils.GetString(pre_fix .. i)  
        local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("common_rule_string_format"), i, ""), "new_common_24", 24})
        local second = Utils.GenerateHtmlStr({str_rule, "new_common_24", 24})
        table.insert(firstSection, first)
        table.insert(secondSection, second)
    end
    return firstSection, secondSection
end

return TurnActView