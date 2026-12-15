local TabSuitsLv = class("TabSuitsLv")

function TabSuitsLv:ctor(ui)
    self.ui = ui

    self.decoInfoID = nil
    self.fp_listener = nil
    self.canUpgrade = false
    self.costIconList = {}
    self.expDecoList = {}
    self.select_list = {
        [1]={bagVid = -1, num = 0, index = {}},
        [2]={bagVid = -1, num = 0, index = {}},
        [3]={bagVid = -1, num = 0, index = {}},
        [4]={bagVid = -1, num = 0, index = {}}
    }

    self.rich_title  = wolf.UnitUIMgr:GetUINode(self.ui, "rich_title")
    self.lbl_lv      = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_lv")
    self.rich_exp    = wolf.UnitUIMgr:GetUINode(self.ui, "rich_exp")
    self.prog_bar    = wolf.UnitUIMgr:GetUINode(self.ui, "prog_bar")
    self.prog_bar_b  = wolf.UnitUIMgr:GetUINode(self.ui, "prog_bar_b")
    self.decoAttr    = wolf.UnitUIMgr:GetUINode(self.ui, "attr")
    self.panel_costs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
    self.btn_up      = wolf.UnitUIMgr:GetUINode(self.ui, "btn_up")
    self.btn_auto    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_auto")
    --
    UIbtn.MakeBtn(self.btn_up, "suits_lv_info_3", function()
        self:UpgradeDeco()
    end)
    UIbtn.MakeBtn(self.btn_auto, "suits_lv_info_4", function()
        self:AutoSelect()
    end)
    --
    self.decoExp = {}
    local _tExp = Config.GetData("decoration_up_lv")
    for _, expInfo in ipairs(_tExp) do
        if not self.decoExp[expInfo.quality] then
            self.decoExp[expInfo.quality] = {}
        end
        if not self.decoExp[expInfo.quality][expInfo.lv] then
            self.decoExp[expInfo.quality][expInfo.lv] = {}
        end
        self.decoExp[expInfo.quality][expInfo.lv]["exp"] = expInfo.exp
        self.decoExp[expInfo.quality][expInfo.lv]["active_attr"] = expInfo.active_attr
    end
    --
    self.ui:Hide()
end

function TabSuitsLv:Start(heroVid, pos)
    self.heroVid = heroVid
    self.decoPos = pos
    --
    self.select_list = {
        [1]={bagVid = -1, num = 0, index = {}},
        [2]={bagVid = -1, num = 0, index = {}},
        [3]={bagVid = -1, num = 0, index = {}},
        [4]={bagVid = -1, num = 0, index = {}}
    }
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

function TabSuitsLv:Over()
    self.ui:Hide()
    self.canUpgrade = false
    self.select_list = {
        [1]={bagVid = -1, num = 0, index = {}},
        [2]={bagVid = -1, num = 0, index = {}},
        [3]={bagVid = -1, num = 0, index = {}},
        [4]={bagVid = -1, num = 0, index = {}}
    }
    for _, icon in pairs(self.costIconList) do
        icon:Over()
    end
    self.costIconList = {}
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    TipsMgr.RemoveCurrAction()
    DoEvent.RemoveEvent(Evt.Evt_Suits_Deco_Info, self.decoInfoID)
end

function TabSuitsLv:RequestDecoInfo(isDirty, callfunc)
    local function RefreshUI(decoInfo)
        if not decoInfo then
            print("--- server error ---")
        else
            if isDirty then
                if decoInfo.lv > self.decoInfo.lv then
                    self.addAttr = SuitsMgr.decoInfoCtrl:GetDeltaAttr(self.decoInfo, decoInfo)
                    -- TipsMgr.RemoveCurrAction()
                    self:DoFpTips()
                end
            end
            self.decoInfo = decoInfo
            --
            self:UpdateUI()
            if callfunc then
                callfunc()
            end
            self.ui:Show()
            --
            SuitsMgr.decoListCtrl:SetDecoLv(self.heroVid, self.decoPos, self.decoInfo.upLv.currLv)
        end
    end
    self.decoInfoID = DoEvent.RequestEvent(Evt.Evt_Suits_Deco_Info, RefreshUI, {self.bagVid, self.heroVid, self.decoPos})
end

function TabSuitsLv:UpdateUI()
    local str = string.format(Utils.GetString("suits_lv_info_1"), self.decoInfo.upLv.currLv, "")
    self.rich_title:SetTextStr(str)
    self:UpdateDecoAttr()
    self:UpdateCosts()
    self:UpdateProgBar()
    self:UpdateNextAttrChn()
end
-- 饰品属性
function TabSuitsLv:UpdateDecoAttr()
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

function TabSuitsLv:UpdateCosts()
    local selectVids = self:GetSelectVids()
    for i = 1, 4 do
        local icon_cost = wolf.UnitUIMgr:GetUINode(self.panel_costs, tostring(i))
        if not self.costIconList[i] then
            local cost_obj = require("src.app.equipment.view.CommonItemWithPlus").new(icon_cost)
            table.insert(self.costIconList, cost_obj)
        end
        local cost_info = self:GetData(selectVids[i])
        self.costIconList[i]:Start(UIicon.SuitExpDecoData(cost_info), -1==selectVids[i], function()
            SuitsMgr.GetExpDecos(function(decoList)
                self.expDecoList = decoList
                PageMgr.OpenView("src.app.suits.view.ExpDecoSelectView", Common.Pack(decoList, 4, self.select_list, i, function()
                    self:UpdateCosts()
                    self:UpdateProgBar()
                    self:UpdateNextAttrChn()
                end), Common.Pack(SuitsMgr.ui_expDeco))
            end)
        end)
    end
end

function TabSuitsLv:GetSelectVids()
    local _t = {}
    for _, info in ipairs(self.select_list) do
        for i = 1, info.num do
            table.insert(_t, info.bagVid)
        end
    end
    for i = 1, 4 do
        if not _t[i] then
            _t[i] = -1
        end
    end
    return _t
end

function TabSuitsLv:GetData(bagVid)
    if -1 == bagVid then
        return UIicon.CultivateTreasureAddData({})
    else
        for _, info in ipairs(self.expDecoList) do
            if bagVid == info.bagVid then
                return UIicon.RecycleSoulIconData(info)
            end
        end
    end
end

function TabSuitsLv:UpdateProgBar()
    local currExp = self.decoInfo.upLv.currExp
    local maxExp = self.decoInfo.upLv.nextExp
    local addExp, addLv = self:GetAddExp()
    if addExp > 0 then
        self.rich_exp:SetTextStr(Utils.GenerateHtmlStr(
            {currExp, "new_touxiang_caozuo", 22},
            {"+"..addExp, "new_ts3", 22},
            {'/'..maxExp, "new_touxiang_caozuo", 22}))
        self.prog_bar:SetPercentage(currExp/maxExp, true)
        self.prog_bar_b:SetPercentage((currExp+addExp)/maxExp, true)
        if currExp + addExp >= maxExp then
            self.isActive = self:HasAttachAttrActive(addLv)
            self.canUpgrade = true
        else
            self.canUpgrade = false
        end
    else
        self.canUpgrade = false
        self.rich_exp:SetTextStr(Utils.GenerateHtmlStr({currExp..'/'..maxExp, "new_touxiang_caozuo", 22}))
        self.prog_bar:SetPercentage(currExp/maxExp, true)
        self.prog_bar_b:SetPercentage((currExp)/maxExp, true)
    end
    --
    local str = string.format(Utils.GetString("suits_lv_info_1"), self.decoInfo.upLv.currLv, addLv>0 and "  +"..addLv or "")
    self.rich_title:SetTextStr(str)
end

function TabSuitsLv:UpdateNextAttrChn()
    local lbl_base = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_base")
    for i = 1, 4 do
        local lbl_attr = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..i)
        lbl_attr:RemoveAllAction()
        lbl_attr:SetLocalAlpha(255)
    end
    lbl_base:RemoveAllAction()
    lbl_base:SetLocalAlpha(255)
    --
    if self.decoInfo.upLv.nextLv then
        local function GetFadeAction()
            local fade1 = wolf.DoFadeOut:Create(1)
            local fade2 = wolf.DoFadeIn:Create(1)
            local sq = wolf.DoSequence:Create(fade1, fade2)
            return wolf.DoRepeatForever:Create(sq)
        end
        local isAllActivate = SuitsMgr.decoInfoCtrl:IsAllDecoActivate(self.bagVid)
        if isAllActivate and self.canUpgrade and self.isActive then
            for i = 1, 4 do
                local lbl_attr = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..i)
                lbl_attr:RunAction(GetFadeAction())
                lbl_base:RunAction(GetFadeAction())
            end
        else
            if self.canUpgrade then
                if self.isActive then
                    local idx = SuitsMgr.decoInfoCtrl:GetNextActivateIdx(self.bagVid)
                    local lbl_attr = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..idx)
                    lbl_attr:RunAction(GetFadeAction())
                end
                lbl_base:RunAction(GetFadeAction())
            end
        end
    end
end

function TabSuitsLv:HasAttachAttrActive(addLv)
    local currLv = self.decoInfo.upLv.currLv
    for i = 0, addLv do
        local info = self.decoExp[tostring(self.decoInfo.quality)][tostring(currLv+i)]
        if info then
            local isActive = info["active_attr"]
            if tonumber(isActive) == 1 then
                return true
            end
        else
            return false
        end
    end
    return false
end

function TabSuitsLv:GetAddExp()
    local addExp = 0
    for _, info in pairs(self.select_list) do
        if -1 ~= info.bagVid then
            for _, expInfo in ipairs(self.expDecoList) do
                if info.bagVid == expInfo.bagVid then
                    addExp = addExp + expInfo.exp*info.num
                    break
                end
            end
        end
    end

    local addLv = 0
    local currLv = self.decoInfo.upLv.currLv
    local currExp = self.decoInfo.upLv.currExp
    local tmpExp = currExp + addExp
    while true do
        local lvExp = self.decoExp[tostring(self.decoInfo.quality)][tostring(currLv)]
        if lvExp then
            tmpExp = tmpExp - lvExp["exp"]
            currLv = currLv + 1
            if tmpExp >= 0 and self.decoInfo.upLv.nextLv then
                addLv = addLv + 1
            else
                break
            end
        else
            break
        end
    end
    return addExp, addLv
end

function TabSuitsLv:UpgradeDeco()
    if not self.decoInfo.upLv.nextLv then
        MessageInfo.ShowMsgError("suits_lv_info_6")
    else
        local _tVids = {}
        for  _, info in pairs(self.select_list) do
            if -1 ~= info.bagVid then
                local _t = {}
                _t.bagVid = info.bagVid
                _t.num = info.num
                table.insert(_tVids, _t)
            end
        end
        if 0 == _tVids then
            MessageInfo.ShowMsgError("suits_lv_info_7")
        else
            self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            local function Callback()
                self.select_list = {
                    [1]={bagVid = -1, num = 0, index = {}},
                    [2]={bagVid = -1, num = 0, index = {}},
                    [3]={bagVid = -1, num = 0, index = {}},
                    [4]={bagVid = -1, num = 0, index = {}}
                }
                self.canUpgrade = false
                SuitsMgr.decoInfoCtrl:ResetDecoInfo(self.bagVid)
                self:RequestDecoInfo(true, function()
                    SuitsMgr.decoListCtrl:SetDecoLv(self.heroVid, self.decoPos, self.decoInfo.upLv.currLv)
                    SuitsMgr.suitView:UpdateDeco(self.decoPos)
                end)
            end
            SuitsMgr.UpgradeDeco(self.bagVid, self.heroVid, self.decoPos, _tVids, Callback)
        end
    end
end

function TabSuitsLv:AutoSelect()
    local function TableNum()
        local cnt = 0
        for _, info in ipairs(self.select_list) do
            cnt = cnt + info.num
        end
        return cnt
    end
    local function IsSelectIdx(idx)
        for i, info in ipairs(self.select_list) do
            if table.indexof(info.index, idx) ~= false then
                return true, i
            end
        end
        return false, nil
    end
    local function IsSelectVid(bagVid)
        for i, info in ipairs(self.select_list) do
            if info.bagVid == bagVid then
                return true, i
            end
        end
        return false, nil
    end
    local function GetActiveIdx()
        for idx, info in ipairs(self.select_list) do
            if -1 == info.bagVid then
                return idx
            end
        end
    end
    if 4 <= TableNum() then
        MessageInfo.ShowMsgError("suits_lv_info_5")
    else
        SuitsMgr.GetExpDecos(function(decoList)
            self.expDecoList = decoList
            for k, v in ipairs(self.expDecoList) do
                if TableNum() < 4 then
                    local isSelectIdx, idx1 = IsSelectIdx(k)
                    if false == isSelectIdx then
                        local isSelectVid, idx2 = IsSelectIdx(v.bagVid)
                        if isSelectVid then
                        else
                            idx2 = GetActiveIdx()
                            self.select_list[idx2].bagVid = v.bagVid
                        end
                        self.select_list[idx2].num = self.select_list[idx2].num + 1
                        table.insert(self.select_list[idx2].index, k)
                    end
                else
                    break
                end
            end
            self:UpdateCosts()
            self:UpdateProgBar()
            self:UpdateNextAttrChn()
        end)
    end
end

function TabSuitsLv:DoFpTips()
    local _t_tips = {
        title = "suits_lv_info_8",
        sub_title = "",
        fightPower = ValueModify.GetValue(ValueModify.type.player_fight),
        fp_add = self.addFp,
        -- onlyfp = true,
        attrs = self.addAttr,
        TipsType = 1,
    }
    TipsMgr.AddTips(_t_tips)
end

return TabSuitsLv