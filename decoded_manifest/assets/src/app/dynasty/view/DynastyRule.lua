local DynastyRule = class("DynastyRule",require("src.app.common.view.UIDialogNew"))

DynastyRule.Constant = 
{
    MaxRule = 5, --规则的条数
    RuleContentPageWidth = 800,
    RuleContentSize = 24,
}

--rule
function DynastyRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil
    local btn_stargazing = wolf.UnitUIMgr:GetUINode(self.rule, "btn_stargazing")
    UIbtn.MakeBtn(btn_stargazing, "nation_dynasty_rule_btn_name", function (  )
        PageMgr.CloseView()
        Utils.Delay(NationMgr.ShowDynastyStargazing,0.2)
    end)
    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "img_bg/page")
end

function DynastyRule:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("nation_dynasty_tip")

    self:ShowRule()
end

function DynastyRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

function DynastyRule:OnHideOver( )
    self.super.OnHideOver(self)
    self.rule:Hide()
end

--rule
function DynastyRule:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, DynastyRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("nation_dynasty_rule" .. i)
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", DynastyRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", DynastyRule.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, DynastyRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return DynastyRule