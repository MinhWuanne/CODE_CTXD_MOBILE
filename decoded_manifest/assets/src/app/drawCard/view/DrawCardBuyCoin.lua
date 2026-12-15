local DrawCardBuyCoin = class("DrawCardBuyCoin", require("src.app.common.view.UIDialogNew"))

function DrawCardBuyCoin:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.root = wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_buy_coin/root")

    local button_cancel = wolf.UnitUIMgr:GetUINode(self.root, "dialog/btn/ui_btn_blue")
    UIbtn.MakeBtn(button_cancel, "san_slg_common_cancel", function() self:_CancelBuy() end)
    local button_comfirm = wolf.UnitUIMgr:GetUINode(self.root, "dialog/btn/ui_btn_yellow")
    UIbtn.MakeBtn(button_comfirm, "san_slg_common_ok", function() self:_ComfirmBuy() end)

    self.callback = nil
end

function DrawCardBuyCoin:Start(times, num, call_back)
    self.super.Start(self, self.root, "emperor_ch_buy_time", true, true, false)

    self.root:Show()
    self.need_num = 0 - num
    --
    local rich_text = wolf.UnitUIMgr:GetUINode(self.root, "text/rich_text")
    if times == 1 then
        local msg_data = Common.DialogBox_Str("draw_card_buy_coin_tips_1", Common.DialogBox_pic(ResourceSign.diamond, self.need_num), Common.DialogBox_pic(ResourceSign.recruitCoin, self.need_num))
        rich_text:SetTextStr(msg_data)
    else
        local msg_data = Common.DialogBox_Str("draw_card_buy_coin_tips_10", Common.DialogBox_pic(ResourceSign.diamond, self.need_num), Common.DialogBox_pic(ResourceSign.recruitCoin, self.need_num))
        rich_text:SetTextStr(msg_data)
    end
    --
    local toggle_button = wolf.UnitUIMgr:GetUINode(self.root, "panel_tips/ToggleButton")
    toggle_button:SetStatus(0)
    toggle_button:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function()
        DrawCardMgr.ShowBuyCoinTips = true
    end)
    toggle_button:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function()
        DrawCardMgr.ShowBuyCoinTips = false
    end)
    --
    self.callback = call_back
end

function DrawCardBuyCoin:Over()
    self.root:Hide()

    self.super.Over(self)
end

function DrawCardBuyCoin:_CancelBuy()
    PageMgr.CloseView()
end

function DrawCardBuyCoin:_ComfirmBuy()
    Network.Send_A("buyRecruitCoin", {["num"] = self.need_num}, function (evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if self.callback ~= nil then
                self.callback()
            end
            --
            PageMgr.CloseView()
        end
    end)
end

return DrawCardBuyCoin
