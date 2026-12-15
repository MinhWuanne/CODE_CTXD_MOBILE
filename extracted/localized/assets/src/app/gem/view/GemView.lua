local GemView = class("GemView")

function GemView:ctor(ui)
	self.ui = ui

    self.gemItemList = {}

    self.equipGemList = {}
    self.gemholes  = {}
    self.gemstones = {}
    self.tab_idx = GemMgr.TAB_INDEX.ATTR

    self.gemListID = nil
    self.select_list = {-1}

	self._tTabFile = {"TabGemAttr", "TabGemMerge"}
	self._tTabView = {}
	self.bagVid = nil
    self.STATUS = {OPEN = 0, CLOSE = 1}

	self.btn_left  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
	self.con	   = wolf.UnitUIMgr:GetUINode(self.ui, "con")
	self.panel_gems= wolf.UnitUIMgr:GetUINode(self.ui, "panel_gems")
	self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.lbl_title = wolf.UnitUIMgr:GetUINode(self.ui, "img_name_bg/label")
    self.icon_equip= wolf.UnitUIMgr:GetUINode(self.ui, "icon_equip")
    self.panel_stone_attrs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_stone_attrs")
    self.btn_move  = wolf.UnitUIMgr:GetUINode(self.panel_stone_attrs, "btn_move")
    self.page_attr = wolf.UnitUIMgr:GetUINode(self.panel_stone_attrs, "panel_attr/page_attr")
    self.con_arrow = wolf.UnitUIMgr:GetUINode(self.panel_stone_attrs, "con_arrow")

    local tabText = {"suits_tab_info_1", "suits_tab_info_2",}
    self.tabs, self.tab_items, self.page = UITab.MakeTabVerR(self.panel_tab, 108, 469, tabText)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event)
        self:SwitchTabs(event)
    end)
    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchEquip("PREV")
    end)
    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchEquip("NEXT")
    end)

    self.btn_move:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:RunAttrAction(self.con_arrow:GetIndex() == 0 and "Open" or "Close")
    end)
end

function GemView:Start(heroVid, bagVid, equipPos, gemPos)
    self.heroVid    = heroVid
    self.bagVid     = bagVid
    self.equipPos   = equipPos
    self.gemPos     = gemPos
    --
    self:GetEquipGemList(bagVid)
    self:GetGemInfo(heroVid)
end

function GemView:Over()
	self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Equip_Gem_List, self.gemListID)
    DoEvent.RemoveEvent(Evt.Evt_Equip_Gem_Info, self.gemInfoID)
end

-- 获取宝石孔及装备的宝石
function GemView:GetEquipGemList(bagVid, callback)
    local function RefreshUI(gemList)
        if not gemList then
            print("--- server error ---")
        else
            --
            self.gemholes  = gemList.gemholes
            self.gemstones = gemList.gemstones
            self:UpdateGemInfo()
            if callback then
                callback()
            end
        end
    end
    self.gemListID = DoEvent.RequestEvent(Evt.Evt_Equip_Gem_List, RefreshUI, bagVid)
end

-- 获得装备的宝石详细信息
function GemView:GetGemInfo(heroVid)
    local function RefreshUI(equipGemList)
        self.equipGemList = equipGemList
        self:UpdateEquipInfo()
        self.tabs:InitTab(self.tab_idx)
        self.ui:Show()
    end
    self.gemInfoID = DoEvent.RequestEvent(Evt.Evt_Equip_Gem_Info, RefreshUI, heroVid)    
end

function GemView:SwitchTabs(event)
    local index = event:GetData_int()
    local status = GemMgr.gemListCtrl:GetGemholeState(self.bagVid, self.gemPos)
    if GemMgr.TAB_INDEX.MERGE == index and GemMgr.GemItemStatus.DRESS ~= status then
        MessageInfo.ShowMsgError("gem_info_3")
        self.tabs:SetTab(GemMgr.TAB_INDEX.ATTR)
        return
    end
    self.tab_idx = index
    local tab_panel = self.con:GetControlByIndex(index)
    self.con:SetIndex(index)
    local prePath = "src.app.gem.view."
    for i = 1, #self._tTabFile do
        if i == self.tab_idx+1 then
            if not self._tTabView[i] then
                local tab_view = require(prePath .. self._tTabFile[i]).new(tab_panel)
                self._tTabView[i] = tab_view
            end
            self._tTabView[i]:Start(self.heroVid, self.bagVid, self.equipPos, self.gemPos)
        else
            if self._tTabView[i] then
                self._tTabView[i]:Over()
            end
        end
    end
    self:UpdateTabTitle(index+1)
end

function GemView:UpdateGemInfo()
    for i = 1, 6 do
        self:UpdateGem(i)
    end
end

function GemView:UpdateEquipInfo()
    -- self.idx, self.gemInfo = GemMgr.gemInfoCtrl:GetGemInfoByEquipPos(self.equipPos)
    self.idx, self.gemInfo = GemMgr.gemInfoCtrl:GetGemInfoByEquipVid(self.bagVid)
    UIicon.SetIcon(self.icon_equip, self.gemInfo.type, self.gemInfo.pic)
    self:SetBtnStatus()
end

function GemView:UpdateGem(pos)
    local icon_gem = wolf.UnitUIMgr:GetUINode(self.panel_gems, tostring(pos))
    --
    local status = GemMgr.gemListCtrl:GetGemholeState(self.bagVid, pos)
    local function PlusFunc()
        self:ShowGemSelectView(pos)
    end
    local function ClickFunc()
        self.gemItemList[self.gemPos]:SelectItem(false)
        self.gemPos = pos
        self.gemItemList[self.gemPos]:SelectItem(true)
        self.tabs:InitTab(self.tab_idx)
        if self.con_arrow:GetIndex() == self.STATUS.CLOSE then
            self:UpdateStoneAttrInfo()
        end
    end
    if not self.gemItemList[pos] then
        self.gemItemList[pos] = require("src.app.gem.view.GemItem").new(icon_gem)
    end
    local info = GemMgr.gemListCtrl:GetGemDefByPos(self.bagVid, pos)
    self.gemItemList[pos]:Start(info, pos, status, PlusFunc, ClickFunc)

    if -1 ~= self.gemPos and self.gemPos == pos and GemMgr.GemItemStatus.DRESS == status then
        self.gemItemList[pos]:SelectItem(true)
    else
        self.gemItemList[pos]:SelectItem(false)
    end
end

-- 宝石选择弹窗
function GemView:ShowGemSelectView(pos)
    local function Callback(gemTypeList, gemList)
        local function ConfirmFunc(selectList)
            self.select_list = selectList
            if -1 ~= self.select_list[1] then
                --
                self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
                local info = self:GetSelectGemInfo(gemList, self.select_list[1])
                GemMgr.DressStone(self.heroVid, self.bagVid, self.select_list[1], pos, function()
                    --
                    local tmp = info.itemInfo
                    tmp.lv = info.lv
                    tmp.gemstoneId = info.stoneId
                    tmp.pos = pos
                    GemMgr.gemListCtrl:LoadGem(self.bagVid, tmp)
                    --
                    self.select_list = {[1]=-1}
                    self:UpdateGem(pos)
                    self:GetGemInfo(self.heroVid)
                    PageMgr.CloseView()
                end)
            else
                PageMgr.CloseView()
            end
        end
        --
        PageMgr.OpenView("src.app.gem.view.GemSelectView", Common.Pack(gemTypeList, gemList, 1, self.select_list, 1, nil, ConfirmFunc))
    end
    --
    GemMgr.GemCanLoadStones(Callback)
end

function GemView:GetSelectGemInfo(gemList, bagVid)
    for _, _tInfo in pairs(gemList) do
        for _, info in ipairs(_tInfo) do
            if info.itemInfo.bagVid == bagVid then
                return info
            end
        end
    end
end

function GemView:UpdateTabTitle(idx)
    self.lbl_title:SetTextStr("suits_tab_info_"..idx)
end

function GemView:SwitchEquip(tag)
    if "PREV" == tag then
        self.idx = self.idx - 1
    elseif "NEXT" == tag then
        self.idx = self.idx + 1
    end
    self:SetBtnStatus()
    if 0 < self.idx and #self.equipGemList >= self.idx then
        self.gemInfo = GemMgr.gemInfoCtrl:GetGemInfoByIndex(self.idx)
        self.bagVid = self.gemInfo.equipVid
        self.equipPos = self.gemInfo.equipPos
        self:GetEquipGemList(self.bagVid, function()
            self.tabs:InitTab(self.tab_idx)
        end)
        self:UpdateEquipInfo()
    end
end

function GemView:SetBtnStatus()
    if #self.equipGemList == 1 then
        self.btn_left:SetUIState(false)
        self.btn_right:SetUIState(false)
    else
        if self.idx <= 1 then
            self.btn_left:SetUIState(false)
            self.btn_right:SetUIState(true)
        elseif self.idx >= #self.equipGemList then
            self.btn_left:SetUIState(true)
            self.btn_right:SetUIState(false)
        else
            self.btn_left:SetUIState(true)
            self.btn_right:SetUIState(true)
        end
    end
end

function GemView:RunAttrAction(tag)
    local dis = 289
    local delay = 0.5
    -- local dir = "Open" == tag and 1 or -1
    local dir = (self.con_arrow:GetIndex() == self.STATUS.OPEN) and 1 or -1
    local move = wolf.DoMoveBy:Create(delay, cc.p(0, dir*dis))
    local callback = wolf.DoCallFunc:Create(function()
        self:UpdateStoneAttrInfo()
        self.con_arrow:SetIndex(1==dir and 1 or 0)
        self.attrAction = nil
    end)
    local sq = wolf.DoSequence:Create(move, callback)
    self.attrAction = self.panel_stone_attrs:RunAction(sq)
end

function GemView:UpdateStoneAttrInfo()
    local gemInfo = GemMgr.gemListCtrl:GetGemDefByPos(self.bagVid, self.gemPos)
    local function Callfunc(stoneAttrs)
        self.page_attr:ClearPage()
        local firstSection = {}
        local secondSection = {}
        for lv, attr in ipairs(stoneAttrs) do
            local html_str = Utils.GenerateHtmlStr({string.format(Utils.GetString("gem_info_8"), lv, attr:GetNameString(), attr:GetValueString(true)), "new_common", 24})
            local rich_text = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
            rich_text:SetTextStr(html_str)
            UIHelper.SetUISize(rich_text, 658)
            rich_text:GetRichText():SetHorAligment(HorAligment.center)
            self.page_attr:AddPage(rich_text)


            -- local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("hero_avatar_lv"), lv), "new_common", 24})
            -- local second = Utils.GenerateHtmlStr({string.format(Utils.GetString("gem_info_8"), attr:GetNameString(), attr:GetValueString(true)), "new_common", 24})
            -- table.insert(firstSection, first)
            -- table.insert(secondSection, second)
        end
        -- local rule = require("src.app.hero.view.CommonRuleIntro").new()
        -- rule:SetParams(20, 20, "Center")
        -- rule:Start(658, firstSection, secondSection)
        -- local node = rule:GetNode()
        -- self.page_attr:AddPage(node)
    end
    GemMgr.GetStoneLvInfo(gemInfo.gemstoneId, Callfunc)
end

return GemView