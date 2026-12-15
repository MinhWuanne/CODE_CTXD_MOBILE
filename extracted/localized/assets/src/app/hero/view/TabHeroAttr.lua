local TabHeroAttr = class("TabHeroAttr")


function TabHeroAttr:ctor(ui)
    if not self.ui then
        self.champId = -1
        self.heroData = nil
        self.soldierData = nil
        self.initHeroTopCtrl = false
        self.preview = false

        self.ui = ui
        self.page = wolf.UnitUIMgr:GetUINode(self.ui, "page_attr")

        self.heroData = Config.GetData("hero")
        self.soldierData = Config.GetData("soldier")
    end
end

-- @preview:是否来自招募界面
function TabHeroAttr:Start(champId, heroDef, preview)
    self.ui:Hide()
    self.champId = champId
    self.heroDef = heroDef
    self.preview = preview
    if not heroDef then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.heroDef = (require "src.app.drawCard.data.HeroDef").new()
                self.heroDef:SetData(recv_data.data)
                self.ui:Show()
                self:UpdateUI(champId)
            end
        end
        Network.Send_A("hero@getAttr", {["champId"] = champId}, Recv)
    else
        self.ui:Show()
        self:UpdateUI(champId)
    end
end

function TabHeroAttr:Over()
    if self.ui then
        self.ui:Hide()
        if self.initHeroTopCtrl == true and HeroMgr.heroTopCtrl then
            HeroMgr.heroTopCtrl:Over()
            HeroMgr.heroTopCtrl = nil
            self.initHeroTopCtrl = false
            self.ui = nil
        end
        if self.preview then
            self.ui = nil
            self.preview = false
        end
    end
end

function TabHeroAttr:UpdateUI(champId)
    if self.champId ~= champId or not self.ui:IsVisible() then return end

    self.page:ClearPage()
    local attr = self:GeneralSoldierAttr()
    self.page:AddPage(attr)

    -- local solo_skill = self:GeneralSoloSkill()
    -- self.page:AddPage(solo_skill)

    local soldier_locate = self:GenerateSoldierLocate(champId)
    self.page:AddPage(soldier_locate)

    local skill_intro = self:GenerateSkillIntro()
    self.page:AddPage(skill_intro)

    local soldier_fate = self:GenerateSoldierFate()
    self.page:AddPage(soldier_fate)

    local soldier_setting = self:GenerateSoldierSetting()
    self.page:AddPage(soldier_setting)

    -- local soldier_feature = self:GenerateSoldierFeature(self.heroDef.soldier_id)
    -- self.page:AddPage(soldier_feature)

end

function TabHeroAttr:GeneralSoldierAttr()
    local soldier_attr = wolf.UnitUIMgr:CreateUITemplate("panel_soldier_attr", true)
    local panel_attr_name = wolf.UnitUIMgr:GetUINode(soldier_attr, "panel_attr_name")
    local panel_attr_num = wolf.UnitUIMgr:GetUINode(soldier_attr, "panel_attr_num")
    local title_name = wolf.UnitUIMgr:GetUINode(soldier_attr, "img_title/lbl_title")
    title_name:SetTextStr("equip_attr")

    local _tAttrIcon = {["lv"] = "dengji", ["att"] = "att",
                        ["def"] = "def", ["maxHp"] = "maxHp"}

    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "icon_" .. k .. "/img_icon"):SetImageInfo("common_icon_" .. v)
    end

    -- local panel_star = wolf.UnitUIMgr:GetUINode(panel_attr_num, "panel_star")
    local label_lv = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_lv_num")
    local label_att = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_att_num")
    local label_hp = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_hp_num")
    local label_aptitude = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_aptitude_num")
    local label_def = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_def_num")
    
    -- Utils.ShowStar(panel_star, self.heroDef.star, false)
    label_lv:SetTextStr(self.heroDef.lv)
    label_att:SetTextStr(self.heroDef.att)
    label_hp:SetTextStr(self.heroDef.hp_max)
    -- label_aptitude:SetTextStr(Utils.GetAptitudeString(self.heroDef.aptitude))
    label_def:SetTextStr(self.heroDef.def)

    local btn = wolf.UnitUIMgr:GetUINode(soldier_attr, "btn_detail")
    local function AttrDetail()
        if not HeroMgr.heroTopCtrl then
            self.initHeroTopCtrl = true
            HeroMgr.heroTopCtrl = require("src.app.hero.ctrl.HeroTopCtrl").new()
            HeroMgr.heroTopCtrl:Start()
        end
        HeroMgr.heroTopCtrl:ShowHeroAttrDetail(self.heroDef)
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, AttrDetail)

    return soldier_attr
end

function TabHeroAttr:GeneralSoloSkill()
    local solo_title = UIHelper.GenerateAttrTitle("soldier_solo_skill")

    local panel_label_format = wolf.UnitUIMgr:CreateUITemplate("panel_label_format", true)
    local attr_name = wolf.UnitUIMgr:GetUINode(panel_label_format, "attr_name")
    local attr_content = wolf.UnitUIMgr:GetUINode(panel_label_format, "attr_content")

    local skill_name = ""
    local skill_intro = "common_word_none"
    for k, skillDef in ipairs(self.heroDef.skill_array) do
        if skillDef.type == 4 then
            skill_name = skillDef.name
            skill_intro = skillDef.intro
            break
        end
    end

    attr_name:SetTextStr(skill_name)
    UIHelper.SetUISize(attr_name, attr_name:GetContentSize().x)
    attr_content:SetLocalPos(cc.p(attr_name:GetLocalPos().x+attr_name:GetContentSize().x+2, attr_name:GetLocalPos().y))

    local w = 620 - (attr_name:GetContentSize().x+2)
    local richtext = UIHelper.CreateRichText2(w, {skill_intro, "new_common2_24", 22})
    local rich_size = richtext:GetSize()
    UIHelper.SetUISize(panel_label_format, nil, rich_size.y + 20)
    panel_label_format:AddChild(richtext)
    panel_label_format:SetLocalPos(cc.p(panel_label_format:GetLocalPos().x, panel_label_format:GetLocalPos().y - rich_size.y + 34))
    attr_name:SetLocalPos(cc.p(attr_name:GetLocalPos().x, attr_name:GetLocalPos().y + 2*(rich_size.y-34+10)))
    richtext:SetLocalPos(cc.p(attr_content:GetLocalPos().x, attr_content:GetLocalPos().y + rich_size.y - 34 + 10))

    local solo_skill = UIHelper.InitWithSize({solo_title, panel_label_format}, nil, 0, 0, 0, 0)

    return solo_skill
end

function TabHeroAttr:GenerateSoldierLocate()
    local locate_title = UIHelper.GenerateAttrTitle("draw_card_details_hero_feature")

    -- local str_locate = ""
    -- for _, hero_data in pairs(self.heroData) do
    --     if tonumber(hero_data.id) == self.heroDef.hero_id then
    --         str_locate = hero_data.extra_intro
    --         break
    --     end
    -- end
    local str_locate = Config.tHERO_ID[tostring(self.heroDef.hero_id)]["extra_intro"]

    local panel_label_format = wolf.UnitUIMgr:CreateUITemplate("panel_label_format", true)
    local attr_name = wolf.UnitUIMgr:GetUINode(panel_label_format, "attr_name")
    local attr_content = wolf.UnitUIMgr:GetUINode(panel_label_format, "attr_content")
    attr_name:SetTextStr(str_locate)
    local size = attr_name:GetContentSize()
    local w = math.min(size.x, 620)
    UIHelper.SetUISize(attr_name, w, math.ceil(size.x/w)*size.y)
    attr_name:SetTextStr(str_locate)
    attr_name:SetLocalPos(cc.p(attr_name:GetLocalPos().x, attr_name:GetLocalPos().y-math.ceil(size.x/w-1)*size.y))

    local soldier_locate = UIHelper.InitWithSize({locate_title, panel_label_format}, nil, 0, 0, 0, 0)

    return soldier_locate
end

function TabHeroAttr:GenerateSoldierFate()
    local list = {}
    local fate_title = UIHelper.GenerateAttrTitle("soldier_fate")
    table.insert(list, fate_title)
    
    local fates = self.heroDef.links

    for _, data in pairs(fates) do
        local name = data.name
        local info = data.intro
        --
        local richText = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
        local __size = UIHelper.CalcSizeRichText(name..info, 622)
        UIHelper.SetUISize(richText, 622, __size.y+10)
        richText:SetTextStr(name..info)
        richText:SetLocalPos(cc.p(12, 0))
        table.insert(list, richText)
    end

    local soldier_fate = UIHelper.InitWithSize(list, nil, 0, 0, 0, 10)

    return soldier_fate
end

function TabHeroAttr:GenerateSkillIntro()
    local skill_intro = wolf.UnitUIMgr:CreateUITemplate("soldier_skill_intro", true)
    local title = wolf.UnitUIMgr:GetUINode(skill_intro, "soldier_attr_title/lbl_title")
    title:SetTextStr("soldier_skill_intro")

    local function Callback()
        for i = 1, 3 do
            local skill_def = self.heroDef.skill_array[i]
            local skill_icon = wolf.UnitUIMgr:GetUINode(skill_intro, "panel_skill/" .. i)
            if skill_def and skill_icon then
                local skill_item = wolf.UnitUIMgr:GetUINode(skill_icon, "solider_skill_icon/common_item_90")

                local con_up = wolf.UnitUIMgr:GetUINode(skill_icon, "con_up")
                local name = wolf.UnitUIMgr:GetUINode(skill_icon, "label_name")
                name:SetTextStr(skill_def.name)

                if not skill_def.activity then
                    con_up:SetIndex(0)
                    local label_lock = wolf.UnitUIMgr:GetUINode(con_up, "panel_lock/label_lock")
                    local str = Utils.GetString("hero_upgrade_quality_gifts_active")
                    local quality_str = Utils.GetString(Utils.GetQualityColorName(skill_def.activeLevel+1, true))
                    label_lock:SetTextStr(string.format(str, skill_def.activeLevel))
                else
                    con_up:SetIndex(1)
                    local lv = wolf.UnitUIMgr:GetUINode(con_up, "label_lv")
                    lv:SetTextStr("hero_upgrade_quality_already_active")
                end
                
                skill_icon:Show()
                skill_def.champ_id = self.champId
                UIicon.SetItem(skill_item, UIicon.SoliderAttrSkillData(skill_def))
            end
        end
    end
    Callback()    

    return skill_intro
end

function TabHeroAttr:GenerateSoldierSetting()
    local setting_title = UIHelper.GenerateAttrTitle("soldier_setting_intro")

    -- local str_setting = ""
    -- for _, hero_data in pairs(self.heroData) do
    --     if tonumber(hero_data.id) == self.heroDef.hero_id then
    --         str_setting = hero_data.intro
    --         break
    --     end
    -- end
    local str_setting = Config.tHERO_ID[tostring(self.heroDef.hero_id)]["intro"]

    local richtext = UIHelper.CreateRichText2(620, {str_setting, "new_common2_24"})
    richtext:SetLocalDeltaPos(cc.p(12, 0))

    local soldier_setting = UIHelper.InitWithSize({setting_title, richtext})

    return soldier_setting
end

function TabHeroAttr:GenerateSoldierFeature(soldier_id)
    local setting_feature = UIHelper.GenerateAttrTitle("draw_card_details_soldier_info")

    local str_feature = ""
    for _, v in pairs(self.soldierData) do
        if tonumber(v.id) == soldier_id then
            str_feature = v.intro
            break
        end
    end

    local richtext = UIHelper.CreateRichText2(620, {str_feature, "ui_content", 22})
    richtext:SetLocalDeltaPos(cc.p(12, 0))

    local soldier_feature = UIHelper.InitWithSize({setting_feature, richtext})

    return soldier_feature
end

return TabHeroAttr