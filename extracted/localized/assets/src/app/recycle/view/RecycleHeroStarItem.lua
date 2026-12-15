local RecycleHeroStarItem = class("RecycleHeroStarItem", require "src.app.common.view.UIDialogNew")

function RecycleHeroStarItem:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.buy_num = 0
end

function RecycleHeroStarItem:Start(bagVid, item_info, price, cost_type, callback)

    print("bagVid ===== "..bagVid)
    print(item_info)


    self.bagVid = bagVid
    self.item_info = item_info
    self.cost_type = cost_type
    self.price = price
    self.callback = callback

    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/item_buy.layout")
    self.panel = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_item_buy/Panel_item_buy")

    self.pic_item = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Panel_pic/common_item_120")
    self.label_name = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Label_name")
    self.label_intro = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Label_intro")
    self.image_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Image_price")
    self.labels_price = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Labels_price") 

    self.lbl_num = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/lbl_num") 
    local ui_panel_slider = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/ui_panel_slider")
    Utils.Delay(function ()
        UIHelper.ShowSlide(ui_panel_slider, 1, self.item_info.num, function (num)
            self:SetBuyNum_(num)
        end)
    end, 0.1)

    self:UpdateUI_()

    self.super.Start(self, self.panel, "recycle_jiangxing_resolve_tip")
    self.super.SetBtn(self, "recycle_soul_resolve", function() self:ComfirmResolve() end)
end

function RecycleHeroStarItem:Over()
    self.super.Over(self)
end

function RecycleHeroStarItem:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
end

function RecycleHeroStarItem:UpdateUI_()
    UIicon.SetItem(self.pic_item, UIicon.RecycleJiangxingData(self.item_info))
    self.label_name:SetTextColor(Utils.GetQualityColor(self.item_info.quality))
    self.label_name:SetTextStr(self.item_info.name)
    self.label_intro:SetTextStr(Utils.GenerateHtmlStr(
            {self.item_info.intro, "new_common2_24", 25}
        ))
    UIicon.SetIcon(self.image_price, self.cost_type)
    wolf.UnitUIMgr:GetUINode(self.panel, "Panel_content/Label_price_text"):SetTextStr("recycle_jiangxing_resolve_single_obtain")
end

function RecycleHeroStarItem:SetBuyNum_(num)
    if not num then num = 1 end
    if num < 1 then num = 1 end
    self.buy_num = num

    if self.buy_num > self.item_info.num then
        MessageInfo.ShowMsgError("recycle_jiangxing_select_max_count")
        self.buy_num = self.item_info.num
    end

    self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
        {"recycle_soul_num", "new_common", 22},
        {tostring(self.buy_num), "new_common", 22},
        {"/" .. tostring(self.item_info.num), "new_common", 22}
    ))

    self:UpdatePriceLabel_()
end

function RecycleHeroStarItem:UpdatePriceLabel_()
    local total_price = self.price * self.buy_num

    self.labels_price:SetIndex(0)
    self.labels_price:GetControlByIndex(0):SetTextStr(tostring(total_price))
end

function RecycleHeroStarItem:ComfirmResolve()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            PageMgr.CloseStackView("RecycleHeroStarItem")
            RecycleMgr.heroStarCtrl:DeclineItemNumByVid(self.bagVid, self.buy_num)
            Utils.ShowRewards(recv_data.data)
            if self.callback then
                self.callback()
            end
        end
    end
    Network.Send_A("item@decompose", {bagVid = self.bagVid, num = self.buy_num}, Recv)
end

return RecycleHeroStarItem