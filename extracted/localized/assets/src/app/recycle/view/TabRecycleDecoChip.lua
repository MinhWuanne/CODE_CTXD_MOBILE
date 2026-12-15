local TabRecycleDecoChip = class("TabRecycleDecoChip")

function TabRecycleDecoChip:ctor(ui)
    self.ui = ui

    self.iconList = {}
    self.soulID = nil
    self.requestID = nil
    self.tSelVid = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}
    --
    self.panel_detail = wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
    self.panel_intro  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")
    self.panel_decos  = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_decos")
    self.panel_soul   = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_soul")
    --
    self.panel_btns = wolf.UnitUIMgr:GetUINode(self.panel_decos, "panel_btns")
    self.btn_rule = wolf.UnitUIMgr:GetUINode(self.panel_decos, "btn_rule")
    self.btn_auto_sel = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_auto_sel")
    self.btn_resolve = wolf.UnitUIMgr:GetUINode(self.panel_soul, "btn_resolve")
    self.lbl_tip  = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_tip")
    self.icon     = wolf.UnitUIMgr:GetUINode(self.panel_soul, "icon")
    self.lbl_num  = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num")
    self.lbl_soul = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_soul")
end

function TabRecycleDecoChip:Start()
    self:SetUI()
    self.panel_decos:Show()
    self.panel_soul:Show()
    --
    UIbtn.MakeBtn(self.btn_auto_sel, "recycle_soul_resolve_auto", function()
        self:AutoSelect()
    end)
    UIbtn.MakeBtn(self.btn_resolve, "recycle_soul_resolve", function()
        self:ConfirmRecycle()
    end)
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local first, second = UIHelper.GetRule("recycle_deco_resolve_rule_", 4)
        PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
    end)
    --
    self.ui:Show()
end

function TabRecycleDecoChip:Over()
    self.panel_decos:Hide()
    self.panel_soul:Hide()
    self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Deco_Chip, self.requestID)
end

function TabRecycleDecoChip:SetUI()
    self.lbl_tip:SetTextStr("recycle_treasure_resources_tip")
    self.lbl_soul:SetTextStr("")
    self.icon:SetImageInfo("")
    self.lbl_num:SetTextStr("")
    --
    self.tSelVid = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}
    self:UpdateDecoItems()
end

function TabRecycleDecoChip:UpdateDecoItems()
    for i = 1, 6 do
        self:UpdateOneDecoItem(i)
    end
end

function TabRecycleDecoChip:UpdateOneDecoItem(idx)
    if not self.iconList[idx] then
        local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_decos, tostring(idx))
        self.iconList[idx] = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
    end
    local function ConfirmFunc(selectList)
        self.tSelVid = selectList
        self:UpdateDecoItems()
        PageMgr.CloseView()
    end
    local function PlusFunc()
        local function RefreshUI(args)
            self.decoTypeList = args[1]
            self.decoDressList = args[2]
            PageMgr.OpenView("src.app.suits.view.SuitDecoSelectView", Common.Pack(
                args[1],
                args[2],
                6,
                self.tSelVid,
                idx,
                "recycle_deco_chip_select_title",
                ConfirmFunc))
        end
        self.requestID = DoEvent.RequestEvent(Evt.Evt_Recycle_Deco_Chip, RefreshUI)
    end
    local function ClickFunc()
        self.tSelVid[idx] = -1
        self:UpdateOneDecoItem(idx)
    end
    local info = self:GetData(self.tSelVid[idx])
    local pos = nil
    if info then
        pos = info.pos
    end
    self.iconList[idx]:Start(info, pos, not info and 2 or 3, PlusFunc, ClickFunc)
end

function TabRecycleDecoChip:GetData(bagVid)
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

function TabRecycleDecoChip:UpdateIntro()
    local lbl_soul = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_soul")
    local icon = wolf.UnitUIMgr:GetUINode(self.panel_soul, "icon")
    --
    local cnt = RecycleMgr.decosChipCtrl:GetReturnedItemCnt(self.tSelVid)
    lbl_soul:SetTextStr(cnt)
end

function TabRecycleDecoChip:AutoSelect()
    local function FindIndex(_t1, _t2)
        for idx, v in ipairs(_t1) do
            if v == -1 then
                if _t2 then
                    if _t2[idx] == -1 then
                        return idx
                    end
                else
                    return idx
                end
            end
        end
        return -1
    end
    local function TableNum(_t)
        local cnt = 0
        for _, v in ipairs(_t) do
            if -1 ~= v then
                cnt = cnt + 1
            end
        end
        return cnt
    end
    local function RefreshUI(args)
        if nil == args then
            -- print("--- server error ---")
        else
            self.decoTypeList = args[1]
            self.decoDressList = args[2]
            if #self.decoDressList == 0 then
                MessageInfo.ShowMsgError("recycle_soul_resolve_none_merge")
            else
                local list = RecycleMgr.decosChipCtrl:GetDecoListEx()
                table.sort(list, function(a, b) return a.quality < b.quality end)
                for k, v in ipairs(list) do
                    local idx = table.indexof(self.tSelVid, v.bagVid)
                    if false == idx then
                        local idx = FindIndex(self.tSelVid)
                        if -1 ~= idx then
                            self.tSelVid[idx] = v.bagVid
                        else
                            break
                        end
                    end
                end
                self:UpdateDecoItems()
            end
        end
    end
    self.soulID = DoEvent.RequestEvent(Evt.Evt_Recycle_Deco_Chip, RefreshUI)
end

function TabRecycleDecoChip:ConfirmRecycle()
    local num = self:GetSelectNum()
    if num <= 0 then
        MessageInfo.ShowMsgError("recycle_deco_chip_select_title")
    else
        PageMgr.OpenView("src.app.recycle.view.RecyclePreview", Common.Pack(self.tSelVid, RecycleMgr.SHOW_TAB.DecoChip, 0), Common.Pack(RecycleMgr.ui_preview))
    end
end

function TabRecycleDecoChip:GetSelectNum()
    local cnt = 0
    for _, vid in ipairs(self.tSelVid) do
        if -1 ~= vid then
            cnt = cnt + 1
        end
    end
    return cnt
end

return TabRecycleDecoChip