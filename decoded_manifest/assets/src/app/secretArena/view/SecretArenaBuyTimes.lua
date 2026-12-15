local SecretArenaBuyTimes = class("SecretArenaBuyTimes", require("src.app.common.view.UIDialogNew"))

--购买挑战次数
function SecretArenaBuyTimes:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.ui = ui

    self.cost = 0

    local button_buy_1 = wolf.UnitUIMgr:GetUINode(self.ui, "dialog/btn/ui_btn_yellow")
    UIbtn.MakeBtn(button_buy_1, "emperor_ch_buy_time_1", function() self:BuyChallengeOnceTimes() end)
    local button_buy_5 = wolf.UnitUIMgr:GetUINode(self.ui, "dialog/btn/ui_btn_blue")
    UIbtn.MakeBtn(button_buy_5, "emperor_ch_buy_time_5", function() self:BuyChallengeFiveTimes() end)
end

function SecretArenaBuyTimes:Start(cost)
    self.super.Start(self, self.ui, "emperor_ch_buy_time", true, true, false)

    self.cost = cost

    local rich_text = wolf.UnitUIMgr:GetUINode(self.ui, "text/rich_text")
    local msg_data = Common.DialogBox_Str("emperor_buy_time_info", Common.DialogBox_pic(ResourceSign.diamond, self.cost))
    rich_text:SetTextStr(msg_data)

    self.ui:Show()
end

function SecretArenaBuyTimes:Over()
    self.ui:Hide()

    self.super.Over(self)
end

function SecretArenaBuyTimes:BuyChallengeOnceTimes()
    if self.cost > ValueModify.GetValue(ValueModify.type.diamond) then
        MessageInfo.ShowMsgError("san_slg_common_diamond_shortage")
    else
        CostLimitMgr.CostDiamond(CostLimitMgr.Type.EmperorCityChanllengeTimes, self.cost, function ( ... )
            SecretArenaMgr.AddChallengeTimes(1)
        end)
    end
end

function SecretArenaBuyTimes:BuyChallengeFiveTimes()
    if self.cost*5 > ValueModify.GetValue(ValueModify.type.diamond) then
        MessageInfo.ShowMsgError("san_slg_common_diamond_shortage")
    else
        CostLimitMgr.CostDiamond(CostLimitMgr.Type.EmperorCityChanllengeTimes, self.cost * 5, function ( ... )
            SecretArenaMgr.AddChallengeTimes(5)
        end)
    end
end

return SecretArenaBuyTimes
