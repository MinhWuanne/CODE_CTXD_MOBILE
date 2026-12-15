local TabSuitsInherit = class("TabSuitsInherit")

function TabSuitsInherit:ctor(ui)
    self.ui = ui
    --
    self.decoInfoID = nil
    self.costIcon = nil
    self.select_list = {[1]=-1}
    self.diaCost = 0
    self.pre_fp = 0

    self.panel_pre = wolf.UnitUIMgr:GetUINode(self.ui, "panel_pre")
    self.panel_aft = wolf.UnitUIMgr:GetUINode(self.ui, "panel_aft")
    self.btn_up    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_up")
    self.img_success  = wolf.UnitUIMgr:GetUINode(self.ui, "img_success")
    self.lbl_cost  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cost/lbl_cost")
    --
    wolf.UnitUIMgr:GetUINode(self.panel_pre, "img_hw"):SetLocalAlpha(64)
    wolf.UnitUIMgr:GetUINode(self.panel_aft, "img_hw"):SetLocalAlpha(64)
    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.panel_pre, "arrow_"..i):SetLocalAlpha(64)
    end

    UIbtn.MakeBtn(self.btn_up, "suits_inherit_info_3", function()
        self:InheritDeco()
    end)
    --
    self:GetActionTemplate()
end

function TabSuitsInherit:Start(heroVid, pos)
    self.heroVid = heroVid
    self.decoPos = pos
    self.select_list = {[1]=-1}
    --
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:DoFpTips()
        end)
    end
    --
    self.bagVid = SuitsMgr.decoListCtrl:GetDecoVid(self.heroVid, self.decoPos)
    self:RequestDecoInfo()
end

function TabSuitsInherit:Over()
    self.ui:Hide()
    self.select_list = {[1]=-1}
    if self.costIcon then
        self.costIcon:Over()
        self.costIcon = nil
    end
    --
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Suits_Deco_Info, self.decoInfoID)
end

function TabSuitsInherit:RequestDecoInfo(showAnim)
    local function RefreshUI(decoInfo)
        if not decoInfo then
            print("--- server error ---")
        else
            self.decoInfo = decoInfo
            if showAnim then
                self:DoSuccessAction(function()
                    -- self.decoInfo = decoInfo
                    --
                    self:UpdateUI()
                    self.ui:Show()
                end)
            else
                --
                self:UpdateUI()
                self.ui:Show()
            end
        end
    end
    self.decoInfoID = DoEvent.RequestEvent(Evt.Evt_Suits_Deco_Info, RefreshUI, {self.bagVid, self.heroVid, self.decoPos})
end

function TabSuitsInherit:UpdateUI()
    self:UpdateCost()
    self:UpdatePreDeco()
    self:UpdateAftDeco()
end

function TabSuitsInherit:GetActionTemplate()
    self.rand_attr_b = wolf.UnitUIMgr:CreateUITemplate("panel_deco_inhert_attrs")
    self.rand_attr_a = wolf.UnitUIMgr:CreateUITemplate("panel_deco_inhert_attrs")
    self.panel_pre:AddChild(self.rand_attr_b)
    self.panel_aft:AddChild(self.rand_attr_a)
    self.rand_attr_b:SetLocalPos(wolf.UnitUIMgr:GetUINode(self.panel_pre, "panel_attrs"):GetLocalPos())
    self.rand_attr_a:SetLocalPos(wolf.UnitUIMgr:GetUINode(self.panel_aft, "panel_attrs"):GetLocalPos())
    self.rand_attr_b:Hide()
    self.rand_attr_a:Hide()
end

function TabSuitsInherit:UpdateDecoAttr(parent, info)
    for i = 1, 7 do
        local rich_attr = wolf.UnitUIMgr:GetUINode(parent, "attr_"..i)
        local template = "new_tuzhang2"
        if i == 1 then
            local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
            attrDef:SetData(info.mainAttr.currMainStr)
            local str = attrDef:GetNameString()..attrDef:GetValueString()
            rich_attr:SetTextStr(Utils.GenerateHtmlStr({str, "new_touxiang_caozuo", 22}))
        else
            if info.extraAttr.attrs[i-1] then
                if info.extraAttr.attrs[i-1].isActivated then
                    template = "new_tuzhang4"
                else
                    template = "new_tuzhang3"
                end
                local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
                attrDef:SetData(info.extraAttr.attrs[i-1].delta)
                local str = attrDef:GetNameString()..attrDef:GetValueString()
                rich_attr:SetTextStr(Utils.GenerateHtmlStr({str, template, 22}))
            else
                rich_attr:SetTextStr(Utils.GenerateHtmlStr({"", "new_tuzhang3", 22}))
            end
        end
    end
end

function TabSuitsInherit:UpdatePreDeco()
    local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_pre, "icon_deco")
    local panel_attrs = wolf.UnitUIMgr:GetUINode(self.panel_pre, "panel_attrs")
    local lbl_name = wolf.UnitUIMgr:GetUINode(self.panel_pre, "lbl_name")
    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.panel_pre, "arrow_"..i):SetVisible(-1==self.select_list[1])
    end
    --
    if not self.preDecoIcon then
        self.preDecoIcon = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
    end
    self.preDecoIcon:Start(self.decoInfo, self.decoInfo.pos, 3)
    --
    lbl_name:SetTextStr(self.decoInfo.name)
    lbl_name:SetTextTemplate("new_"..Utils.GetQuality(self.decoInfo.quality))
    --
    self:UpdateDecoAttr(panel_attrs, self.decoInfo)
    self:UpdateDecoAttr(self.rand_attr_b, self.decoInfo)
end

function TabSuitsInherit:UpdateAftDeco()
    local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_aft, "icon_deco")
    local panel_attrs = wolf.UnitUIMgr:GetUINode(self.panel_aft, "panel_attrs")
    local lbl_name = wolf.UnitUIMgr:GetUINode(self.panel_aft, "lbl_name")
    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.panel_aft, "arrow_"..i):SetVisible(-1~=self.select_list[1])
    end
    --
    local function ConfirmFunc(selectList)
        self.select_list = selectList
        self:UpdateAftDeco()
        PageMgr.CloseView()
    end
    local function PlusFunc()
        SuitsMgr.GetInhertDecos(self.bagVid, function(decoTypeList, decoList)
            self.decoTypeList = decoTypeList
            self.decoDressList = decoList
            PageMgr.OpenView("src.app.suits.view.SuitDecoSelectView", Common.Pack(
                decoTypeList,
                decoList,
                1,
                self.select_list,
                1,
                "suits_deco_select_info_8",
                ConfirmFunc))
        end)
    end
    if not self.costAftIcon then
        self.costAftIcon = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
    end
    local info = self:GetData(self.select_list[1])
    self.costAftIcon:Start(info, nil, not info and 2 or 3, PlusFunc, PlusFunc)
    --
    wolf.UnitUIMgr:GetUINode(self.panel_aft, "lbl_tip"):SetVisible(-1 == self.select_list[1])
    if -1 == self.select_list[1] then
        UIbtn.ForbidBtn(self.btn_up)
    else
        UIbtn.ActiveBtn(self.btn_up)
    end
    if info then
        lbl_name:SetTextStr(info.name)
        lbl_name:SetTextTemplate("new_"..Utils.GetQuality(info.quality))
        --
        self:UpdateDecoAttr(panel_attrs, info)
        --
        self:UpdateDecoAttr(self.rand_attr_a, info)
    else
        for i = 1, 7 do
            wolf.UnitUIMgr:GetUINode(panel_attrs, "attr_"..i):SetTextStr(Utils.GenerateHtmlStr({"", "new_common2", 20}))
            lbl_name:SetTextStr("")
        end
    end
end

function TabSuitsInherit:UpdateCost()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.diaCost = recv_data.data.inheritCost
            self.lbl_cost:SetTextStr(recv_data.data.inheritCost)
            if self.diaCost > ValueModify.GetValue(ValueModify.type.diamond) then
                self.lbl_cost:SetTextTemplate("new_red")
            else
                self.lbl_cost:SetTextTemplate("new_common_24")
            end
        else  
        end
    end
    Network.Send_A("set@inheritCost", {}, Recv)
end

function TabSuitsInherit:GetData(bagVid)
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

function TabSuitsInherit:DoSuccessAction(callback)
    wolf.UnitUIMgr:GetUINode(self.panel_pre, "arrow_1"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_pre, "arrow_2"):Hide()
    local arr1 = wolf.UnitUIMgr:GetUINode(self.panel_aft, "arrow_1"):Hide()
    local arr2 = wolf.UnitUIMgr:GetUINode(self.panel_aft, "arrow_2"):Hide()
    local prePos = arr1:GetLocalPos()
    local aftPos = arr2:GetLocalPos()
    arr1:SetLocalPos(cc.p(prePos.x-40, prePos.y))
    arr2:SetLocalPos(cc.p(aftPos.x+40, aftPos.y))
    local function TextScale()
        self.img_success:SetLocalScale(3)
        self.img_success:Show()
        local small = wolf.DoScaleTo:Create(0.12, 0.7)
        local big = wolf.DoScaleTo:Create(0.07, 1)
        local delay = wolf.DoDelayTime:Create(1.5)
        local hide = wolf.DoHide:Create()
        local sq = wolf.DoSequence:Create(small, big, delay, hide)
        self.img_success:RunAction(sq)
    end
    local function Move(node, pos, callback)
        local show = wolf.DoShow:Create()
        local move = wolf.DoMoveTo:Create(0.5, pos)
        local func = wolf.DoCallFunc:Create(function()
            if callback then callback() end
        end)
        local sq = wolf.DoSequence:Create(show, move, func)
        node:RunAction(sq)
    end
    local function Exchange(node, to, ctrol1, ctrol2, callback)
        local bezier  = wolf.DoBezierTo:Create(1, to, ctrol1, ctrol2)
        local func    = wolf.DoCallFunc:Create(function()
            if callback then callback() end
            TextScale()
            self.rand_attr_b:Hide()
            self.rand_attr_a:Hide()
            self.rand_attr_b:SetLocalPos(wolf.UnitUIMgr:GetUINode(self.panel_pre, "panel_attrs"):GetLocalPos())
            self.rand_attr_a:SetLocalPos(wolf.UnitUIMgr:GetUINode(self.panel_aft, "panel_attrs"):GetLocalPos())
        end)
        local sq = wolf.DoSequence:Create(bezier, func)
        node:RunAction(sq)
    end
    local to_pos_b = self.rand_attr_a:GetLocalPos()
    local to_pos_a = self.rand_attr_b:GetLocalPos()
    local mid = cc.pMidpoint(to_pos_a, to_pos_b)
    Move(arr1, cc.p(prePos.x, prePos.y), function()
        self.rand_attr_b:Show()
        Exchange(self.rand_attr_b, to_pos_b, cc.p(mid.x, mid.y+50), cc.p(mid.x, mid.y+50))
    end)
    Move(arr2, cc.p(aftPos.x, aftPos.y), function()
        self.rand_attr_a:Show()
        Exchange(self.rand_attr_a, to_pos_a, cc.p(mid.x, mid.y-50), cc.p(mid.x, mid.y-50), callback)
    end)
end

function TabSuitsInherit:InheritDeco()
    if -1 ~= self.select_list[1] then
        if self.diaCost <= ValueModify.GetValue(ValueModify.type.diamond) then
            self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            CostLimitMgr.CostDiamond(CostLimitMgr.Type.SuitsExchange, self.diaCost, function()
                local function Callback()
                    self.select_list = {[1] = -1}
                    SuitsMgr.decoInfoCtrl:ResetDecoInfo(self.bagVid)
                    self:RequestDecoInfo(true)
                end
                SuitsMgr.InheritDeco(self.heroVid, self.bagVid, self.select_list[1], Callback)
            end)
        else
            local msg_data = Common.DialogBox_Str("sacrifice_tip_charge")
            PageMgr.OpenView("src.app.common.view.UIDialogBox",
                Common.Pack("message_box_title", msg_data, nil, nil, function()
                    PageMgr.CloseStackViews()
                    PageMgr.OpenMgr("ChargeMgr", Common.Pack(ChargeMgr.types.Charge))
                end))
        end
    else
        MessageInfo.ShowMsgError("suits_inherit_info_2")
    end
end

function TabSuitsInherit:DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local _t_tips = {
        title = "",
        sub_title = "",
        fightPower = cur_fp,
        fp_add = cur_fp-self.pre_fp,
        onlyfp = true,
        attrs = {
            att = -1,
            def = -1,
            maxHp = -1,
        },
        TipsType = 1,
        callback = function()
            self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        end
    }
    TipsMgr.AddTips(_t_tips)
end

return TabSuitsInherit