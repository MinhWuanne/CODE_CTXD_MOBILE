local ConvertMultBuyView = class("ConvertMultBuyView", require "src.app.common.view.UIDialogNew")

function ConvertMultBuyView:ctor()
    self.super.ctor(self, DialogType.tishi)
    self.buy_num = 0
    self.funid_copper_listener = {}
    self.value_key = nil
    self.can_buy_num = 0
end

function ConvertMultBuyView:Start(item_info, cost_info, callback, args_back , request_func)  

    self.item_info = item_info
    self.MAX_BUY_NUM = item_info.limit
    local price = item_info.prices[1]
    self.cost_info = cost_info
    self.callback = callback
    self.args_back = args_back
    self.request_func = request_func or function ( )
        self:BuyItem( self.item_info.type, self.item_info.itemId, self.buy_num, OnItemBought)
    end

    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/mult_convert.layout")
    self.panel = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/Panel_item_buy")
    --
    self.image_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Image_price")
    self.labels_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Labels_price") 

    self:InitListener(self.cost_info)
    if -1 ~= price then
        self:UpdateUI_()
    else
    end

    self:GetCanBuyNum()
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

function ConvertMultBuyView:GetCanBuyNum()
    local buy_num = {}
    for i=1,#self.cost_info do
        local cur = nil
        local price = self.item_info.prices[i]
        local value_idx = self.value_idx[i]
        if value_idx then
            cur = ValueModify.GetValue(self.value_key[value_idx])
        else
            cur = self.cost_info[i].num
        end
        buy_num[i] = math.floor(cur / price)
    end

    table.sort( buy_num, function(a, b) 
        if a < b then
            return true
        end
        return false
    end)

    self.can_buy_num = buy_num[1]
    if self.can_buy_num > self.MAX_BUY_NUM then
        self.can_buy_num = self.MAX_BUY_NUM
    end
end

function ConvertMultBuyView:SetItemNum(  )

    local num = 0

    if self.item_info.type == 1 and self.item_info.itemId == 0 then
        num = ValueModify.GetValue(ValueModify.type.diamond)
    elseif self.item_info.type == 2 and self.item_info.itemId == 0 then
        num = ValueModify.GetValue(ValueModify.type.gold)
    end
end

--初始化花费数据变化的地方
function ConvertMultBuyView:InitListener(  )
    self.value_key = {}
    self.funid_copper_listener = {}
    self.value_idx = {}
    for i=1,#self.cost_info do
        local cost_info = self.cost_info[i]
        if cost_info.type == 1 and cost_info.itemId == 0 then
            local key = ValueModify.type.diamond
            self.value_key[#self.value_key + 1] = key
            self.value_idx[i] = #self.value_key
            self.funid_copper_listener[#self.funid_copper_listener + 1] = ValueModify.AddEventListen(key, function() self:UpdatePriceLabel_() end)
        elseif cost_info.type == 2 and cost_info.itemId == 0 then
            local key = ValueModify.type.gold
            self.value_key[#self.value_key + 1] = key
            self.value_idx[i] = #self.value_key
            self.funid_copper_listener[#self.funid_copper_listener + 1] = ValueModify.AddEventListen(key, function() self:UpdatePriceLabel_() end)
        end
    end
end

function ConvertMultBuyView:Over()

    for i=1,#self.funid_copper_listener do
        local key = self.value_key[i]
        ValueModify.RemoveEventListen(key, self.funid_copper_listener[i])
    end
    self.funid_copper_listener = {}
    self.value_key = nil

    self.super.Over(self)
    self.isOver = true
end

function ConvertMultBuyView:OnOverHided()
    self.super.OnOverHided(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
end

function ConvertMultBuyView:UpdateUI_()
    self:SetItemNum()

    -- self:SetBuyNum_(1)
end

function ConvertMultBuyView:SetBuyNum_(num)
    if not num then num = 1 end
    if num < 1 then num = 1 end
    if num > self.MAX_BUY_NUM then num = self.MAX_BUY_NUM end
    self.buy_num = num
    self.buy_num = math.floor(self.buy_num)

    self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
        {"recycle_soul_num", "new_common", 22},
        {tostring(self.buy_num), "new_common", 22},
        {"/" .. tostring(self.can_buy_num), "new_common", 22}
    ))

    self:UpdatePriceLabel_()
end

function ConvertMultBuyView:Buy_()
    local function OnItemBought(item_type, item_id, num)
        if nil ~= self.callback then
            self.callback(item_type, special_item_type, item_id, num,self.args_back)
            self.callback = nil
        end
        MessageInfo.ShowMsgError("store_buy_suc_tip")
        PageMgr.CloseView()
    end

    if self.buy_num <= self.can_buy_num then
        self.request_func(self.item_info.type, self.item_info.itemId, self.buy_num, OnItemBought)
        -- self:BuyItem(self.item_info.type, self.special_item_type, self.item_info.itemId, self.buy_num, OnItemBought)
    else
        local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_resource_shortage"),self.cost_info[idx].name)
        MessageInfo.ShowMsgError(texts)
    end
end

function ConvertMultBuyView:UpdatePriceLabel_()
    local item_info = self.item_info
    local total_price = item_info.prices[1] * self.buy_num

    local Image_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Image_price")
    local buyInfo = self.cost_info[1]
    if buyInfo.type == 1 and buyInfo.itemId == 0 then
        Image_price:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
        Image_price:SetImageInfo("icon_yuanbao")
    else
        UIicon.SetIcon(Image_price, buyInfo.type,buyInfo.pic)
    end

    self.labels_price:SetIndex(0)
    self.labels_price:GetControlByIndex(0):SetTextStr(tostring(total_price))
end

function ConvertMultBuyView:BuyItem(item_type, item_id, num, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if nil ~= callback then
                callback(item_type, item_id, num)
            end
        end
    end

    if ConvertMultBuyView.special_item_type.EXP_SCROLL == special_item_type then
        WLog("ConvertMultBuyView:BuyItem")
        Network.Send_A("hero@buyExpScroll", {["itemId"] = item_id, ["num"] = num}, Recv)
    else
    end
end

return ConvertMultBuyView