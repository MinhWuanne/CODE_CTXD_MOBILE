local CelebrityActRule = class("CelebrityActRule",require("src.app.common.view.UIDialogNew"))

CelebrityActRule.Constant = 
{
    MaxRule = 3, --规则的条数
    RuleContentPageWidth = 900,
    RuleContentSize = 22,
}

--rule
function CelebrityActRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "page")
end

function CelebrityActRule:Start()
    self.super.Start(self, self.rule, true, true, true, true, false)
    self:SetTitle("activity_celebrity_rule_title")

    self:ShowRule()
end

function CelebrityActRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function CelebrityActRule:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, CelebrityActRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("activity_celebrity_rule" .. i)
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", CelebrityActRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", CelebrityActRule.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, CelebrityActRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return CelebrityActRule