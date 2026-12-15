local RandomDiceView = class("RandomDiceView",require("src.app.common.view.UIDialogNew"))

function RandomDiceView:ctor(root)
    self.super.ctor(self, DialogType.tishi, true)

    self.ui = root
    self.ui:Show()
end

function RandomDiceView:Start(dice_num)
    self.super.Start(self, self.ui, "yysz_dice_desc1", false, nil, false, false)

    local img_dice = wolf.UnitUIMgr:GetUINode(self.ui, "img_bg/img_dice")
    img_dice:Hide()

    local img_action_dice = wolf.UnitUIMgr:GetUINode(self.ui, "img_bg/img_action_dice")
    img_action_dice:SetImageInfo("turn")

    self.super.SetBtn(self, nil, function ( ... )
        if img_dice:IsVisible() then
            PageMgr.CloseView()
            YunYouShenZhouMgr.ShowHeroRunAction()
        end
    end)

    local function CallBack(idx)
        img_action_dice:SetImageInfo("stop")
        img_dice:SetImageInfo("yysz_dice_"..dice_num)
        img_dice:Show()
    end
    Utils.Delay(CallBack, 1.0)
end

function RandomDiceView:Over()
    self.ui:Hide()
    self.super.Over(self)
end

return RandomDiceView