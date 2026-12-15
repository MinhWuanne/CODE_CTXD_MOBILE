local TabSuitsStar = class("TabSuitsStar")

function TabSuitsStar:ctor(ui)
    self.ui = ui

    self.decoInfoID = nil
    self.canUpStar = false
    self.pre_fp = 0
    self.costIconList = {}
    self.select_list = {[1]=-1, [2]=-1, [3]=-1, [4]=-1}

    self.panel_costs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
    self.rich_title  = wolf.UnitUIMgr:GetUINode(self.ui, "rich_title")
    self.lbl_star    = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_star")
    self.decoAttr    = wolf.UnitUIMgr:GetUINode(self.ui, "attr")
    self.lbl_top_star = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_top_star")
    self.btn_up      = wolf.UnitUIMgr:GetUINode(self.ui, "btn_up")
    --
    wolf.UnitUIMgr:GetUINode(self.ui, "img_hw"):SetLocalAlpha(51)

    UIbtn.MakeBtn(self.btn_up, "suits_star_info_3", function()
        self:UpStar()
    end)
    --
    self.lbl_top_star:Hide()
    self.ui:Hide()
end

function TabSuitsStar:Start(heroVid, pos)
    self.heroVid = heroVid
    self.decoPos = pos
    --
    self.canUpStar = false
    self.select_list = {[1]=-1, [2]=-1, [3]=-1, [4]=-1}
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            -- self:DoFpTips()
            self.addFp = ValueModify.GetValue(ValueModify.type.player_fight) - self.pre_fp
        end)
    end
    --
    self.bagVid = SuitsMgr.decoListCtrl:GetDecoVid(self.heroVid, self.decoPos)
    self:RequestDecoInfo(false)
end

function TabSuitsStar:Over()
    self.ui:Hide()
    self.canUpStar = false
    self.select_list = {[1]=-1, [2]=-1, [3]=-1, [4]=-1}
    for _, icon in pairs(self.costIconList) do
        icon:Over()
    end
    --
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    self.costIconList = {}
    TipsMgr.RemoveCurrAction()
    DoEvent.RemoveEvent(Evt.Evt_Suits_Deco_Info, self.decoInfoID)
end

function TabSuitsStar:RequestDecoInfo(isDirty, callfunc)
    local function RefreshUI(decoInfo)
        if not decoInfo then
            print("--- server error ---")
        else
            if isDirty then
                self.addAttr = SuitsMgr.decoInfoCtrl:GetDeltaAttr(self.decoInfo, decoInfo)
                self:DoFpTips()
            end
            self.decoInfo = decoInfo
            SuitsMgr.decoListCtrl:SetDecoStar(self.heroVid, self.decoPos, self.decoInfo.upStar.currStar)
            --
            self:UpdateUI()
            if callfunc then
                callfunc()
            end
            self.ui:Show()
        end
    end
    self.decoInfoID = DoEvent.RequestEvent(Evt.Evt_Suits_Deco_Info, RefreshUI, {self.bagVid, self.heroVid, self.decoPos})
end

function TabSuitsStar:UpdateUI()
    local str = string.format(Utils.GetString("suits_star_info_4"), self.decoInfo.upStar.currStar)
    self.rich_title:SetTextStr(str)
    self:UpdateDecoAttr()
    self:UpdateCosts()
    self:UpdateNextAttrChn()
end
-- 饰品属性
function TabSuitsStar:UpdateDecoAttr()
    local lbl_base = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_base")
    lbl_base:SetTextStr(self.decoInfo.mainAttrEx:GetNameString()..self.decoInfo.mainAttrEx:GetValueString()..Utils.GetString("suits_attr_info_8"))
    for i = 1, 6 do
        local attrDef = self.decoInfo.extraAttrEx[i]
        local lbl_attr = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..i)
        if attrDef then
            lbl_attr:SetTextStr(attrDef:GetNameString()..attrDef:GetValueString())
            if self.decoInfo.extraAttr.attrs[i].isActivated then
                lbl_attr:SetTextTemplate("new_tuzhang4")
            else
                lbl_attr:SetTextTemplate("new_tuzhang3")
            end
        else
            lbl_attr:SetTextStr("")
        end
    end
end

function TabSuitsStar:UpdateCosts()
    local cnt = self.decoInfo.upStar.needDecorationNum
    local function TableNum(t)
        local num = 0
        for _, v in ipairs(t) do
            if -1 ~= v then
                num = num + 1
            end
        end
        return num
    end
    local function ConfirmFunc(selectList)
        self.select_list = selectList
        self.canUpStar = TableNum(self.select_list) >= cnt
        self:UpdateCosts()
        self:UpdateNextAttrChn()
        PageMgr.CloseView()
    end
    local function PlusFunc()
        SuitsMgr.GetSameDecos(self.bagVid, function(decoTypeList, decoList)
            self.decoTypeList = decoTypeList
            self.decoDressList = decoList
            PageMgr.OpenView("src.app.suits.view.SuitDecoSelectView", Common.Pack(
                decoTypeList,
                decoList,
                cnt,
                self.select_list,
                1,
                "suits_deco_select_info_9",
                ConfirmFunc))
        end)
    end
    for i = 1, 2 do
        local icon_cost = wolf.UnitUIMgr:GetUINode(self.panel_costs, tostring(i))
        icon_cost:SetVisible(i<=cnt)
        if not self.costIconList[i] then
            local cost_obj = require("src.app.suits.view.SuitsDeocItem").new(icon_cost)
            table.insert(self.costIconList, cost_obj)
        end
        local cost_info = self:GetData(self.select_list[i])
        local pos = nil
        if cost_info then pos = cost_info.pos end
        self.costIconList[i]:Start(cost_info, pos, not cost_info and 2 or 3, PlusFunc, PlusFunc)
    end
    --
    local pos = self.panel_costs:GetLocalPos()
    self.panel_costs:SetLocalPos(cc.p((cnt==1) and 164 or 80, pos.y))
    --
    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.ui, "lbl_tip"..i):SetVisible(self.decoInfo.upStar.nextStar~=nil)
    end
    self.lbl_top_star:SetVisible(self.decoInfo.upStar.nextStar==nil)
    self.btn_up:SetVisible(self.decoInfo.upStar.nextStar~=nil)
end

function TabSuitsStar:GetData(bagVid)
    if -1 == bagVid then
        return
    else
        for _, _tInfo in pairs(self.decoDressList) do
            for _, info in ipairs(_tInfo) do
                if bagVid == info.bagVid then
                    return info
                end
            end
        end
    end
end

function TabSuitsStar:UpdateNextAttrChn()
    for i = 1, 4 do
        local lbl_attr = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..i)
        lbl_attr:RemoveAllAction()
        lbl_attr:SetLocalAlpha(255)
    end
    if self.decoInfo.upStar.nextStar then
        local function GetFadeAction()
            local fade1 = wolf.DoFadeOut:Create(1)
            local fade2 = wolf.DoFadeIn:Create(1)
            local sq = wolf.DoSequence:Create(fade1, fade2)
            return wolf.DoRepeatForever:Create(sq)
        end
        local isAllActivate = SuitsMgr.decoInfoCtrl:IsAllDecoActivate(self.bagVid)
        if isAllActivate and self.canUpStar then
            for i = 1, 4 do
                local lbl_attr = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..i)
                lbl_attr:RunAction(GetFadeAction())
            end
        else
            if self.canUpStar then
                local idx = SuitsMgr.decoInfoCtrl:GetNextActivateIdx(self.bagVid)
                local lbl_attr = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..idx)
                lbl_attr:RunAction(GetFadeAction())
            end
        end
    end
end

function TabSuitsStar:UpStar()
    if not self.decoInfo.upStar.nextStar then
        MessageInfo.ShowMsgError("suits_star_info_5")
    else
        local _tVids = {}
        for  _, v in pairs(self.select_list) do
            if -1 ~= v then
                table.insert(_tVids, v)
            end
        end
        if 0 == _tVids then
            MessageInfo.ShowMsgError("suits_lv_info_7")
        else
            self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            local function Callback()
                self.canUpStar = false
                self.select_list = {[1]=-1, [2]=-1, [3]=-1, [4]=-1}
                SuitsMgr.decoInfoCtrl:ResetDecoInfo(self.bagVid)
                self:RequestDecoInfo(true, function()
                    SuitsMgr.decoListCtrl:SetDecoStar(self.heroVid, self.decoPos, self.decoInfo.upStar.currStar)
                    SuitsMgr.suitView:UpdateDeco(self.decoPos)
                end)
            end
            SuitsMgr.UpStarDeco(self.bagVid, self.heroVid, self.decoPos, _tVids, Callback)
        end
    end
end

function TabSuitsStar:DoFpTips()
    local _t_tips = {
        title = "suits_star_info_6",
        sub_title = "",
        fightPower = ValueModify.GetValue(ValueModify.type.player_fight),
        fp_add = self.addFp,
        -- onlyfp = true,
        attrs = self.addAttr,
        TipsType = 1,
    }
    TipsMgr.AddTips(_t_tips)
end

return TabSuitsStar