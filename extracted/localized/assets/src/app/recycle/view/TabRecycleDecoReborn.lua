local TabRecycleDecoReborn = class("TabRecycleDecoReborn")

function TabRecycleDecoReborn:ctor(ui)
    self.ui = ui
    --
    self.requestID = nil
    self.tSelVid = {[1]=-1}
    --
    self.panel_detail   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
    self.panel_intro    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")

    self.btn_select     = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_btn/btn")
    self.btn_reSelect   = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/btn")
    --
    self.btn_recycle = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/btn_recycle")
    self.btn_rule = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/btn_detail")
end

function TabRecycleDecoReborn:Start()
    self:SetUI(false)
    self:ConfigBtnEvent()
    wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_deco_return_resources")
    --
    self.ui:Show()
end

function TabRecycleDecoReborn:Over()
    wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/deco"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/deco"):Hide()
    --
    self.tSelVid = {[1]=-1}
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Deco_Reborn, self.requestID)
    self.ui:Hide()
end

function TabRecycleDecoReborn:SetUI(isSelect)
    if not isSelect then
        wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Show()
        wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Show()
        wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/deco"):Hide()
        --
        wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Show()
        wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/deco"):Hide()
    else
        wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Show()
        wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/deco"):Show()
        --
        wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Show()
        wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/deco"):Show()
    end
end

function TabRecycleDecoReborn:ConfigBtnEvent()
    self.btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SelectTreasure()
    end)
    self.btn_reSelect:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SelectTreasure()
    end)
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        RecycleMgr.ShowRule(RecycleMgr.SHOW_TAB.TREASURE)
    end)
    UIbtn.MakeBtn(self.btn_recycle, "recycle_btn_recycle", function()
        self:ConfirmRecycle()
    end)
end

function TabRecycleDecoReborn:UpdateSelectIntro(bagVid)
    local lbl_lv = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/deco/lbl_lv")
    local lbl_refine = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/deco/lbl_refine")
    local lbl_intro = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_intro")
    --
    local data = RecycleMgr.decosRebornCtrl:GetDecoInfoByVid(bagVid)
    lbl_refine:SetTextStr(string.format(Utils.GetString("equipment_refine_lv"), data.star))
    lbl_lv:SetTextStr(data.lv)
    lbl_intro:SetTextStr("recycle_deco_return_resources")
    --
    local function CostCallback(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.rebornCost = recv_data.data.rebornCost
            wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_coin"):SetTextStr(recv_data.data.rebornCost)
        end
    end
    Network.Send_A("set@rebornCost", {}, CostCallback)
end

function TabRecycleDecoReborn:SelectTreasure()
    local function RefreshUI(args)
        if nil == args then
            -- print("--- server error ---")
        else
            self.decoTypeList = args[1]
            self.decoDressList = args[2]
            --
            self:OpenSelectView()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Recycle_Deco_Reborn, RefreshUI)
end

function TabRecycleDecoReborn:OpenSelectView()
    local function ConfirmFunc(selectList)
        self.tSelVid = selectList
        if -1 ~= self.tSelVid[1] then
            self:UpdateSelectDeco(self.tSelVid[1])
            self:UpdateSelectIntro(self.tSelVid[1])
        end
        self:SetUI(-1 ~= self.tSelVid[1])
        PageMgr.CloseView()
    end
    PageMgr.OpenView("src.app.suits.view.SuitDecoSelectView", Common.Pack(
        self.decoTypeList,
        self.decoDressList,
        1,
        self.tSelVid,
        1,
        "recycle_deco_reborn_select_title",
        ConfirmFunc))
end

function TabRecycleDecoReborn:UpdateSelectDeco(bagVid)
    local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/deco/icon_deco")
    if not self.iconDeco then
        self.iconDeco = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
    end
    --
    local data = RecycleMgr.decosRebornCtrl:GetDecoInfoByVid(bagVid)
    self.iconDeco:Start(data, data.pos, 3, nil, function() self:OpenSelectView() end)
    --
    local lbl_name = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/deco/img_name/lbl_name")
    lbl_name:SetTextStr(data.name)
    lbl_name:SetTextTemplate("new_"..Utils.GetQuality(data.quality))
end

function TabRecycleDecoReborn:ConfirmRecycle()
    PageMgr.OpenView("src.app.recycle.view.RecyclePreview", Common.Pack(self.tSelVid[1], RecycleMgr.SHOW_TAB.Deco, self.rebornCost), Common.Pack(RecycleMgr.ui_preview))
end

return TabRecycleDecoReborn