local UIItemBuyView = class("UIItemBuyView", require "src.app.common.view.UIDialogNew")
UIItemBuyView.special_item_type = {}
UIItemBuyView.special_item_type.GENERAL     = 0
UIItemBuyView.special_item_type.EXP_SCROLL  = 1
UIItemBuyView.special_item_type.ZHAOXIANBI  = 2
UIItemBuyView.special_item_type.ARENAWINE   = 3

function UIItemBuyView:ctor()
    self.super.ctor(self, DialogType.tishi)
    self.buy_num = 0
    self.MAX_BUY_NUM = 100
    self.funid_copper_listener = -1
    self.getPriceFunc = nil
    self.can_buy_num = 0
end

function UIItemBuyView:Start(item_info, special_item_type, price, callback, addNum, getPriceFunc)  
    if nil == special_item_type then
        special_item_type = UIItemBuyView.special_item_type.GENERAL
    end
    if nil == price then
        price = -1
    end

    self.item_info = item_info
    self.special_item_type = special_item_type
    self.price = price
    self.callback = callback
    self.getPriceFunc = getPriceFunc
    self.addNum = addNum or 100

    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/item_buy.layout")
    self.panel = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_item_buy/Panel_item_buy")

    self.pic_item = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Panel_pic/common_item_120")
    self.label_name = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Label_name")
    self.label_intro = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Label_intro")
    self.image_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Image_price")
    self.labels_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Labels_price") 

    self.funid_copper_listener = ValueModify.AddEventListen(ValueModify.type.diamond, function() self:UpdatePriceLabel_() end)

    if -1 ~= price then
        self.price = price
        self:UpdateUI_()
    else
    end

    local num = 1
    if getPriceFunc then
        local price = 0
        while price <= ValueModify.GetValue(ValueModify.type.diamond) do
            price = getPriceFunc(self.item_info.itemId, num)
            num = num + 1
        end
        num = num - 2
    else
        num = math.floor(ValueModify.GetValue(ValueModify.type.diamond) / self.price)
    end

    self.can_buy_num = num
    self.lbl_num = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/lbl_num") 
    local ui_panel_slider = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/ui_panel_slider")
    Utils.Delay(function ()
        UIHelper.ShowSlide(ui_panel_slider, 1, self.can_buy_num, function (num)
            self:SetBuyNum_(num)
        end)
    end, 0.1)

    self.super.Start(self, self.panel, "buy_tips")
    self.super.SetBtn(self, "button_buy_word", function() self:Buy_() end)
end

function UIItemBuyView:Over()
    ValueModify.RemoveEventListen(ValueModify.type.diamond, self.funid_copper_listener)
    self.funid_copper_listener = -1

    self.super.Over(self)
    self.isOver = true
end

function UIItemBuyView:OnOverHided()
    self.super.OnOverHided(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
end

function UIItemBuyView:UpdateUI_()
    UIicon.SetItem(self.pic_item, UIicon.BagItemInfo(self.item_info))
    self.label_name:SetTextColor(Utils.GetQualityColor(self.item_info.quality))
    self.label_name:SetTextStr(self.item_info.name)
    self.label_intro:SetTextStr(Utils.GenerateHtmlStr(
            {self.item_info.intro, "new_common2_24", 25}
        ))
end

function UIItemBuyView:SetBuyNum_(num)
    if not num then num = 1 end
    if num < 1 then num = 1 end
    -- 不做购买数量限制
    -- if num > self.MAX_BUY_NUM then num = self.MAX_BUY_NUM end
    self.buy_num = math.floor(tonumber(num))

    self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
        {"recycle_soul_num", "new_common", 22},
        {tostring(self.buy_num), "new_common", 22},
        {"/" .. tostring(self.can_buy_num), "new_common", 22}
    ))
    self:UpdatePriceLabel_()
end

function UIItemBuyView:Buy_()
    local function OnItemBought(item_type, special_item_type, item_id, num)
        if nil ~= self.callback then
            self.callback(item_type, special_item_type, item_id, num)
            self.callback = nil
        end
        MessageInfo.ShowMsgError("store_buy_suc_tip")
        PageMgr.CloseView()
    end

    local total_price = self.price * self.buy_num
    if self.getPriceFunc then
        total_price = self.getPriceFunc(self.item_info.itemId, self.buy_num)
    end

    if ValueModify.GetValue(ValueModify.type.diamond) >= total_price then
        if     UIItemBuyView.special_item_type.EXP_SCROLL == self.special_item_type then
            CostLimitMgr.CostDiamond(CostLimitMgr.Type.BuyExperienceBook, total_price, function()
                self:BuyItem(self.item_info.type, self.special_item_type, self.item_info.itemId, self.buy_num, OnItemBought)
            end)
        elseif UIItemBuyView.special_item_type.ZHAOXIANBI == self.special_item_type then 
            CostLimitMgr.CostDiamond(CostLimitMgr.Type.BuyCoinToken, self.price*self.buy_num, function()
                self:BuyItem(self.item_info.type, self.special_item_type, self.item_info.itemId, self.buy_num, OnItemBought)
            end)
        else
            self:BuyItem(self.item_info.type, self.special_item_type, self.item_info.itemId, self.buy_num, OnItemBought)
        end
    else
        MessageInfo.ShowMsgError("san_slg_common_diamond_shortage")
    end
end

function UIItemBuyView:UpdatePriceLabel_()
    local copper = ValueModify.GetValue(ValueModify.type.diamond)
    local total_price = self.price * self.buy_num
    --
    if self.getPriceFunc then
        total_price = self.getPriceFunc(self.item_info.itemId, self.buy_num)
    end
    --
    local index = 0
    if copper < total_price then
        index = 1
    end

    self.labels_price:SetIndex(index)
    self.labels_price:GetControlByIndex(index):SetTextStr(tostring(total_price))
end

function UIItemBuyView:BuyItem(item_type, special_item_type, item_id, num, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if nil ~= callback then
                callback(item_type, special_item_type, item_id, num)
            end
        end
    end

    if UIItemBuyView.special_item_type.EXP_SCROLL == special_item_type then
        Network.Send_A("hero@buyExpScroll", {["itemId"] = item_id, ["num"] = num}, Recv)
    elseif UIItemBuyView.special_item_type.ZHAOXIANBI == special_item_type then
        Network.Send_A("buyRecruitCoin", {["num"] = num}, Recv)
    elseif UIItemBuyView.special_item_type.ARENAWINE == special_item_type then
        Network.Send_A("celebration@buyWine", {["itemId"] = item_id, ["num"] = num}, Recv)
    end
end

return UIItemBuyView