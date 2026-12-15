local LotteryActView = class("LotteryActView")

local LotteryActControl = nil

local TAB_INDEX = {LOTTERY = 0, SHOP = 1}
local LOOP_INTERVER = 0.01
local LOTTERY_MAX = 16
local LOTTERY_STEP = {UNSTART = 0, WAITING = 1, RECEIVED =  2, AIMING = 3, SHOWING= 4, END = 5}
local LOTTERY_TYPE = {NONE = 0, ONE = 1, TEN = 10}
function LotteryActView:ctor(mgr)
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/activity_lottery.layout")
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout")
    self.panel_lottery = wolf.UnitUIMgr:GetUINode(self.ui, "panel_lottery")
    self.panel_shop = wolf.UnitUIMgr:GetUINode(self.ui, "panel_shop")

    self.label_time = wolf.UnitUIMgr:GetUINode(self.ui, "label_time")
    self.label_time:SetTextStr("123321")
    self.label_left_text = wolf.UnitUIMgr:GetUINode(self.ui, "label_left_text")
    self.label_left_text:SetTextStr("activity_lottery_left_text")
    self.label_left_day = wolf.UnitUIMgr:GetUINode(self.ui, "label_left_day")
    self.prog_left_time = wolf.UnitUIMgr:GetUINode(self.ui, "prog_left_time")
    self.btn_rule = wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule")
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:onBtnRuleClick()
    end)

    self.tab_idx = nil
    self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    local tab_txt = {"activity_lottery_tab_lottery", "activity_lottery_tab_shop"}
    self.tabs, self.tbtns = UITab.MakeTabHorDlg(self.panel_tab, 850, tab_txt)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt)
        self:switchTab(evt)
    end)

    -- init panel_lottery
    self.label_one_cost = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "label_one_cost")
    self.btn_one = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "btn_one")
    self.btn_one:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:onBtnOneClick()
    end)
    self.label_ten_cost = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "label_ten_cost")
    self.btn_ten = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "btn_ten")
    self.btn_ten:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:onBtnTenClick()
    end)
    self.clip_lucky = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "clip_lucky")
    self.image_lucky_clip = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "clip_lucky/image_lucky_clip")
    self.image_lucky = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "image_lucky")
    self.image_lucky:SetUIState(false)

    self.cellList = {}
    for i=1,LOTTERY_MAX do
        self.cellList[i] = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "activity_lottery_cell_"..i)
        self.cellList[i].image_cell_bg = wolf.UnitUIMgr:GetUINode(self.cellList[i], "image_cell_bg")
        self.cellList[i].label_num = wolf.UnitUIMgr:GetUINode(self.cellList[i], "label_num")
        self.cellList[i].icon_cell = wolf.UnitUIMgr:GetUINode(self.cellList[i], "icon_cell")
        self.cellList[i].img_top_effect = wolf.UnitUIMgr:GetUINode(self.cellList[i], "img_top_effect")
        self.cellList[i].img_effect = wolf.UnitUIMgr:GetUINode(self.cellList[i], "img_effect")
        local scale = cc.p(1.1, 0.7)
        self.cellList[i].img_effect:SetLocalScale(scale)
        local size = self.cellList[i].img_effect:GetSize()
        size.x = size.x * scale.x
        size.y = size.y * scale.y
        local pos = self.cellList[i].img_effect:GetLocalPos()
        pos.x = pos.x - 5
        pos.y = pos.y + 10
        self.cellList[i].img_effect:SetLocalPos(pos)
    end
    self.rich_lucky = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "rich_lucky")
    UIHelper.SetUISize(self.clip_lucky, nil, 0)

    self.dragon_lottery = display.newDragonBones()
    self.dragon_lottery:SetFileInfo("Data/Art/DragonBones/icon-kuang/icon-kuang.xml")
    self.dragon_lottery:SetDragonBones("export/hexin-purple/hexin-purple")
    self.dragon_lottery:Play()
    self.panel_lottery:AddChild(self.dragon_lottery)
    self.dragon_lottery:SetLocalPos(cc.p(self.cellList[1]:GetLocalPos().x, self.cellList[1]:GetLocalPos().y + self.cellList[1]:GetRect().h))
    self.dragon_lottery:SetLocalScale(cc.p(1.13, 0.73))
    self.dragon_lottery:SetVisible(false)

    self.label_lottery_coin = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "panel_summary/label_lottery_coin")
    self.btn_buy = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "panel_summary/btn_buy")
    self.btn_buy:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:onBtnBuyClick()
    end)
    self.btn_left = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "panel_summary/panel_left/btn_left")
    self.btn_right = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "panel_summary/panel_right/btn_right")
    self.box_reward = wolf.UnitUIMgr:GetUINode(self.panel_lottery, "panel_summary/box_reward")
    self.box_reward:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:showReward(event,nil)
    end)
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_reward, 108)


    -- init panel_shop
    self.label_shop_coin = wolf.UnitUIMgr:GetUINode(self.panel_shop, "panel_summary/label_shop_coin")
    self.box_shop_item = wolf.UnitUIMgr:GetUINode(self.panel_shop, "box_shop_item")
    self.box_shop_item:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:showShop(event,nil)
    end)

    -- 动画数据
    self.lottery_type = LOTTERY_TYPE.NONE -- 消息回来之前，不允许连续点击抽奖按钮
    self.lottery_time_interval = 0
    self.lottery_time_total = 0
    self.lottery_step = LOTTERY_STEP.UNSTART
    self.lottery_step_last = 0 --用来保证至少快速转3圈
    self.lottery_index_cur = 0 --当前转动到的序号
    self.lottery_index_aim_list = {} --记录所有需要停留的点
    self.lottery_result_cur = nil
    self.lottery_timer = nil

    --
    LotteryActControl = mgr
    self.lottery_datas = nil
    self.shop_datas = nil
    self.tabs:InitTab(TAB_INDEX.LOTTERY)
end

function LotteryActView:Over()
    if self.lottery_timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.lottery_timer)
        self.lottery_timer = nil
    end
    LotteryActControl = nil
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function LotteryActView:switchTab(evt)
    local idx = evt:GetData_int()
    self.tab_idx = idx

    self:endLottery()
    if self.tab_idx == TAB_INDEX.LOTTERY then
        self.panel_lottery:SetVisible(true)
        self.panel_shop:SetVisible(false)

        self:refreshLotteryLayer()
    elseif self.tab_idx == TAB_INDEX.SHOP then
        self.panel_lottery:SetVisible(false)
        self.panel_shop:SetVisible(true)

        LotteryActControl:loadShopDatas()
        -- self:refreshShopLayer()
    end
end

function LotteryActView:onBtnRuleClick()
    -- local firstSection = {}
    -- local secondSection = {}
    -- local pre_fix = "activity_lottery_rule_"
    -- for i = 1, 2 do    
    --     local str_rule = Utils.GetString(pre_fix .. i)  
    --     local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("common_rule_string_format"), i, ""), "new_common_24", 24})
    --     local second = Utils.GenerateHtmlStr({str_rule, "new_common_24", 24})
    --     table.insert(firstSection, first)
    --     table.insert(secondSection, second)
    -- end
    local first, second = UIHelper.GetRule("activity_lottery_rule_", 4)
    PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
    -- print("melon:123132132123123===========rule click")
end

function LotteryActView:onBtnOneClick()
    if self.lottery_type ~= LOTTERY_TYPE.NONE then
        return
    end
    if self.lottery_datas.treasureCoinInfo.num < self.lottery_datas.perCost then
        MessageInfo.ShowMsgError("activity_lottery_coin_less")

        self:onBtnBuyClick()
        return
    end
    self:hideAllLotteryResultEffects()
    self.lottery_type = LOTTERY_TYPE.ONE
    LotteryActControl:requestLottery(1)
    self:startLottery()
    -- print("melon:123132132123123===========one click")
end

function LotteryActView:onBtnTenClick()
    if self.lottery_type ~= LOTTERY_TYPE.NONE then
        return
    end
    if self.lottery_datas.treasureCoinInfo.num < self.lottery_datas.tenCost then
        MessageInfo.ShowMsgError("activity_lottery_coin_less")

        self:onBtnBuyClick()
        return
    end
    self.lottery_type = LOTTERY_TYPE.TEN
    LotteryActControl:requestLottery(10)
    self:startLottery()
    -- print("melon:123132132123123===========ten click")
end

function LotteryActView:onBtnBuyClick()
    local item_info = {
        num = 1,
        tag = self.lottery_datas.treasureCoinInfo.tag,
        type = self.lottery_datas.treasureCoinInfo.type,
        name = self.lottery_datas.treasureCoinInfo.name,
        itemId = self.lottery_datas.treasureCoinInfo.itemId,
        prices = {self.lottery_datas.treasureCoinPrice}
    }
    local cost_info = {
        num = 1,
        tag = self.lottery_datas.buyInfo.tag,
        type = self.lottery_datas.buyInfo.type,
        name = self.lottery_datas.buyInfo.name,
        itemId = self.lottery_datas.buyInfo.itemId
    }
    PageMgr.OpenView("src.app.store.view.StoreBuyNumCheckView",{
        item_info,
        {cost_info},
        nil,
        nil,
        function (type, itemId, buy_num)
            CostLimitMgr.CostDiamond(CostLimitMgr.Type.LotteryActBuyCoin, buy_num * self.lottery_datas.treasureCoinPrice, function()
                LotteryActControl:buyLotteryCoin(buy_num)
                PageMgr.CloseView()
            end)
        end,
        100})
end

function LotteryActView:startLottery()
    self.dragon_lottery:SetVisible(true)
    self.lottery_timer = wolf.TimerMgr:GetInstance():CreateTimer(handler(self, self.doingLottery), LOOP_INTERVER, false)
    UIMeteor.Show(self.panel_lottery, cc.p(250, 290), 100, 200, 0.3, 0.8, 0.8, 1, "trail036", 10, true)
end

function LotteryActView:doingLottery()
    self.lottery_time_total = self.lottery_time_total + LOOP_INTERVER
    if self.lottery_time_total < self.lottery_time_interval then
        return
    else
        self.lottery_time_total = self.lottery_time_total - self.lottery_time_interval
    end
    

    --
    self.dragon_lottery:RemoveAllAction()
    self.dragon_lottery:SetLocalAlpha(255)

    if self.lottery_step ~= LOTTERY_STEP.END then
        AudioMgr.PlaySound(AudioMgr.UISound.Activity_Lottery, false, true)
        self.lottery_index_cur = self.lottery_index_cur % LOTTERY_MAX + 1
        local pos = cc.p(self.cellList[self.lottery_index_cur]:GetLocalPos().x, self.cellList[self.lottery_index_cur]:GetLocalPos().y + self.cellList[self.lottery_index_cur]:GetRect().h)
        self.dragon_lottery:SetLocalPos(pos)
    end

    if self.lottery_step == LOTTERY_STEP.UNSTART then
        self.lottery_step = LOTTERY_STEP.WAITING
        self.lottery_time_interval = 0.01
    elseif self.lottery_step == LOTTERY_STEP.WAITING then
        self.lottery_step_last = self.lottery_step_last + 1
    elseif self.lottery_step == LOTTERY_STEP.RECEIVED then
        self.lottery_step_last = self.lottery_step_last + 1
        print("doingLottery")
        print(self.lottery_count)
        local round = math.max(3 , math.ceil(self.lottery_count  / 2 ) + 1)
        print(round)
        if self.lottery_step_last > LOTTERY_MAX * round then -- 保证快速至少转3圈
            self.lottery_time_interval = 0.05
            if (self.lottery_index_cur + 10) % LOTTERY_MAX + 1 == self.lottery_index_aim_list[1] then -- 提前10个进入目标速度
                self.lottery_time_interval = 0.1
                self.lottery_step = LOTTERY_STEP.AIMING
            end
        end

        --转了一圈了,重新记录上一个出现索引
        if (self.lottery_step_last - 1) % LOTTERY_MAX == 0 then
            self.last_idx = nil
        end

        if self.lottery_type == LOTTERY_TYPE.TEN then
            if self.lottery_index_cur == self.lottery_index_aim_list[1] then
                print("move target")
                print(self.last_idx)
                print(self.lottery_index_cur)
                if not self.last_idx or  math.abs((self.lottery_index_cur - self.last_idx)) > 2 then
                    if #self.lottery_index_aim_list == 1 then
                        self.lottery_count = 1
                    else
                        self:showOneItemEffects(self.lottery_index_cur)
                        self.last_idx = self.lottery_index_cur
                        table.remove(self.lottery_index_aim_list,1)
                    end
                    print("show target over")
                    print(self.lottery_index_aim_list)
                end
            end
        end

        -- if self.lottery_type == LOTTERY_TYPE.ONE then
        -- -- 时长如下：
        -- -- 单抽快速至少3圈，0.01x16x3, 至少提前10个开始减速, 0.05x10，慢速移动，0.25x3，总计 0.48+0.5+0.75=1.73
        --     if self.lottery_step_last > LOTTERY_MAX * 10 then -- 保证快速至少转3圈
        --         self.lottery_time_interval = 0.05
        --         if (self.lottery_index_cur + 10) % LOTTERY_MAX + 1 == self.lottery_index_aim_list[1] then -- 提前10个进入目标速度
        --             self.lottery_time_interval = 0.1
        --             self.lottery_step = LOTTERY_STEP.AIMING
        --         end
        --     end
        -- elseif self.lottery_type == LOTTERY_TYPE.TEN then
        --     if self.lottery_index_cur == self.lottery_index_aim_list[1] then
        --         self.lottery_time_interval = 0.6 -- 停顿展示时长
        --         self.lottery_step = LOTTERY_STEP.SHOWING

        --         -- blink
        --         local durtion = self.lottery_time_interval / 2
        --         local fade_out = wolf.DoFadeIn:Create(durtion)
        --         local fade_in = wolf.DoFadeOut:Create(durtion)
        --         local seq = wolf.DoSequence:Create(fade_out, fade_in)
        --         local action = wolf.DoRepeatForever:Create(seq)
        --         self.dragon_lottery:RunAction(action)
        --     end
        -- end
    elseif self.lottery_step == LOTTERY_STEP.SHOWING then
        self.lottery_time_interval = 0.03 -- 移动间隔时长
        if #self.lottery_index_aim_list > 1 then
            self.lottery_step = LOTTERY_STEP.RECEIVED
            table.remove(self.lottery_index_aim_list, 1)
        elseif self.lottery_index_cur == self.lottery_index_aim_list[1] then
            self.lottery_step = LOTTERY_STEP.END
        end
    elseif self.lottery_step == LOTTERY_STEP.AIMING then
        if (self.lottery_index_cur + 3) % LOTTERY_MAX + 1 == self.lottery_index_aim_list[1] then -- 提前2个进入目标慢速度
            self.lottery_time_interval = 0.25
            self.lottery_step = LOTTERY_STEP.AIMING
        elseif self.lottery_index_cur == self.lottery_index_aim_list[1] then
            self.lottery_step = LOTTERY_STEP.END
        end
    elseif self.lottery_step == LOTTERY_STEP.END then
        self:endLottery()
    end
    print(self.lottery_step)
end

function LotteryActView:setLotteryResult(result)
    if result then
        self.lottery_index_aim_list = result.indexes
        self.lottery_step = LOTTERY_STEP.RECEIVED
        self.lottery_result_cur = result.prize
        self.lottery_count = #result.indexes
    else
        self.lottery_index_aim_list = {self.lottery_index_cur}
        self.lottery_step = LOTTERY_STEP.END
    end
end

function LotteryActView:endLottery() 
    if self.lottery_result_cur then
        local pos = cc.p(self.cellList[self.lottery_index_aim_list[1]]:GetLocalPos().x, self.cellList[self.lottery_index_aim_list[1]]:GetLocalPos().y + self.cellList[self.lottery_index_aim_list[1]]:GetRect().h)
        self.dragon_lottery:SetLocalPos(pos)

        Utils.ShowRewards(self.lottery_result_cur)
    end

    self.lottery_type = LOTTERY_TYPE.NONE -- 消息回来之前，不允许连续点击抽奖按钮
    self.lottery_time_interval = 0
    self.lottery_time_total = 0
    self.lottery_step = LOTTERY_STEP.UNSTART
    self.lottery_step_last = 0 --用来保证至少快速转3圈
    self.lottery_index_cur = 0 --当前转动到的序号
    self.lottery_index_aim_list = {}
    self.lottery_result_cur = nil
    if self.lottery_timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.lottery_timer)
        self.lottery_timer = nil
    end
    self:hideAllLotteryResultEffects()
end

function LotteryActView:showOneItemEffects( idx )
    UIHelper.RunImageAction(self.cellList[idx].img_top_effect)
    Utils.Delay(function ( ... )
        self.cellList[idx].img_effect:Show()
    end,0.5)
end

function LotteryActView:showAllLotteryResultEffects( )
    local counts = {}
    for i=1,#self.lottery_index_aim_list do
        local idx = self.lottery_index_aim_list[i]
        counts[idx] = counts[idx] or 0
        counts[idx] = counts[idx] + 1
    end

    for idx,num in pairs(counts) do
        self.cellList[idx].img_effect:Show()
        if num > 1 then
            self.cellList[idx].label_effect_num:SetTextStr("X"..num)
        else
            self.cellList[idx].label_effect_num:SetTextStr("")
        end
    end

    self.lottery_timer = wolf.TimerMgr:GetInstance():CreateTimer(handler(self, self.endLottery), 1, false)
end

function LotteryActView:hideAllLotteryResultEffects(  )
    for i,v in ipairs(self.cellList) do
        v.img_effect:Hide()
        v.img_top_effect:Hide()
    end
    self.dragon_lottery:Hide()
end

function LotteryActView:setRewardResult(result)
    Utils.ShowRewards(result)
    self:refreshRewardInfo()
end

function LotteryActView:refreshLotteryLayer(datas) -- 刷新时间，及第一分页
    self.lottery_datas = datas or self.lottery_datas
    if not self.lottery_datas then
        return
    end
    self:refreshTimeText()
    self:refreshLotteryInfo()
    self:refreshRewardInfo()

    table.sort(self.lottery_datas.prizeList, function(a, b)
        if a.prizeId == b.prizeId then
            print("!!!!!!!!!!!!!!!!!!!!!!!!!!!! 出现了错误的抽奖位置信息,如下：")
            print(a)
            print(b)
            return true
        else
            return a.prizeId < b.prizeId
        end
    end)
    for i=1,LOTTERY_MAX do
        if self.lottery_datas.prizeList[i] and self.lottery_datas.prizeList[i].prizeId == i then
            local cellData = self.lottery_datas.prizeList[i].prize[1]--服务器为了扩展需求发过来是个数组，但是实际只有一个
            self.cellList[i].label_num:SetTextStr(cellData.num)
            local iconData = UIicon.BagItemData(cellData)
            iconData.rare = false --关闭多余的闪烁框
            iconData.intro = cellData.intro --n选1宝箱特殊设置
            iconData.tip = true --显示tips
            UIicon.SetItem(self.cellList[i].icon_cell, iconData)
            self.cellList[i].image_cell_bg:SetImageInfo("xunbao_icon_bg_"..math.max(iconData.quality, 2))

            local discard_icon_biankuang = wolf.UnitUIMgr:GetUINode(self.cellList[i].icon_cell, "item/common_item/btn/biankuang")
            local discard_icon_bg = wolf.UnitUIMgr:GetUINode(self.cellList[i].icon_cell, "item/common_item/btn/bg")
            local discard_icon_num = wolf.UnitUIMgr:GetUINode(self.cellList[i].icon_cell, "item/common_item/btn/num")
            discard_icon_biankuang:SetVisible(false)
            discard_icon_bg:SetVisible(false)
            discard_icon_num:SetVisible(false)
        else
            print("!!!!!!!!!!!!!!!!!!!!!refreshLotteryLayer")
            print(self.lottery_datas.prizeList[i])
        end
    end
end

function LotteryActView:refreshTimeText() -- 刷新时间
    self.label_time:SetTextStr(
        os.date("%Y/%m/%d", Utils.TimeToGMT(self.lottery_datas.startTime/1000)) .. "--" .. os.date("%Y/%m/%d", Utils.TimeToGMT(self.lottery_datas.endTime/1000)))
    --
    local function UpdateTimer()
        local day = math.floor(self.lottery_datas.leftTime / (3600*24*1000))
        local leftTime = self.lottery_datas.leftTime - day*3600*24*1000
        if leftTime == 0 and day >= 1 then
            leftTime = 3600*24*1000
            day = day - 1
        end
        if leftTime > 0 then
            self.label_left_day:SetTextStr(string.format(Utils.GetString("activity_recharge_activity_day"), day))

            self.prog_left_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.prog_left_time:SetProgressTime(3600*24)
            self.prog_left_time:SetMaxNum(3600*24*1000)
            self.prog_left_time:SetCurNum(leftTime, true)
            self.prog_left_time:SetCurNum(0, false)
            --
            local function TimerOver()
            end
            self.prog_left_time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function()
                self.prog_left_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                self.lottery_datas.leftTime = self.lottery_datas.leftTime - leftTime
                LotteryActControl:loadLotteryDatas()
            end)
        end
    end
    UpdateTimer()
end

function LotteryActView:refreshLotteryInfo() --刷新抽奖货币/幸运值信息
    self.label_one_cost:SetTextStr(self.lottery_datas.perCost)
    self.label_ten_cost:SetTextStr(self.lottery_datas.tenCost)
    self.rich_lucky:SetTextStr(Utils.GenerateOtherHtmlStr(
        string.format(Utils.GetString("activity_lottery_lucky_count"), self.lottery_datas.luckValueNum),
        {temp = "new_touxiang_caozuo", size = 22},
        {temp = "new_zhanli", size = 22},
        {temp = "new_touxiang_caozuo", size = 22},
        {temp = "new_zhanli", size = 22}
    ))
    UIHelper.SetUISize(self.clip_lucky, nil, (self.lottery_datas.luckValueNum / 100) * self.image_lucky_clip:GetSize().y)

    self.label_lottery_coin:SetTextStr(self.lottery_datas.treasureCoinInfo.num)
end 

function LotteryActView:refreshRewardInfo() -- 刷新累计抽奖信息
    self.box_reward:SetItemNum(#self.lottery_datas.rewardsList)
end

function LotteryActView:showReward(evt, idx)
    local cell_ui = nil
    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        cell_ui = item:GetUIControl()
    else
        cell_ui = self.box_reward:GetItemControl(idx)
    end
    
    local cell_data = self.lottery_datas.rewardsList[idx + 1]
    local img_gou = wolf.UnitUIMgr:GetUINode(cell_ui, "img_gou")
    local lbl_status = wolf.UnitUIMgr:GetUINode(cell_ui, "lbl_status")
    local particle = wolf.UnitUIMgr:GetUINode(cell_ui, "particle")
    local icon = wolf.UnitUIMgr:GetUINode(cell_ui, "icon")

    img_gou:SetVisible(3 == cell_data.state) -- 3已领取
    particle:SetVisible(3 ~= cell_data.state and cell_data.completed)
    if 3 == cell_data.state then -- 已领取
        lbl_status:SetTextStr("activity_lottery_reward_status_3")
        lbl_status:SetTextTemplate("new_touxiang_caozuo2")
    elseif cell_data.completed then -- 已完成，可领取
        lbl_status:SetTextStr("activity_lottery_reward_status_2")
        lbl_status:SetTextTemplate("new_number")
        --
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
        particle:RemoveAllAction()
        particle:SetLocalPos(cc.p(-30, -3))
        particle:RunAction(CompleteEffect())
    else -- 未完成
        lbl_status:SetTextStr(cell_data.requestList[1].currVal.."/"..cell_data.requestList[1].needVal)
        lbl_status:SetTextTemplate("new_touxiang_caozuo2")
    end
    UIicon.SetItem(icon,  UIicon.BagItemData(cell_data.rewardList[1]), function() 
        if 3 == cell_data.state then -- 已领取
            MessageInfo.ShowMsgError("activity_lottery_reward_info_1")
            return
        elseif cell_data.completed then -- 已完成，可领取
            LotteryActControl:requestReward(cell_data)
        else -- 未完成
            MessageInfo.ShowMsgError("activity_lottery_reward_info_2")
            return
        end
    end)
end

function LotteryActView:refreshShopLayer(datas) --刷新第二分页
    self.shop_datas = datas or self.shop_datas
    if not self.shop_datas then
        return
    end

    if #self.shop_datas.storeInfoList > 0 then
        self.label_shop_coin:SetTextStr(self.shop_datas.costHas)
    end
    table.sort(self.shop_datas.storeInfoList, function(a, b)
        if a.storeInfoId == b.storeInfoId then
            print("!!!!!!!!!!!!!!!!!!!!!!!!!!!! 出现了错误的商店位置信息,如下：")
            print(a)
            print(b)
            return true
        else
            return a.storeInfoId < b.storeInfoId
        end
    end)

    self.box_shop_item:SetItemNum(#self.shop_datas.storeInfoList)
end

function LotteryActView:showShop(evt, idx)
    local cell_ui = nil
    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        cell_ui = item:GetUIControl()
    else
        cell_ui = self.box_reward:GetItemControl(idx)
    end

    local img_buy_tip = wolf.UnitUIMgr:GetUINode(cell_ui, "img_buy_tip")
    img_buy_tip:SetVisible(false)
    local lbhint = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/lbhint")
    lbhint:SetVisible(false)
    local hintbg = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/hintbg")
    hintbg:SetVisible(false)
    local img_other_bg = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/img_other_bg")
    img_other_bg:SetVisible(false)
    local img_name_bg = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/img_name_bg")
    -- img_name_bg:SetVisible(false)
    local img_tip_halo = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/img_tip_halo")
    img_tip_halo:SetVisible(false)
    local img_shop_coin = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/img_diamond_bg/img_diamond")
    img_shop_coin:SetImageFileInfo("Data/Art/UI_new/icon_new_item.plist")
    img_shop_coin:SetImageInfo("activity_lottery_shop_coin")
    img_shop_coin:SetLocalScale(0.3)
    img_shop_coin:SetLocalPos(cc.p(45, 8))
    local label_shop_coin = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/img_diamond_bg/label")
    label_shop_coin:SetLocalPos(cc.p(85, -4))
    local label_item_name = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/img_name_bg/label_name")
    local rich_item_limit = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/img_tips_bg/rich_tips")

    local cell_icon = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/item")
    local cell_data = self.shop_datas.storeInfoList[idx + 1]
    local iconData = UIicon.BagItemData(cell_data.rewardList[1])
    local coinEnough = self.shop_datas.costHas >= cell_data.cost
    -- 价格
    -- label_shop_coin:SetTextTemplate(coinEnough and "new_zhanli" or "new_chengchi_caozuo2")
    label_shop_coin:SetTextStr(cell_data.cost)
    -- icon
    UIicon.SetItem(cell_icon, iconData)
    -- icon背景板
    local boxImagName,boxBgName,nameBgName = self:GetQualityBoxImg(iconData.quality)
    local img_icon_box_bg = wolf.UnitUIMgr:GetUINode(cell_ui, "img_icon_bg/img_icon_box_bg")
    img_icon_box_bg:SetImageInfo(boxBgName)

    local btn = wolf.UnitUIMgr:GetUINode(cell_ui, "btn")
    local temp_data = clone(cell_data.rewardList[1])
    -- 道具名
    label_item_name:SetTextStr(temp_data.name)
    Utils.UpdateFontColorByQuality(label_item_name, iconData.quality, "new_")
    -- 限购
    rich_item_limit:SetTextStr(Utils.GenerateOtherHtmlStr(
        string.format(Utils.GetString("activity_lottery_shop_limit"), cell_data.maxBoughtTimes - cell_data.boughtTimes, cell_data.maxBoughtTimes),
        {temp = "new_ts1", size = 20}
    ))
    --点击反馈
    temp_data.buyInfo = clone(cell_data.costInfo)
    -- temp_data.buyInfo.num = self.shop_datas.costHas
    UIInfoTip.UnRegisterItemInfo(btn)
    UIInfoTip.RegisterItemInfo(btn, 171, "click", temp_data,  function()
        local item_info = {
            num = temp_data.num,
            tag = temp_data.tag,
            type = temp_data.type,
            name = temp_data.name,
            itemId = temp_data.itemId,
            pic = temp_data.pic,
            prices = {temp_data.buyInfo.num}
        }
        local cost_info = {
            num = self.shop_datas.costHas,
            tag = temp_data.buyInfo.tag,
            type = temp_data.buyInfo.type,
            name = temp_data.buyInfo.name,
            itemId = temp_data.buyInfo.itemId
        }
        if coinEnough then
            -- temp_data.prices = {temp_data.buyInfo.num}
            PageMgr.OpenView("src.app.store.view.StoreBuyNumCheckView",{
                -- temp_data,
                -- {temp_data.buyInfo},
                item_info,
                {cost_info},
                nil,
                nil,
                function (type, itemId, buy_num)
                    if cell_data.maxBoughtTimes <= cell_data.boughtTimes then -- 达到限购上限了
                        MessageInfo.ShowMsgError("activity_lottery_shop_info_1")
                    elseif buy_num + cell_data.boughtTimes > cell_data.maxBoughtTimes then --本次购买超过上限
                        MessageInfo.ShowMsgError("activity_lottery_shop_info_1")
                    elseif buy_num * cell_data.cost > self.shop_datas.costHas then --女娲石不足
                        MessageInfo.ShowMsgError("activity_lottery_shop_info_2")
                    else
                        LotteryActControl:requestShopBuy(cell_data.storeInfoId, buy_num)
                        PageMgr.CloseView()
                    end
                end})
        else
            MessageInfo.ShowMsgError("activity_lottery_shop_info_2")
            return
        end
    end)
end

function LotteryActView:GetQualityBoxImg(quality)
    if nil == quality or 0 == quality or 1 == quality then
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    elseif 2 == quality then
        return "icon_daoju_120_green","common_buzhen_di2","common_buzhen_xian2"
    elseif 3 == quality then
        return "icon_daoju_120_blue","common_buzhen_di3","common_buzhen_xian3"
    elseif 4 == quality then
        return "icon_daoju_120_purple","common_buzhen_di4","common_buzhen_xian4"
    elseif 5 == quality then
        return "icon_daoju_120_orange","common_buzhen_di5","common_buzhen_xian5"
    elseif 6 == quality then
        return "icon_daoju_120_red","common_buzhen_di6","common_buzhen_xian6"
    else
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    end
end

function LotteryActView:setShopResult(result)
    Utils.ShowRewards(result)
    self.label_shop_coin:SetTextStr(self.shop_datas.costHas)
end

return LotteryActView