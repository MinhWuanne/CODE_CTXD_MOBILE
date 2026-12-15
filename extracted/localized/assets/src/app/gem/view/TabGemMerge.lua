local TabGemMerge = class("TabGemMerge")

function TabGemMerge:ctor(ui)
	self.ui = ui

    self.canUpgrade = false
    self.upgradeTips = false
    self.costIconList = {}
    self.expGemList = {}
    self.select_list = {
        [1]={bagVid = -1, num = 0, index = {}},
        [2]={bagVid = -1, num = 0, index = {}},
        [3]={bagVid = -1, num = 0, index = {}},
        [4]={bagVid = -1, num = 0, index = {}}
    }
    self.addAttr = {}

    self.rich_title  = wolf.UnitUIMgr:GetUINode(self.ui, "rich_title")
    self.rich_exp    = wolf.UnitUIMgr:GetUINode(self.ui, "rich_exp")
    self.prog_bar    = wolf.UnitUIMgr:GetUINode(self.ui, "prog_bar")
    self.prog_bar_b  = wolf.UnitUIMgr:GetUINode(self.ui, "prog_bar_b")
    self.panel_attr  = wolf.UnitUIMgr:GetUINode(self.ui, "attr")
    self.panel_costs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
    self.btn_up      = wolf.UnitUIMgr:GetUINode(self.ui, "btn_up")
    self.btn_auto    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_auto")
    --
    UIbtn.MakeBtn(self.btn_up, "suits_lv_info_3", function()
        self:UpgradeGem()
    end)
    UIbtn.MakeBtn(self.btn_auto, "suits_lv_info_4", function()
        if self.gemInfo.lv >= self.gemInfo.maxLv then
            MessageInfo.ShowMsgError("gem_info_10")
        else
            self:AutoSelect()
        end
    end)
    --
    self.gemExp = Config.GetData("gem_stone_lv_exp_and_activate")
    self.ui:Hide()
end

function TabGemMerge:Start(heroVid, equipVid, equipPos, gemPos)
    self.heroVid, self.equipVid, self.equipPos, self.gemPos = heroVid, equipVid, equipPos, gemPos
    --
    self.select_list = {
        [1]={bagVid = -1, num = 0, index = {}},
        [2]={bagVid = -1, num = 0, index = {}},
        [3]={bagVid = -1, num = 0, index = {}},
        [4]={bagVid = -1, num = 0, index = {}}
    }
    self.upgradeTips = false
    self:UpdateUI()
    self:UpdateProgBar()
    self.ui:Show()

    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            if self.upgradeTips then
                self:DoUpgradeFpTips()
            else
                self:DoLoadFpTips()
            end
        end)
    end
end

function TabGemMerge:Over()
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    self.ui:Hide()
    self.select_list = {
        [1]={bagVid = -1, num = 0, index = {}},
        [2]={bagVid = -1, num = 0, index = {}},
        [3]={bagVid = -1, num = 0, index = {}},
        [4]={bagVid = -1, num = 0, index = {}}
    }
end

function TabGemMerge:UpdateUI()
    self.gemInfo = GemMgr.gemInfoCtrl:GetGemInfoDef(self.equipPos, self.gemPos)
    local str = string.format(Utils.GetString("gem_info_2"), "new_"..Utils.GetQuality(self.gemInfo.quality).."2", self.gemInfo.itemInfo.name, self.gemInfo.lv)
    self.rich_title:SetTextStr(str)
    --
    self:UpdateAttr()
    self:UpdateCosts()
    self:UpdateNextAttrChn()
end

function TabGemMerge:UpdateAttr()
    local lbl_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_attr")
    lbl_attr:SetTextStr(self.gemInfo.attrs[1].attrDef:GetNameString()..self.gemInfo.attrs[1].attrDef:GetValueString())
    --
    for i = 1, 3 do
        local lbl_addition = wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_addition"..i)
        lbl_addition:SetTextStr(self.gemInfo.attrs[i+1].attrDef:GetNameString()..self.gemInfo.attrs[i+1].attrDef:GetValueString())
        if self.gemInfo.attrs[i+1].isActivated then
            lbl_addition:SetTextTemplate("new_tuzhang4")
        else
            lbl_addition:SetTextTemplate("new_tuzhang3")
        end
    end
end

function TabGemMerge:UpdateCosts()
    local selectVids = self:GetSelectVids()
    for i = 1, 4 do
        local icon_cost = wolf.UnitUIMgr:GetUINode(self.panel_costs, tostring(i))
        if not self.costIconList[i] then
            local cost_obj = require("src.app.equipment.view.CommonItemWithPlus").new(icon_cost)
            table.insert(self.costIconList, cost_obj)
        end
        local cost_info = self:GetData(selectVids[i])
        self.costIconList[i]:Start(UIicon.GemExpStoneData(cost_info), -1==selectVids[i], function()
            if self.gemInfo.lv >= self.gemInfo.maxLv then
                MessageInfo.ShowMsgError("gem_info_10")
            else
                local gemDef = GemMgr.gemListCtrl:GetGemDefByPos(self.equipVid, self.gemPos)
                GemMgr.GemUpgradeStonesList(gemDef.gemstoneId, function(gemList)
                    self.expGemList = gemList
                    PageMgr.OpenView("src.app.gem.view.GemExpSelectView", Common.Pack(gemList, 4, self.select_list, i, function()
                        self:UpdateCosts()
                        self:UpdateProgBar()
                        self:UpdateNextAttrChn()
                    end), Common.Pack(GemMgr.ui_expGem))
                end)
            end
        end)
    end
end

function TabGemMerge:GetSelectVids()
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

function TabGemMerge:GetData(bagVid)
    if -1 == bagVid then
        return UIicon.CultivateTreasureAddData({})
    else
        for _, info in ipairs(self.expGemList) do
            if bagVid == info.itemInfo.bagVid then
                info.itemInfo.lv = info.lv
                return UIicon.GemStoneInfo(info.itemInfo)
            end
        end
    end
end

function TabGemMerge:UpdateProgBar()
    local currExp = self.gemInfo.exp
    local maxExp = self.gemInfo.needExp
    local addExp, addLv = self:GetAddExp()
    if addExp > 0 then
        self.rich_exp:SetTextStr(Utils.GenerateHtmlStr(
            {currExp, "new_touxiang_caozuo", 22},
            {"+"..addExp, "new_touxiang_tishi", 22},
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
    local str = string.format(Utils.GetString("suits_lv_info_1"), self.gemInfo.lv, addLv>0 and "  +"..addLv or "")
    self.rich_title:SetTextStr(str)
end

function TabGemMerge:RunProgbarAction(addLv)
    local currLv = self.gemInfo.lv - addLv
    self.prog_bar:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    if addLv == 0 then
        local currExp = self.gemInfo.exp
        local maxExp = self.gemInfo.needExp
        local currNum = self.prog_bar:GetCurNum()
        self.prog_bar:SetMaxNum(maxExp)
        self.prog_bar:SetCurNum(currNum, true)
        self.prog_bar:SetCurNum(currExp, false)
        --
        local function EndFunc()
            self.prog_bar:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            DoAction.RunAction(self.prog_bar, DoActionConfig.tintAction)
            self:UpdateProgBar()
        end
        self.prog_bar:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, EndFunc)
    else
        local function EndFunc()
            self.prog_bar:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.prog_bar:SetCurNum(0, true)
            self:RunProgbarAction(addLv-1)
        end
        self.prog_bar:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, EndFunc)
        local currNum = self.prog_bar:GetCurNum()
        self.prog_bar:SetMaxNum(self.gemExp[currLv]["need_exp"])
        self.prog_bar:SetCurNum(currNum, true)
        self.prog_bar:SetCurNum(self.gemExp[currLv]["need_exp"], false)
    end
end

function TabGemMerge:HasAttachAttrActive(addLv)
    local currLv = self.gemInfo.lv
    for i = 0, addLv-1 do
        local info = self.gemExp[currLv+i]        
        if info then
            local nextInfo = self.gemExp[currLv+i+1]
            if nextInfo then
                if tonumber(nextInfo["activate_num"]) > tonumber(info["activate_num"]) then
                    return true
                end
            else
                return false
            end
        else
            return false
        end
    end
    return false
end

function TabGemMerge:GetAddExp()
    local addExp = 0
    for _, info in pairs(self.select_list) do
        if -1 ~= info.bagVid then
            for _, expInfo in ipairs(self.expGemList) do
                if info.bagVid == expInfo.itemInfo.bagVid then
                    addExp = addExp + expInfo.exp
                    break
                end
            end
        end
    end

    local addLv = 0
    local currLv = self.gemInfo.lv
    local currExp = self.gemInfo.exp
    local tmpExp = currExp + addExp
    while true do
        local lvExp = self.gemExp[currLv]
        if lvExp then
            tmpExp = tmpExp - lvExp["need_exp"]
            currLv = currLv + 1
            if tmpExp >= 0 and currLv <= self.gemInfo.maxLv and self.gemInfo.lv < self.gemInfo.maxLv then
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

function TabGemMerge:UpdateNextAttrChn()
    -- local lbl_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_attr")
    for i = 1, 3 do
        local lbl_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_addition"..i)
        lbl_attr:RemoveAllAction()
        lbl_attr:SetLocalAlpha(255)
    end
    -- lbl_attr:RemoveAllAction()
    -- lbl_attr:SetLocalAlpha(255)
    --
    if self.gemInfo.lv < self.gemInfo.maxLv then
        local function GetFadeAction()
            local fade1 = wolf.DoFadeOut:Create(1)
            local fade2 = wolf.DoFadeIn:Create(1)
            local sq = wolf.DoSequence:Create(fade1, fade2)
            return wolf.DoRepeatForever:Create(sq)
        end
        local isAllActivate = GemMgr.gemInfoCtrl:IsAllGemActivate(self.equipVid)
        if isAllActivate and self.canUpgrade and self.isActive then
            for i = 1, 3 do
                local lbl_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_addition"..i)
                lbl_attr:RunAction(GetFadeAction())
                lbl_attr:RunAction(GetFadeAction())
            end
        else
            if self.canUpgrade then
                if self.isActive then
                    local idx = GemMgr.gemInfoCtrl:GetNextActivateIdx(self.equipVid, self.gemPos)
                    local lbl_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr, "lbl_addition"..idx)
                    lbl_attr:RunAction(GetFadeAction())
                end
                -- lbl_attr:RunAction(GetFadeAction())
            end
        end
    end
end

-- 升级宝石
function TabGemMerge:UpgradeGem()
    local function TableNum()
        local cnt = 0
        for _, info in ipairs(self.select_list) do
            cnt = cnt + info.num
        end
        return cnt
    end
    if self.gemInfo.lv >= self.gemInfo.maxLv then
        MessageInfo.ShowMsgError("suits_lv_info_6")
    elseif 0 == TableNum() then
        MessageInfo.ShowMsgError("gem_info_5")
    else
        local _tVids = {}
        for  _, info in pairs(self.select_list) do
            if -1 ~= info.bagVid then
                table.insert(_tVids, info.bagVid)
            end
        end
        if 0 == _tVids then
            MessageInfo.ShowMsgError("suits_lv_info_7")
        else
            -- self:RunProgbarAction(0)
            --
            self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            local function Callback(gemstoneInfo)
                self.select_list = {
                    [1]={bagVid = -1, num = 0, index = {}},
                    [2]={bagVid = -1, num = 0, index = {}},
                    [3]={bagVid = -1, num = 0, index = {}},
                    [4]={bagVid = -1, num = 0, index = {}}
                }
                self.canUpgrade = false
                local addLv = gemstoneInfo.lv - self.gemInfo.lv
                self.addAttr = GemMgr.gemInfoCtrl:GetDeltaAttr(self.gemInfo, gemstoneInfo)
                GemMgr.gemInfoCtrl:UpdateGemStoneInfo(self.equipVid, self.gemInfo.itemInfo.bagVid, gemstoneInfo)
                local _t = clone(gemstoneInfo.itemInfo)
                _t.lv = gemstoneInfo.lv
                GemMgr.gemListCtrl:UpdateGemStoneDef(self.equipVid, self.gemInfo.itemInfo.bagVid, _t)
                self:UpdateUI()
                -- self:RunProgbarAction(addLv)
                self:UpdateProgBar()
                GemMgr.gemView:UpdateGem(self.gemPos)
                --
                self.upgradeTips = true
            end
            GemMgr.UpgradeGem(self.heroVid, self.gemInfo.itemInfo.bagVid, _tVids, Callback)
        end
    end
end

-- 自动选择宝石
function TabGemMerge:AutoSelect()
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
    if self.gemInfo.lv >= self.gemInfo.maxLv then
        MessageInfo.ShowMsgError("suits_lv_info_6")
    elseif 4 <= TableNum() then
        MessageInfo.ShowMsgError("gem_info_6")
    else
        local gemDef = GemMgr.gemListCtrl:GetGemDefByPos(self.equipVid, self.gemPos)
        GemMgr.GemUpgradeStonesList(gemDef.gemstoneId, function(gemList)
            self.expGemList = gemList
            for k, v in ipairs(self.expGemList) do
                if TableNum() < 4 then
                    local isSelectIdx, idx1 = IsSelectIdx(k)
                    if false == isSelectIdx then
                        local isSelectVid, idx2 = IsSelectIdx(v.itemInfo.bagVid)
                        if isSelectVid then
                        else
                            idx2 = GetActiveIdx()
                            self.select_list[idx2].bagVid = v.itemInfo.bagVid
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

function TabGemMerge:DoUpgradeFpTips()
    self.upgradeTips = false
    --
    local _t_tips = {
        title = "suits_lv_info_8",
        sub_title = "",
        fightPower = ValueModify.GetValue(ValueModify.type.player_fight),
        fp_add = ValueModify.GetValue(ValueModify.type.player_fight) - self.pre_fp,
        attrs = self.addAttr,
        TipsType = 1,
    }
    TipsMgr.AddTips(_t_tips)
end

-- 战力提升飘字
function TabGemMerge:DoLoadFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = "",
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = true,
            attrs = {
                att = -1,
                def = -1,
                maxHp = -1,
            },
            TipsType = 2,
            callback = function()                
                self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            end
        }
        TipsMgr.AddTips(_t_tips)
        --
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    end
end

return TabGemMerge