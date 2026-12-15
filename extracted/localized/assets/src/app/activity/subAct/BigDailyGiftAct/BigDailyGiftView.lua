local BigDailyGiftView = class("BigDailyGiftView")

function BigDailyGiftView:ctor()
    self.champId = nil
    self.coinNum = 0
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/big_daily_gift_activity.layout")        
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout")
    local close_btn         = wolf.UnitUIMgr:GetUINode(self.ui, "close_btn")
    close_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.CloseView()
    end)
    local panel_daily    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_daily")
    self.title          = wolf.UnitUIMgr:GetUINode(panel_daily, "img_name_bg/label")
    self.label_time         = wolf.UnitUIMgr:GetUINode(panel_daily, "img_top/time_tip_bg/label_timer")
	self.box_gift           = wolf.UnitUIMgr:GetUINode(panel_daily, "box_gift")
    self.box_gift:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,function ( evt )
        self:ShowGiftItem(evt)
    end)
    self.ui:Hide()
end

function BigDailyGiftView:ReStart(  )
    self:Start()
end

function BigDailyGiftView:Intent(  )
    self:Start()
end

function BigDailyGiftView:Start(  )
    print("BigDailyGiftView----------------->Start")
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:UpdateView(data)
        elseif not self.ui:IsVisible() then
            PageMgr.CloseView()
        end
    end

    local ret = Network.Send_A("dailyGift@getActivityInfo",{},recv)

end

function BigDailyGiftView:Over()
    print("BigDailyGiftView----------------->Over")
    self:ClearTimer()
    -- UICreature.Release("BigDailyGiftView", self.img_general)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function BigDailyGiftView:UpdateView( datas )
    self.datas = datas
    -- self.title:SetTextStr(datas.title)
    local time  = datas.endTime - datas.beginTime
    time        = datas.leftTime
    self:UpdateTime(time)
    self.box_gift:SetItemNum(#datas.giftList)
    self.ui:Show()
end

function BigDailyGiftView:ShowGiftItem(evt)
    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    local data = self.datas.giftList[idx + 1]
    local cost_type = data.type
    local discount = data.discount
    local price = data.amount
    local currency = data.currency
    local buyTimes = data.maxBuyTimes
    local leftTimes = buyTimes - data.buyTimes
    local rewardList = data.rewardList

    local img_discount = wolf.UnitUIMgr:GetUINode(ui, "img_discount")
    if discount > 0 then
        local label = wolf.UnitUIMgr:GetUINode(img_discount, "panel_discount/label")
        label:SetTextStr(discount)
        img_discount:Show()
    else
        img_discount:Hide()
    end

    local label_name = wolf.UnitUIMgr:GetUINode(ui, "name_bg/label_name")
    if buyTimes > 0 then
        local text = string.format(Utils.GetString("activity_big_daily_gift_buy_limit_tip"),buyTimes)
        label_name:SetTextStr(text)
    else
        label_name:SetTextStr("activity_big_daily_gift_buy_none_limit_tip")
    end

    local function ShowRewards( evt )
        local item = evt:GetData_object()
        local idx = item:GetIndex()
        local ui = item:GetUIControl()
        local rwd_info = rewardList[idx + 1]
        local data = UIicon.BagItemData(rwd_info)
        data.tip = true
        data.btn = false
        UIicon.SetItem(ui,data)
    end

    local box_item = wolf.UnitUIMgr:GetUINode(ui, "box_item")
    box_item:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,function ( evt )
        ShowRewards(evt)
    end)

    box_item:SetItemNum(#rewardList)

    local con_price = wolf.UnitUIMgr:GetUINode(ui, "con_price")

    if cost_type == 0 then
        con_price:SetIndex(1)
        local label = con_price:GetCurControl()
        label:SetTextStr(currency..price)
    else
        con_price:SetIndex(0)
        local panel = con_price:GetCurControl()
        price = data.costList[1].num
        local label_value = wolf.UnitUIMgr:GetUINode(panel, "label_value")
        label_value:SetTextStr(price)
    end

    local function Buy(  )
        self:PrepareBuy(cost_type,price,data.vid)
    end
    local btn_buy = wolf.UnitUIMgr:GetUINode(ui, "btn_buy")
    UIbtn.MakeBtn(btn_buy, "san_slg_common_buy",Buy)
end

function BigDailyGiftView:ClearTimer(  )
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
end


function BigDailyGiftView:UpdateTime(time)
    self:ClearTimer()
    self.timer = Utils.SetTextTimerUI( self.label_time,time,function (  )
        self:ClearTimer()
        PageMgr.CloseView()
    end , nil,"activity_cost_rank_time")
end


function BigDailyGiftView:PrepareBuy(  type, price, id )
    if type == 1 and price > ValueModify.GetValue(ValueModify.type.diamond) then
        MessageInfo.ShowMsgError("T_CELEBRATION_100003")
    elseif type == 1 then
        self:Buy(id)
    else
        -- apple charge
    end
end

function BigDailyGiftView:Buy( id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            Utils.ShowRewards(data.gainItems)
            self:Start()
        else

        end
    end

    local ret = Network.Send_A("dailyGift@buyDayGift",{["vid"] = id},recv)
end

return BigDailyGiftView