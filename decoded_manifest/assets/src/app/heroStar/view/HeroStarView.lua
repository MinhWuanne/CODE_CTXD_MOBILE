local HeroStarView = class("HeroStarView")

function HeroStarView:ctor(ui)
    self.ui = ui

    self.attrAction = nil
    self.requestID = nil
    self.currScroll = 0
    self.sectionList = {}

    self.box        = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.btn_shop   = wolf.UnitUIMgr:GetUINode(self.ui, "btn_shop")
    self.btn_zxt    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_zxt")
    self.btn_left   = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    self.btn_right  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    self.panel_attr = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr")
    self.btn_attr   = wolf.UnitUIMgr:GetUINode(self.panel_attr, "btn")
    self.con_arrow  = wolf.UnitUIMgr:GetUINode(self.panel_attr, "con_arrow")
    self.page_attr  = wolf.UnitUIMgr:GetUINode(self.panel_attr, "page")
    --
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:SetBoxItem(evt) end)
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box, 300)
    --
    self.btn_attr:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:RunAttrAction(self.con_arrow:GetIndex() == 0 and "Open" or "Close", false)
        HeroStarMgr.GetAttrRewards(false, function(list) self:UpdateAttrActivate(list) end)
    end)
    --
    local function JumpShop()
        PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().HeroStarStore}))
    end
    self.btn_shop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, JumpShop)
    --
    local function JumpZXT()
        PageMgr.OpenMgr("AstrologyMgr")
    end
    self.btn_zxt:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, JumpZXT)
end

function HeroStarView:Start()
    self:RequestData()
    --
    UITitle.SetTitle("HeroStarMgr", "jiangxinglu.layout", 0, "title_heroStarRecord")
end

function HeroStarView:Over()
    if self.attrAction then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.attrAction)
        self.attrAction = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_HeroStar_List, self.requestID)
    self.requestID = nil
    self.ui:Hide()
end

function HeroStarView:Intent()
    self:RequestData(function()
        HeroStarMgr.GetAttrRewards(true, function(list)
            self:UpdateAttrActivate(list)
        end)
    end)
end

function HeroStarView:RequestData(callback)
    local function RefreshUI(list)
        if not list then
            print("--- server error ---")
        else
            self.sectionList = list
            self.box:SetItemNum(#self.sectionList)
            self.box:SetCurScroll(self.currScroll)
            if callback then
                callback()
            end
            self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_HeroStar_List, RefreshUI)    
end

function HeroStarView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.sectionList[index]
    --
    local btn        = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local panel_info = wolf.UnitUIMgr:GetUINode(btn, "panel_info")
    local name       = wolf.UnitUIMgr:GetUINode(panel_info, "name")
    local icon       = wolf.UnitUIMgr:GetUINode(panel_info, "icon")
    local bar        = wolf.UnitUIMgr:GetUINode(panel_info, "panel_exp/bar_bg/bar")
    local lbl_exp    = wolf.UnitUIMgr:GetUINode(panel_info, "panel_exp/bar_bg/lbl_exp")
    --
    name:SetTextStr(data.name)
    icon:SetImageInfo(data.pic)
    lbl_exp:SetTextStr(data.curr.."/"..data.sum)
    bar:SetPercentage(data.curr/data.sum, true)
    --
    if not data.opened then
        for i, reason in ipairs(data.notOpenedReason) do
            local limit = wolf.UnitUIMgr:GetUINode(panel_info, "limit_"..i)
            limit:SetVisible(not reason.opened)
            if 2 == i then
                limit:SetTextStr(reason.desc..HeroStarMgr.heroStarCtrl:GetPreUnLockLvCnt(data.section))
                wolf.UnitUIMgr:GetUINode(panel_info, "panel_exp"):SetVisible(reason.opened)
            elseif 1 == i then
                limit:SetTextTemplate(reason.opened and "new_ts1" or "new_ts4")
                limit:SetTextStr(reason.opened and "jiangxinglu_activate_cnt" or reason.desc..HeroStarMgr.heroStarCtrl:GetPreUnLockLvCnt(data.section))
            end
        end
    else
        wolf.UnitUIMgr:GetUINode(panel_info, "limit_1"):SetTextTemplate("new_ts1")
        wolf.UnitUIMgr:GetUINode(panel_info, "limit_1"):SetTextStr("jiangxinglu_activate_cnt")
        wolf.UnitUIMgr:GetUINode(panel_info, "limit_2"):SetVisible(false)
        wolf.UnitUIMgr:GetUINode(panel_info, "panel_exp"):SetVisible(true)
    end
    --
    local function JumpDetail()
        if data.opened then
            HeroStarMgr.attrActivateList = {}
            self:RunAttrAction("Close", true)
            self.currScroll = self.box:GetCurScroll()
            HeroStarMgr.ShowHeroStarDetail(data.section, data.lvs[1].lv, #data.lvs, function()
                -- self.box:RefreshItem()
                -- self:RequestData(function()
                --     HeroStarMgr.GetAttrRewards(true, function(list) self:UpdateAttrActivate(list) end)
                -- end)
            end)
        else
            for i, reason in ipairs(data.notOpenedReason) do
                if not reason.opened then
                    MessageInfo.ShowMsgError(reason.desc)
                    break
                end
            end
        end
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, JumpDetail)
end

function HeroStarView:UpdateAttrActivate(list)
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

function HeroStarView:RunAttrAction(tag, immediately)
    local dis = 289
    local delay = 0.5
    local dir = "Open" == tag and 1 or -1
    if immediately then
        if (dir == 1 and self.con_arrow:GetIndex() == 1) or (dir == -1 and self.con_arrow:GetIndex() == 0) then
            return
        else
            self.panel_attr:SetLocalDeltaPos(cc.p(0, dir*dis))
            self.con_arrow:SetIndex(1==dir and 1 or 0)
        end
    else
        local move = wolf.DoMoveBy:Create(delay, cc.p(0, dir*dis))
        local callback = wolf.DoCallFunc:Create(function()
            self.con_arrow:SetIndex(1==dir and 1 or 0)
            self.attrAction = nil
        end)
        local sq = wolf.DoSequence:Create(move, callback)
        self.attrAction = self.panel_attr:RunAction(sq)
    end
end

return HeroStarView