local FeatsActBuyView = class("FeatsActBuyView", require "src.app.common.view.UIDialogNew")

function FeatsActBuyView:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.price = 0
    self.MAX_BUY_NUM = 0
    self.buy_str = buy_str
end

function FeatsActBuyView:Start(price, max_num, buy_str, callback)
    self.price = price
    self.buy_str = buy_str
    self.MAX_BUY_NUM = max_num

    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/mult_convert.layout")
    self.panel = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/Panel_item_buy")
    --
    self.image_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Image_price")
    self.labels_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Labels_price") 

    self.can_buy_num = math.floor(ValueModify.GetValue(ValueModify.type.diamond) / price)
    if self.can_buy_num > self.MAX_BUY_NUM then
        self.can_buy_num = self.MAX_BUY_NUM
    end
    self.lbl_num = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/lbl_num") 
    local ui_panel_slider = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/ui_panel_slider")
    Utils.Delay(function ()
        UIHelper.ShowSlide(ui_panel_slider, 1, self.can_buy_num, function (num)
            self:SetBuyNum_(num)
        end)
    end, 0.1)

    self.super.Start(self, self.panel, "buy_tips")
    self.super.SetBtn(self, "button_buy_word", function() 
        if callback then
            callback(self.buy_num)
        end
    end)
end

function FeatsActBuyView:Over()
    self.super.Over(self)
end

function FeatsActBuyView:SetBuyNum_(num)
    if not num then num = 1 end
    if num < 1 then num = 1 end
    if num > self.MAX_BUY_NUM then num = self.MAX_BUY_NUM end
    self.buy_num = num
    self.buy_num = math.floor(self.buy_num)

    self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
        {self.buy_str, "new_common", 22},
        {tostring(self.buy_num), "new_common", 22},
        {"/" .. tostring(self.can_buy_num), "new_common", 22}
    ))

    local total_price = self.price * self.buy_num
    self.labels_price:SetIndex(0)
    self.labels_price:GetControlByIndex(0):SetTextStr(tostring(total_price))
end

return FeatsActBuyView