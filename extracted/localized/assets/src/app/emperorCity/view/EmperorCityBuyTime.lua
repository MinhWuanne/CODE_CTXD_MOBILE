local EmperorCityBuyTime = class("EmperorCityBuyTime", require("src.app.common.view.UIDialogNew"))

--购买挑战次数
function EmperorCityBuyTime:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.buy_challenge_time = wolf.UnitUIMgr:GetUINode(EmperorCityMgr.shop_ui_root, "Layout_buy_time/Panel")

    local rich_text = wolf.UnitUIMgr:GetUINode(self.buy_challenge_time, "text/rich_text")
    local msg_data = Common.DialogBox_Str("emperor_buy_time_info", Common.DialogBox_pic(ResourceSign.diamond, EmperorCityMgr.self_info.cost))
    rich_text:SetTextStr(msg_data)

    local button_buy_1 = wolf.UnitUIMgr:GetUINode(self.buy_challenge_time, "dialog/btn/ui_btn_yellow")
    UIbtn.MakeBtn(button_buy_1, "emperor_ch_buy_time_1", function() self:BuyChallengeOnceTimes() end)
    local button_buy_5 = wolf.UnitUIMgr:GetUINode(self.buy_challenge_time, "dialog/btn/ui_btn_blue")
    UIbtn.MakeBtn(button_buy_5, "emperor_ch_buy_time_5", function() self:BuyChallengeFiveTimes() end)
end

function EmperorCityBuyTime:Start()
    self.super.Start(self, self.buy_challenge_time, "emperor_ch_buy_time", true, true, false)

    self.buy_challenge_time:Show()
end

function EmperorCityBuyTime:Over()
    self.buy_challenge_time:Hide()

    self.super.Over(self)
end

function EmperorCityBuyTime:BuyChallengeOnceTimes()
    local str = ProductLine.UseNation == "Japan" and "cost_limit_tips_info_jp" or "cost_limit_tips_info"
    local msg_data = Common.DialogBox_Str(str, Common.DialogBox_pic(ResourceSign.diamond, EmperorCityMgr.self_info.cost), Common.DialogBox_Str("cost_limit_info_" .. tostring(CostLimitMgr.Type.EmperorCityChanllengeTimes)))
    CostLimitMgr.CostDiamond(msg_data, EmperorCityMgr.self_info.cost, function ( ... )
        EmperorCityMgr.SendBuyChallengeTime(1)
    end)
end

function EmperorCityBuyTime:BuyChallengeFiveTimes()
    local str = ProductLine.UseNation == "Japan" and "cost_limit_tips_info_jp" or "cost_limit_tips_info"
    local msg_data = Common.DialogBox_Str(str, Common.DialogBox_pic(ResourceSign.diamond, EmperorCityMgr.self_info.cost*5), Common.DialogBox_Str("cost_limit_info_" .. tostring(CostLimitMgr.Type.EmperorCityChanllengeTimes)))
    CostLimitMgr.CostDiamond(msg_data, EmperorCityMgr.self_info.cost * 5, function ( ... )
        EmperorCityMgr.SendBuyChallengeTime(5)
    end)
end

return EmperorCityBuyTime
