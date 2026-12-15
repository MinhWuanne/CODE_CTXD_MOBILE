local SuitsView = class("SuitsView")

function SuitsView:ctor(ui)
    self.ui = ui
    --
    self.lockLimit = 4
    self.decoPos = -1
    self.tab_idx = -1
    self.heroVid = HeroMgr.heroVid_NONE
    self.herosID = nil
    self.decoListID = nil
    self.heroList = nil
    self.decoList = nil
    self.select_list = {[1]=-1}
    self.DecoStatus = {NONE = 1, HAVE = 2, DRESS = 3}
    self.decoIconList = {}
    self._tTabView = {}
    self._tTabFile = {"TabSuitsAttr", "TabSuitsLv", "TabSuitsStar", "TabSuitsInherit", }
    --
    self.panel_suits = wolf.UnitUIMgr:GetUINode(self.ui, "panel_suits")
    self.panel_tab   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.con_deco    = wolf.UnitUIMgr:GetUINode(self.ui, "con_deco")
    self.panel_effects = wolf.UnitUIMgr:GetUINode(self.ui, "panel_effects")
    self.img_hero    = wolf.UnitUIMgr:GetUINode(self.ui, "clip/img_hero")
    self.lbl_title   = wolf.UnitUIMgr:GetUINode(self.ui, "img_name_bg/label")
    self.btn_jump    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_jump")
    self.btn_left    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    self.btn_right   = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    --
    self.tmp_deco    = wolf.UnitUIMgr:GetUINode(self.panel_effects, "tmp_deco")

    local tabText = {"suits_tab_info_1", "suits_tab_info_2", "suits_tab_info_3", "suits_tab_info_4"}
    self.tabs, self.tab_items, self.page = UITab.MakeTabVerR(self.panel_tab, 108, 469, tabText)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event)
        self:SwitchTabs(event)
    end)
    UIbtn.MakeBtn(self.btn_jump, "suits_attr_info_13", function()
        PageMgr.OpenMgr("DecoSetsMgr", Common.Pack(self.heroVid))
    end)
    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchHero("PREV")
    end)
    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchHero("NEXT")
    end)
    --
    if not self.decoAttrDetail then
        self.decoAttrDetail = require("src.app.suits.view.SuitDecoDetailAttr").new()
        self.decoAttrDetail:Start()
        self.decoAttrDetail:SetParent(self.ui)
        self.decoAttrDetail:SetPos(cc.p(-360, -631))
    end
    --
    self.tmp_deco:Hide()
    self.ui:Hide()
end

function SuitsView:Start(heroVid, pos, tab_idx)
    self.heroVid = heroVid
    self.decoPos = pos
    self.tab_idx = tab_idx or SuitsMgr.TAB_IDX.Attr
    --
    AppUser.AddPush("push@setActivation", "SuitsView", function(pushData) self:PushFunc(pushData) end)
    --
    self:RequestHeroList()
end

function SuitsView:Over()
    AppUser.RemovePush("push@setActivation", "SuitsView")
    DoEvent.RemoveEvent(Evt.Evt_Heros_List, self.herosID)
    DoEvent.RemoveEvent(Evt.Evt_Suits_Deco_List, self.decoListID)
    --
    for _, view in pairs(self._tTabView) do
        view:Over()
    end
    self._tTabView = {}
    self.decoAttrDetail:Over()
    self.ui:Hide()
end

function SuitsView:JudgeLockStatus()
    if self.decoList[self.decoPos].info.quality < self.lockLimit then
        UnLockMgr.AddLockMark(self.tabs:GetTabControl(SuitsMgr.TAB_IDX.Star), SuitsMgr.TAB_IDX.Star, UnLockMgr.RT)
        if self.tabs:GetTab() == SuitsMgr.TAB_IDX.Star then
            self.tabs:SetTab(SuitsMgr.TAB_IDX.Attr)
        end
    else
        UnLockMgr.RemoveLockMark(self.tabs:GetTabControl(SuitsMgr.TAB_IDX.Star), SuitsMgr.TAB_IDX.Star)
    end
end

function SuitsView:UpdateUI()
    self.tabs:InitTab(self.tab_idx)
    self:UpdateDecoList()
    --
    self.decoAttrDetail:SetUI(self.heroVid)
    --
    self.heroDef = SuitsMgr.heroCtrl:GetHeroDefByVid(self.heroVid)
    self.img_hero:SetImageInfo(self.heroDef.pic)
    self.img_hero:SetLocalPos(HeroConfig.GetPos(self.heroDef.champ_id, HeroConfig.TARGET.CircleCard))
end

function SuitsView:UpdateDecoList()
    for i = 1, 6 do
        self:UpdateDeco(i)
    end
end

function SuitsView:UpdateDeco(pos)
    local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_suits, tostring(pos))
    --
    local status = SuitsMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, pos)
    local function PlusFunc()
        self:ShowDecoSelectView(pos)
    end
    local function ClickFunc()
        self.decoIconList[self.decoPos]:SelectItem(false)
        self.decoPos = pos
        self.decoIconList[self.decoPos]:SelectItem(true)
        self:JudgeLockStatus()
        self.tabs:InitTab(self.tab_idx)
    end
    if not self.decoIconList[pos] then
        self.decoIconList[pos] = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
    end
    local info = self.decoList[pos].info
    self.decoIconList[pos]:Start(info, pos, status, PlusFunc, ClickFunc)
    if -1 ~= self.decoPos and self.decoPos == pos and 3 == status then
        self.decoIconList[pos]:SelectItem(true)
        self:JudgeLockStatus()
    else
        self.decoIconList[pos]:SelectItem(false)
    end
end

function SuitsView:SwitchTabs(event)
    local index = event:GetData_int()
    if 3 ~= SuitsMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, self.decoPos) and index ~= SuitsMgr.TAB_IDX.Attr then
        MessageInfo.ShowMsgError("suits_attr_info_6")
        UnLockMgr.RemoveLockMark(self.tabs:GetTabControl(SuitsMgr.TAB_IDX.Star), SuitsMgr.TAB_IDX.Star)
        self.tabs:SetTab(SuitsMgr.TAB_IDX.Attr)
    elseif 3 == SuitsMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, self.decoPos) and self.decoList[self.decoPos].info.quality < self.lockLimit and index == SuitsMgr.TAB_IDX.Star then
        MessageInfo.ShowMsgError("suits_attr_info_12")
        self.tabs:SetTab(self.tabs:GetLastTab())
    else
        self.tab_idx = index
        local tab_panel = self.con_deco:GetControlByIndex(index)
        self.con_deco:SetIndex(index)
        local prePath = "src.app.suits.view."
        for i = 1, #self._tTabFile do
            if i == self.tab_idx+1 then
                if not self._tTabView[i] then
                    local tab_view = require(prePath .. self._tTabFile[i]).new(tab_panel)
                    self._tTabView[i] = tab_view
                end
                self._tTabView[i]:Start(self.heroVid, self.decoPos)
            else
                if self._tTabView[i] then
                    self._tTabView[i]:Over()
                end
            end
        end
        self:UpdateTabTitle(index+1)
    end
end

function SuitsView:UpdateTabTitle(idx)
    self.lbl_title:SetTextStr("suits_tab_info_"..idx)
end

function SuitsView:ShowDecoSelectView(pos)
    local function ConfirmFunc(selectList)
        self.select_list = selectList
        if -1 ~= self.select_list[1] then
            local info = self:GetSelectDecoInfo(self.select_list[1])
            SuitsMgr.DressDeco(info, self.heroVid, pos, function(setType, isAchive)
                self.select_list = {[1]=-1}
                if -1 ~= self.decoPos then
                    self.decoIconList[self.decoPos]:SelectItem(false)
                end
                if isAchive then
                    self:RunSuitsEff(setType)
                end
                self.decoPos = pos
                self:UpdateDeco(pos)
                self.tabs:InitTab(self.tab_idx)
                PageMgr.CloseView()
            end)
        else
            PageMgr.CloseView()
        end
    end
    SuitsMgr.GetCanLoadDeco(pos, function(decoTypeList, decoList)
        self.decoTypeList = decoTypeList
        self.decoDressList = decoList
        PageMgr.OpenView("src.app.suits.view.SuitDecoSelectView", Common.Pack(
            decoTypeList,
            decoList,
            1,
            self.select_list,
            1,
            "suits_deco_select_info_1",
            ConfirmFunc))
    end)
end

function SuitsView:GetSelectDecoInfo(vid)
    for _, _tInfo in pairs(self.decoDressList) do
        for _, info in ipairs(_tInfo) do
            if info.bagVid == vid then
                return info
            end
        end
    end
end

function SuitsView:SwitchHero(tag)
    if "PREV" == tag then
        self.idx = self.idx - 1
    elseif "NEXT" == tag then
        self.idx = self.idx + 1
    end
    self:SetBtnStatus()
    if 0 < self.idx and #self.heroList >= self.idx then
        local hero_def = self.heroList[self.idx]
        self.heroVid = hero_def.hero_vid
        self.decoPos = nil
        self:RequestDecorationList(self.heroVid)
    end
end

function SuitsView:SetBtnStatus()
    if self.idx <= 1 then
        self.btn_left:SetUIState(false)
        self.btn_right:SetUIState(true)
    elseif self.idx >= #self.heroList then
        self.btn_left:SetUIState(true)
        self.btn_right:SetUIState(false)
    else
        self.btn_left:SetUIState(true)
        self.btn_right:SetUIState(true)
    end
end

function SuitsView:RunSuitsEff(setType)
    local function PerformWithDelay(node, delay, callfunc)
        local delaytime = wolf.DoDelayTime:Create(delay)
        local callback = wolf.DoCallFunc:Create(callfunc)
        local sq = wolf.DoSequence:Create(delaytime, callback)
        node:RunAction(sq)
    end
    local function TintCircle(node, callfunc)
        node:Show()
        node:SetLocalAlpha(0)
        local fadein1 = wolf.DoFadeIn:Create(0.1)
        local fadeout1 = wolf.DoFadeOut:Create(0.1)
        local delay1 = wolf.DoDelayTime:Create(0.15)
        local fadein2 = wolf.DoFadeIn:Create(0.1)
        local fadeout2 = wolf.DoFadeOut:Create(0.1)
        local delay2 = wolf.DoDelayTime:Create(0.15)
        local fadein3 = wolf.DoFadeIn:Create(0.1)
        local fadeout3 = wolf.DoFadeOut:Create(0.1)
        local callback = wolf.DoCallFunc:Create(callfunc)
        local sq = wolf.DoSequence:Create(fadein1, fadeout1, delay1, fadein2, fadeout2, fadein3, fadeout3, callback)
        node:RunAction(sq)
    end
    --
    local img_liangshan = wolf.UnitUIMgr:GetUINode(self.panel_effects, "img_liangshan")
    local img_particle = wolf.UnitUIMgr:GetUINode(self.panel_effects, "img_particle")
    for i = 1, 6 do
        local status = SuitsMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, i)
        local decoInfo = SuitsMgr.decoListCtrl:GetDecoInfo(self.heroVid, i)
        if 3 == status and decoInfo.setType == setType then
            local img_shandian = wolf.UnitUIMgr:GetUINode(self.panel_effects, string.format("%d/img_shandian", i))
            local img_liuti = wolf.UnitUIMgr:GetUINode(self.panel_effects, string.format("%d/img_liuti", i))
            local img_zhuanquan = wolf.UnitUIMgr:GetUINode(self.panel_effects, string.format("%d/img_zhuanquan", i))
            --
            UIHelper.RunImageDB2(img_zhuanquan)
            PerformWithDelay(img_liangshan, 0.2, function() UIHelper.RunImageDB(img_liuti) end)
            PerformWithDelay(img_liangshan, 0.4, function() UIHelper.RunImageDB(img_shandian) end)
            PerformWithDelay(img_liangshan, 0.5, function() img_particle:Show() end)
            PerformWithDelay(img_liangshan, 1.2, function() TintCircle(img_liangshan, function()
                img_particle:Hide()
                img_liangshan:Hide()
            end) end)
        end
    end
end

-- 饰品列表
function SuitsView:RequestDecorationList(heroVid)
    local function RefreshUI(decoList)
        if not decoList then
            print("--- server error ---")
        else
            self.decoList = decoList
            if not self.decoPos then
                self.decoPos = SuitsMgr.decoListCtrl:GetFirstPosDressDeco(self.heroVid)
            end
            --
            self:UpdateUI()
            self.ui:Show()
        end
    end
    self.decoListID = DoEvent.RequestEvent(Evt.Evt_Suits_Deco_List, RefreshUI, heroVid)
end
-- 英雄列表
function SuitsView:RequestHeroList()
    local function RefreshUI(heros_cnt)
        if 0 == heros_cnt then
            print("--- server error ---")
        else
            self.heroList = SuitsMgr.heroCtrl:GetHerosList()
            if not self.heroVid then
                self.heroVid = self.heroList[1].hero_vid
            end
            self.idx = SuitsMgr.heroCtrl:GetHeroIdxByVid(self.heroVid)
            self:SetBtnStatus()
            --
            self:RequestDecorationList(self.heroVid)
        end
    end
    self.herosID = DoEvent.RequestEvent(Evt.Evt_Heros_List, RefreshUI)
end

function SuitsView:PushFunc(pushData)
    local name = pushData.data.name
    local num = pushData.data.num
    --
    local sub_title = string.format(Utils.GetString("suits_activity_info_3"), name, num)
    local _t_tips = {
        title = "suits_activity_info_2",
        sub_title = Utils.GenerateHtmlStr({sub_title, "new_zhanli", 24}),
        fightPower = ValueModify.GetValue(ValueModify.type.player_fight),
        fp_add = 0,
        attrs = nil,
        TipsType = 1,
        attr_pos = "suits_pt_1",
    }
    TipsMgr.AddTips(_t_tips)
end

return SuitsView