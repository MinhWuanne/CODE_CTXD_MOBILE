local HeroQualityDetailsView = class("HeroQualityDetailsView", require "src.app.common.view.UIDialogNew")

function HeroQualityDetailsView:ctor(ui)
    self.ui = ui
    self.qualityBegin = 1
    self.page_content = wolf.UnitUIMgr:GetUINode(self.ui, "Page_content")
    self.super.ctor(self, DialogType.tishi)
end

function HeroQualityDetailsView:Start(hero_vid)
    if nil == self.ui then return end

    self.heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
    self.upgrade_quality_data = HeroMgr.heroQualityCtrl:GetHeroQualityData(hero_vid)
    local attribute_rewards = self.upgrade_quality_data.attribute_rewards
    local attribute_names = self.upgrade_quality_data.name
    local attribute_intros = self.upgrade_quality_data.intro

    self.page_content:ClearPage()
    local firstSection, sec_section = {}, {}
    local reached = false
    local beginLv = self:GetBeginQualityLv(self.heroDef.hero_id) -- 不同武将的其实qualityLv
    for qlv, attribute_intro in ipairs(attribute_intros) do
        if qlv <= self.upgrade_quality_data.max_quality and "" ~= attribute_intro then
            if self.heroDef.quality_lv > qlv then
                reached = true
            else
                reached = false
            end
            local first, second = self:GenerateHtmlStr(self.heroDef.aptitude, qlv, attribute_intro, attribute_names[qlv], reached)
            if qlv >= beginLv then
                table.insert(firstSection, first)
                table.insert(sec_section, second)
            end
        end
    end
    local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:Start(560, firstSection, sec_section)
    local node = rule:GetNode()
    self.page_content:AddPage(node)

    self.super.Start(self, self.ui, "hero_upgrade_quality_gifts_detail")
end

function HeroQualityDetailsView:Over()
    if nil == self.ui or not self.ui:IsVisible() then return end

    self.super.Over(self)
end

function HeroQualityDetailsView:GenerateHtmlStr(aptitude, quality_lv, attribute_intro, name, reached)
    local font1 = "new_common2_24"
    local font2 = "new_common2_24"
    if true == reached then
        font1 = "new_" .. Utils.GetColorByAptitude(aptitude)
        font2 = "new_common_24"
    end

    local string = ""
    local str_format = Utils.GetString("hero_upgrade_quality_gifts_detail_1")
    local active_text = ""
    if quality_lv == 0 then
        active_text = "    "
    else
        active_text = "+"..quality_lv
    end
    local fir_html = Utils.GenerateHtmlStr({string.format(str_format, active_text), font1, 24})
    local sec_html = Utils.GenerateOtherHtmlStr(
        string.format(Utils.GetString("hero_upgrade_quality_gifts_detail_2"), name, attribute_intro),
        {temp = font1, size = 24}, 
        {temp = font2, size = 24}
    )
    return fir_html, sec_html
end

function HeroQualityDetailsView:IsRedHero(id)
    return tonumber(Config.tHERO_ID[tostring(id)].aptitude) >= 6 and tonumber(Config.tHERO_ID[tostring(id)].aptitude) <= 8
end

function HeroQualityDetailsView:GetBeginQualityLv(id)
    if self:IsRedHero(id) then
        return 10
    else
        return 1
    end
end

return HeroQualityDetailsView