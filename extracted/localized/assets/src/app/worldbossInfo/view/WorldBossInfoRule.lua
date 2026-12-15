local WorldBossInfoRule = class("WorldBossInfoRule",require("src.app.common.view.UIDialogNew"))

WorldBossInfoRule.Constant = 
{
    MaxRule = 999, --规则的条数
    RuleContentPageWidth = 1080,
    RuleContentSize = 30,
}

--rule
function WorldBossInfoRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function WorldBossInfoRule:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("worldBossRank_rule_tltle")

    self:ShowRule()
end

function WorldBossInfoRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function WorldBossInfoRule:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, WorldBossInfoRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("worldBossRank_rule" .. i)
        if content == "worldBossRank_rule" .. i then
            break
        end
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", WorldBossInfoRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", WorldBossInfoRule.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, WorldBossInfoRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return WorldBossInfoRule