local MonthCardView = class("MonthCardView")

function MonthCardView:ctor(owner)
	self.owner = owner
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/month_activity.layout")
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_month")
    self.lbl_tips = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_tips")

    self.ui:Show()
end

function MonthCardView:Start(datas)
    self:Refresh(datas)
    ActivityMgr.SetTime()
end

function MonthCardView:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function MonthCardView:Refresh(datas)
	for i, data in ipairs(datas) do
        self:UpdateCard(data, i)
    end
    --
    if ProductLine.efunXM then
        self.lbl_tips:SetTextStr("activity_month_card_tips_hw")
    end
end

function MonthCardView:UpdateCard(data, idx)
    local card       = wolf.UnitUIMgr:GetUINode(self.ui, "card_" .. idx)
    local panel_btns = wolf.UnitUIMgr:GetUINode(card, "panel_btns")
    local lbl_reward = wolf.UnitUIMgr:GetUINode(card, "lbl_reward")
    local con_status = wolf.UnitUIMgr:GetUINode(card, "con_status")
    local lbl_title  = wolf.UnitUIMgr:GetUINode(card, "lbl_title")
    local img_recved = wolf.UnitUIMgr:GetUINode(panel_btns, "img_recved")
    local btn_get    = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_get")
    local btn_charge = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_charge")
    --
    img_recved:Hide()
    btn_get:Hide()
    btn_charge:Hide()
    UIbtn.MakeBtn(btn_get, "san_slg_ui_btn_lingqu", function()
        self.owner:TryToGetRewards(idx)
    end)
    UIbtn.MakeBtn(btn_charge, "san_slg_common_buy", function()
        PageMgr.OpenMgr("ChargeMgr")
    end)
    con_status:SetIndex(data.isActived and 1 or 0)
    lbl_reward:SetTextStr(string.format(Utils.GetString("activity_month_card_extra_diamod"), data.dailyDiamond))
    -- lbl_title:SetTextStr(string.format(Utils.GetString("activity_month_card_reward"), data.monthCardPrice))
    -- if 1 == idx then
    --     lbl_title:SetTextStr("activity_month_card_base")
    -- else
    --     lbl_title:SetTextStr("activity_month_card_advance")
    -- end
    lbl_title:SetTextStr(data.cardName)
    if data.isActived then
        local lbl_time = wolf.UnitUIMgr:GetUINode(con_status:GetControlByIndex(1), "lbl_time")
        lbl_time:SetTextStr(string.format(Utils.GetString("activity_month_card_surplus_days"), data.lastDays))
        img_recved:SetVisible(data.isReceiveDaily)
        btn_get:SetVisible(not data.isReceiveDaily)
    else
        btn_charge:Show()
        local lbl_unactive = wolf.UnitUIMgr:GetUINode(con_status:GetControlByIndex(0), "lbl_unactive")
        local lbl_time = wolf.UnitUIMgr:GetUINode(con_status:GetControlByIndex(0), "lbl_time")
        lbl_time:SetTextStr(string.format(Utils.GetString("activity_month_card_recv_days"), data.lastDays))
        lbl_unactive:SetTextStr(string.format(Utils.GetString("activity_month_card_avtive_condition"), data.currDiamond))
    end
end

return MonthCardView