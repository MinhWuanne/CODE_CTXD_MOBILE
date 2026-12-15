local CostLimitView = class("CostLimitView", require("src.app.common.view.UIDialogNew"))

function CostLimitView:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/buy_tips.layout", true)
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_buy_coin/root")

    local button_comfirm = wolf.UnitUIMgr:GetUINode(self.root, "dialog/ui_btn_yellow")
    UIbtn.MakeBtn(button_comfirm, "san_slg_common_ok", function() self:_ComfirmBuy() end)

    self.callback = nil
    self.ignore_tips = false
    self.has_comfirm = false
end

function CostLimitView:Start(cost_type, cost_number, callback)
    self.super.Start(self, self.root, nil, true, true, false, function() self:_CancelBuy() end)
    --
    self.root:Show()
    --
    if "number" == type(cost_type) then
        local msg_data = Common.DialogBox_Str("cost_limit_tips_info", Common.DialogBox_pic(ResourceSign.diamond, cost_number), Common.DialogBox_Str("cost_limit_info_" .. tostring(cost_type)))
        local rich_text = wolf.UnitUIMgr:GetUINode(self.root, "text/rich_text")
        rich_text:SetTextStr(msg_data)
    else
        self:SetCostMsgInfo(cost_type)
    end
    --
    local toggle_button = wolf.UnitUIMgr:GetUINode(self.root, "panel_tips/ToggleButton")
    toggle_button:SetStatus(0)
    toggle_button:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function()
        self.ignore_tips = false
    end)
    toggle_button:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function()
        self.ignore_tips = true
    end)
    --
    self.callback = callback
end

function CostLimitView:ShowOver()
    GuideMgr.CheckShow()
end

function CostLimitView:Over()
    self.root:Hide()

    self.super.Over(self)

    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/buy_tips.layout")
end

function CostLimitView:OnHideOver()
    -- 延迟调用回调
    if self.callback ~= nil then
        self.callback(self.has_comfirm, self.ignore_tips)
        self.callback = nil
    end
end

function CostLimitView:OverUI()
    self.callback = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/buy_tips.layout")
end

function CostLimitView:SetCostMsgInfo(msg_data)
    local rich_text = wolf.UnitUIMgr:GetUINode(self.root, "text/rich_text")
    rich_text:SetTextStr(msg_data)
end

function CostLimitView:_CancelBuy()
end

function CostLimitView:_ComfirmBuy()
    self.has_comfirm = true

    PageMgr.CloseView()
end

function CostLimitView:GetBuyBtn()
    return wolf.UnitUIMgr:GetUINode(self.root, "dialog/ui_btn_yellow/btn")
end

return CostLimitView