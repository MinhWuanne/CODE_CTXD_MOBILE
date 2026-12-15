local ChariotMasterTipView = class("ChariotMasterTipView",require("src.app.common.view.UIDialogNew"))

ChariotMasterTipView.Constant = 
{
    MaxRule = 6, --规则的条数
    RuleContentPageWidth = 1080,
    RuleContentSize = 24,
}

--rule
function ChariotMasterTipView:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "page")
end

function ChariotMasterTipView:Start( tips,lv )
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("equip_refine_skill")
    self.lv = lv
    self:ShowTips(tips)
end

function ChariotMasterTipView:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function ChariotMasterTipView:ShowTips(tips)
    self.rule_page:ClearPage()
    
    for i = 1, #tips do
        local tip = tips[i]

        local temp1 = "new_common2"
        local temp2 = "new_common2"

        if tip.lv <= self.lv then
            temp1 = "new_zhanli"
            temp2 = "new_common"
        end

        local str = Utils.GenerateHtmlStr({"【"..tip.name.."】", temp1, ChariotMasterTipView.Constant.RuleContentSize},
            {tip.intro, temp2, ChariotMasterTipView.Constant.RuleContentSize},
            {string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_master_tip"),tip.lv), "new_green", ChariotMasterTipView.Constant.RuleContentSize}
            )
        local richText = UIHelper.CreateRichText(str, ChariotMasterTipView.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end

function ChariotMasterTipView:ClearDirty( )
    -- body
end

return ChariotMasterTipView