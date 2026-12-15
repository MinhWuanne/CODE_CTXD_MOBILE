local SuitDecoDetailAttr = class("SuitDecoDetailAttr")

function SuitDecoDetailAttr:ctor()
    self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_suits_detail_intro")

    self.ui:SetCreateRenderLayer(true)
    self.ui:SetRenderLayer(15)

    self.curIdx = 1
    self.maxIdx = 4
    self.attrAction = nil
    self.STATUS = {OPEN = 0, CLOSE = 1}

    self.con_arrow = wolf.UnitUIMgr:GetUINode(self.ui, "con_arrow")
    self.lbl_title = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")
    self.panel_attr= wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr")
    self.page_suits= wolf.UnitUIMgr:GetUINode(self.ui, "page_suits")
    self.panel_intro= wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")
    self.panel_attr_intro= wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr_intro")
    self.btn_move  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_move")
    self.btn_left  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    self.page_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr, "page_attr")
    self.panel_suits = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_suits")
    self.page_intro = wolf.UnitUIMgr:GetUINode(self.panel_intro, "page_intro")
    self.page_attr_intro = wolf.UnitUIMgr:GetUINode(self.panel_attr_intro, "page_attr_intro")
    --
    self.btn_move:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:RunAttrAction(self.con_arrow:GetIndex() == 0 and "Open" or "Close")
    end)
    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchDir("LEFT")
    end)
    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchDir("RIGHT")
    end)
end

function SuitDecoDetailAttr:Start()
end

function SuitDecoDetailAttr:Over()
    if self.attrAction then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.attrAction)
        self.attrAction = nil
    end
    --
    self.ui:LeaveParent()
    self.ui:UnActive()
end

function SuitDecoDetailAttr:SetUI(heroVid)
    self.heroVid = heroVid
    --
    self:SwitchDir()
    self:UpdateUI()
end

function SuitDecoDetailAttr:UpdateUI()
    --
    self.panel_attr:Hide()
    self.page_suits:Hide()
    self.panel_intro:Hide()
    self.panel_attr_intro:Hide()
    --
    if 1 == self.curIdx then
        self:UpdateAttr()
    elseif 2 == self.curIdx then
        self:UpdateSuits()
    elseif 3 == self.curIdx then
        self:UpdateIntro()
    elseif 4 == self.curIdx then
        self:UpdateAttrIntro()
    end
end

function SuitDecoDetailAttr:UpdateAttr()
    self.panel_attr:Show()
    --
    local function Callback(list)
        self.page_attr:ClearPage()
        local thtml_str = {}
        for _, str in ipairs(list) do
            local html_str = Utils.GenerateHtmlStr({str, "new_common", 24})
            table.insert(thtml_str, html_str)
        end
        local rule = require("src.app.hero.view.CommonRuleIntro").new()
        rule:SetParams(nil, nil, "Center")
        rule:Start(700, thtml_str)
        local node = rule:GetNode()
        self.page_attr:AddPage(node)
    end
    SuitsMgr.GetSuitsAttrComp(self.heroVid, Callback)
    --
    local function Callfunc(list)
        for _, info in ipairs(list) do
            local rich_text = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
            rich_text:SetTextStr(Utils.GenerateHtmlStr({info.intro, "new_common", 24}))
            UIHelper.SetUISize(rich_text, 700)
            local size = rich_text:GetRichText():GetContentSize()
            UIHelper.SetUISize(rich_text, nil, size.y+8)
            rich_text:GetRichText():SetHorAligment(1)
            self.page_attr:AddPage(rich_text)
        end
    end
    SuitsMgr.GetSuitsAttrs(self.heroVid, Callfunc)
end

function SuitDecoDetailAttr:UpdateSuits()
    self.page_suits:Show()
    --
    local list = nil
    if "HeroMgr" == PageMgr.GetCurMgrName() then
        list = HeroMgr.decoListCtrl:GetDressDecos(self.heroVid)
    elseif "SuitsMgr" == PageMgr.GetCurMgrName() then
        list = SuitsMgr.decoListCtrl:GetDressDecos(self.heroVid)
    end
    --
    self.page_suits:ClearPage()
    --
    local function SetSuits(list)
        for _, _tInfo in pairs(list) do
            local setType = _tInfo.type
            --
            self.page_suits:AddPage(10)
            if "SINGLE" == setType then
                local item = wolf.UnitUIMgr:CreateUITemplate("panel_suits_unactivate_item")
                for i = 1, 2 do
                    wolf.UnitUIMgr:GetUINode(item, tostring(i)):SetVisible(nil~=_tInfo.info[i])
                    if _tInfo.info[i] then
                        local btn = wolf.UnitUIMgr:GetUINode(item, string.format("%d/btn", i))
                        local lbl_name = wolf.UnitUIMgr:GetUINode(item, string.format("%d/icon_deco/lbl_name", i))
                        local icon_deco = wolf.UnitUIMgr:GetUINode(item, string.format("%d/icon_deco/panel_suits_decoration", i))
                        local deocItem = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
                        _tInfo.info[i].name = string.sub(_tInfo.info[i].name, 1, -4)
                        deocItem:Start(_tInfo.info[i], nil, 3)
                        lbl_name:SetTextStr(_tInfo.info[i].name)
                        --
                        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                            local data = UIicon.ActivityFestivalPropData(_tInfo.info[i])
                            data.type = 114
                            data.pos = cc.p(0, 0)
                            data.pic = string.sub(_tInfo.info[i].pic, 1, -2).."0"
                            data.intro = string.format("%s\n%s", _tInfo.info[i].twoSetIntro, _tInfo.info[i].fourSetIntro)
                            UIInfoTip.ShowItemTip(data)
                        end)
                    end
                end
                self.page_suits:AddPage(item)
            elseif "MORE" == setType then
                local item = wolf.UnitUIMgr:CreateUITemplate("panel_suits_activate_item")
                local btn = wolf.UnitUIMgr:GetUINode(item, "btn")
                local lbl_name = wolf.UnitUIMgr:GetUINode(item, "icon_deco/lbl_name")
                local icon_deco = wolf.UnitUIMgr:GetUINode(item, "icon_deco/panel_suits_decoration")
                local deocItem = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
                _tInfo.info[1].name = string.sub(_tInfo.info[1].name, 1, -4)
                deocItem:Start(_tInfo.info[1], nil, 3)
                lbl_name:SetTextStr(_tInfo.info[1].name)
                for i = 1, 2 do
                    wolf.UnitUIMgr:GetUINode(item, string.format("frame%d/lbl_cnt", i)):SetTextStr(string.format(Utils.GetString("suits_activity_info_1"), i*2))
                    wolf.UnitUIMgr:GetUINode(item, "frame"..i):SetUIState(false)
                end
                if _tInfo.info[1].fixedNum >= 2 then
                    wolf.UnitUIMgr:GetUINode(item, "frame1"):SetUIState(true)
                end
                if _tInfo.info[1].fixedNum >= 4 then
                    wolf.UnitUIMgr:GetUINode(item, "frame2"):SetUIState(true)
                end
                --
                btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                    local data = UIicon.ActivityFestivalPropData(_tInfo.info[1])
                    data.type = 114
                    data.pos = cc.p(0, 0)
                    data.pic = string.sub(_tInfo.info[1].pic, 1, -2).."0"
                    data.intro = string.format("%s\n%s", _tInfo.info[1].twoSetIntro, _tInfo.info[1].fourSetIntro)
                    UIInfoTip.ShowItemTip(data)
                end)
                self.page_suits:AddPage(item)
            end
        end
    end

    local function Callback(data)
        local list = {}
        local _t = {type = "", info = {}}
        for i, info in ipairs(data) do
            if info.fixedNum < 2 then
                _t.type = "SINGLE"
                table.insert(_t.info, info)
                if 2 == #_t.info or i == #data then
                    table.insert(list, _t)
                    _t = {type = "", info = {}}
                end
            else
                _t.type = "MORE"
                table.insert(_t.info, info)
                table.insert(list, _t)
                _t = {type = "", info = {}}
            end
        end
        --
        SetSuits(list)
    end
    SuitsMgr.GetSuitsActivateInfo(self.heroVid, Callback)
end

function SuitDecoDetailAttr:UpdateIntro()
    self.panel_intro:Show()
    --
    for i = 1, 6 do
        local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_suits, string.format("%d/panel_suits_decoration", i))
        local deocItem = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
        deocItem:Start(nil, i, 1)
    end
    --
    self.page_intro:ClearPage()
    local first, second = self:GetIntro()
    local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:SetParams(0)
    rule:Start(400, first, second)
    local node = rule:GetNode()
    self.page_intro:AddPage(node)
end

function SuitDecoDetailAttr:UpdateAttrIntro()
    self.panel_attr_intro:Show()
    --
    self.page_attr_intro:ClearPage()
    local cnt = 6
    local thtml_str = {}
    for i = 1, 6 do
        local html_str = Utils.GenerateHtmlStr({"suits_deco_attr_intro_"..i, "new_common", 24})
        table.insert(thtml_str, html_str)
    end
    local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:SetParams(nil, nil, "Left")
    rule:Start(658, thtml_str)
    local node = rule:GetNode()
    self.page_attr_intro:AddPage(node)
end

function SuitDecoDetailAttr:GetIntro()
    local firstSection = {}
    local secondSection = {}
    local pre_fix = "suits_deco_pos_intro_"
    local rule_cnt = 6
    for i = 1, rule_cnt do  
        local str_rule = Utils.GetString(pre_fix .. i)
        local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("suits_deco_pos_idx"), Utils.GetString("san_slg_zn_num_"..i)), "new_common_24", 24})
        local second = Utils.GenerateHtmlStr({str_rule, "new_common_24", 24})
        table.insert(firstSection, first)
        table.insert(secondSection, second)
    end
    return firstSection, secondSection
end

function SuitDecoDetailAttr:SwitchDir(tag)
    local tmpIdx = self.curIdx
    if "LEFT" == tag then
        if tmpIdx > 1 then
            tmpIdx = tmpIdx - 1
        end
        self.btn_left:SetUIState(tmpIdx > 1)
        self.btn_right:SetUIState(tmpIdx < self.maxIdx)
    elseif "RIGHT" == tag then
        if tmpIdx < self.maxIdx then
            tmpIdx = tmpIdx + 1
        end
        self.btn_left:SetUIState(tmpIdx > 1)
        self.btn_right:SetUIState(tmpIdx < self.maxIdx)
    else
        self.btn_left:SetUIState(tmpIdx > 1)
        self.btn_right:SetUIState(tmpIdx < self.maxIdx)
    end
    self.curIdx = tmpIdx
    --
    self:UpdateUI()
end

function SuitDecoDetailAttr:RunAttrAction(tag)
    local dis = 289
    local delay = 0.5
    -- local dir = "Open" == tag and 1 or -1
    local dir = (self.con_arrow:GetIndex() == self.STATUS.OPEN) and 1 or -1
    local move = wolf.DoMoveBy:Create(delay, cc.p(0, dir*dis))
    local callback = wolf.DoCallFunc:Create(function()
        self:UpdateUI()
        self.con_arrow:SetIndex(1==dir and 1 or 0)
        self.attrAction = nil
    end)
    local sq = wolf.DoSequence:Create(move, callback)
    self.attrAction = self.ui:RunAction(sq)
end

-----

function SuitDecoDetailAttr:SetParent(parent)
    parent:AddChild(self.ui)
end

function SuitDecoDetailAttr:SetPos(pos)
    self.ui:SetLocalPos(pos)
end

return SuitDecoDetailAttr