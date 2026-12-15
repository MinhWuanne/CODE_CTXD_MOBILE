local CorpsView = class("CorpsView")

function CorpsView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/corps.layout")
    self.panel_left     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_left")
    self.box            = wolf.UnitUIMgr:GetUINode(self.panel_left, "box")

    local function ItemShow( evt )
       local objectData = evt:GetData_object()
       local index = objectData:GetIndex() + 1
       local item = objectData:GetUIControl()
       local data = CorpsMgr.GetDataByIdx( index )
       self:ShowCropOfficerItem(item,data)
    end
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ItemShow)

    self.panel_right    = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_right")
    local btn_help      = wolf.UnitUIMgr:GetUINode(self.panel_right, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
         PageMgr.OpenView("src.app.corps.view.CorpsRule", {},{wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_rule")})
    end)

    self.edit           = wolf.UnitUIMgr:GetUINode(self.panel_right, "panel_edit/edit")
    local isWrite       = false
    self.can_write      = false
    self.edit:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWrite = true
    end)

    self.edit:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        local text = self.edit:GetText()
        self:SetMinLevel()
        CorpsMgr.TryToChangeMinLevel(text)
        isWrite = false
    end)

    local btn_write = wolf.UnitUIMgr:GetUINode(self.panel_right, "panel_edit/btn_write")
    btn_write:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        if not self.can_write then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_king_tip"))
            return
        end
        if isWrite then
            self.edit:CloseKeyboard()
        else
            self.edit:OpenKeyboard()
        end
    end)

    local btn_shop = wolf.UnitUIMgr:GetUINode(self.panel_right, "btn_shop")
    btn_shop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenMgr("StoreMgr",Common.Pack({StoreMgr.GetAllStoreType().Corps}))
    end)

    self.con_btns = wolf.UnitUIMgr:GetUINode(self.panel_right, "con_btns")

    local join_btn = wolf.UnitUIMgr:GetUINode(self.con_btns, "join_btn")
    UIbtn.MakeBtn(join_btn, "corps_join", function ( ... )
        local tipStr1 = Utils.GetString("corps_join_confirm_tip1")
        local tipStr2 = Utils.GetString("corps_join_confirm_tip2")
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("", tipStr1, tipStr2--[[txt2]], "san_slg_common_ok", CorpsMgr.TryToJoinCorps))
    end)

    local quit_btn = wolf.UnitUIMgr:GetUINode(self.con_btns, "quit_btn")
    UIbtn.MakeBtn(quit_btn, "corps_quit", function ( ... )
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("", "corps_join_confirm_tip3", nil--[[txt2]], "san_slg_common_ok", CorpsMgr.TryToQuitCorps))
    end)
    local panel_des   = wolf.UnitUIMgr:GetUINode(self.panel_right, "panel_des")
    local img_select  = wolf.UnitUIMgr:GetUINode(panel_des, "btn_select/img_select")
    local btn_select  = wolf.UnitUIMgr:GetUINode(panel_des, "btn_select")
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local state = img_select:IsVisible()
        CorpsMgr.TryToChangeState(not state)
    end)
    
    self:SetSelect()
end

function CorpsView:Over()
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function CorpsView:UpdateView(datas)
    self.box:SetItemNum(#datas.legionList)
    self.can_write = PlayerData.officialLv == 1
    local panel_des         = wolf.UnitUIMgr:GetUINode(self.panel_right, "panel_des")
    local label_des_time    = wolf.UnitUIMgr:GetUINode(self.panel_right, "panel_des/label_des_time")
    datas.hostEndTime = datas.hostEndTime or " "
    label_des_time:SetTextStr(datas.hostEndTime)
    local label_coin        = wolf.UnitUIMgr:GetUINode(self.panel_right, "panel_coin/label_coin")
    label_coin:SetTextStr(datas.ownNum.."/1")
    self:SetMinLevel(tostring(datas.joinMinLv))
    if datas.hasJoin and datas.isLegionMember then
        self.con_btns:SetIndex(1)
        panel_des:Show()
    else
        self.con_btns:SetIndex(0)
        panel_des:Hide()
    end
    local hostState = datas.hostState
    if hostState and hostState == 1 then
        self:SetSelect(true)
    else
        self:SetSelect()
    end
end

function CorpsView:ShowCropOfficerItem( item,data )
    local panel_top     = wolf.UnitUIMgr:GetUINode(item, "panel_top")
    local label_name    = wolf.UnitUIMgr:GetUINode(panel_top, "btn/panel_info/panel_info/label_name")
    label_name:SetTextStr(data.legionLeaderName or "kirin_court_none_nation_tip")

    local icon          = wolf.UnitUIMgr:GetUINode(panel_top, "btn/panel_info/icon")
    icon:SetImageInfo(data.legionPic)
    local label         = wolf.UnitUIMgr:GetUINode(panel_top, "btn/panel_info/panel_info/img_official/label")
    label:SetTextStr(data.legionName)

    local panel_member  = wolf.UnitUIMgr:GetUINode(item, "panel_member")
    local label_limit   = wolf.UnitUIMgr:GetUINode(panel_member, "label_limit")
    label_limit:Hide()

    if data.state == 0 then
        label_limit:SetTextStr(data.limitIntro)
        label_limit:Show()
    end

    local function ItemShow( evt )
       local objectData = evt:GetData_object()
       local index = objectData:GetIndex() + 1
       local item = objectData:GetUIControl()
       self:ShowMemberList(item,data.memberList[index])
    end
    local box           = wolf.UnitUIMgr:GetUINode(panel_member, "img_border/img_box_bg/box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ItemShow)
    box:SetItemNum(#data.memberList)

    local top_btn       = wolf.UnitUIMgr:GetUINode(panel_member, "img_border/top_btn")
    local down_btn      = wolf.UnitUIMgr:GetUINode(panel_member, "img_border/down_btn")
    top_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()-115, false)
    end)
    down_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()+115, false)
    end)

    local function BoxChangeScroll(event)
        local isTail = box:IsOnTail()
        local isHead = box:IsOnHead()
        if isTail and isHead then
            top_btn:SetUIState(false)
            down_btn:SetUIState(false)
        elseif isHead and not isTail then
            down_btn:SetUIState(true)
            top_btn:SetUIState(false)
        elseif isTail and not isHead then
            down_btn:SetUIState(false)
            top_btn:SetUIState(true)
        elseif not isTail and not isHead then
            top_btn:SetUIState(true)
            down_btn:SetUIState(true)
        end
        local num = box:GetItemNum()
        if num < 14 then
            top_btn:SetUIState(false)
            down_btn:SetUIState(false)
        end
    end
    box:GetScroll():SendEvtWhenChange()
    box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()
end

function CorpsView:ShowMemberList( item,data )
    local label_name    = wolf.UnitUIMgr:GetUINode(item, "label_name")
    local label_level   = wolf.UnitUIMgr:GetUINode(item, "label_level")
    label_name:SetTextStr(data.playerName)
    label_level:SetTextStr(data.playerLv .. Utils.GetString("emperor_rule_info_7"))
    if data.playerUid == PlayerData.uniqueId then
        label_name:SetTextTemplate("new_ts1")
        label_level:SetTextTemplate("new_ts1")
    else
        label_name:SetTextTemplate("new_common2")
        label_level:SetTextTemplate("new_common2")
    end
end

function CorpsView:SetSelect( _select )
    local panel_des   = wolf.UnitUIMgr:GetUINode(self.panel_right, "panel_des")
    local img_select  = wolf.UnitUIMgr:GetUINode(panel_des, "btn_select/img_select")
    local label_tip   = wolf.UnitUIMgr:GetUINode(panel_des, "label_tip")
    local text        = nil
    local temp        = nil
    if _select then
        text = "corps_select_tip"
        temp = "new_ts2"
        img_select:Show()
    else
        text = "corps_unselect_tip"
        temp = "new_ts4"
        img_select:Hide()
    end
    label_tip:SetTextStr(text)
    label_tip:SetTextTemplate(temp)
end

function CorpsView:SetMinLevel( str )
    if not str or tonumber(str) == 0 then
        return
    end
    self.edit:SetText(str)
end

function CorpsView:OpenRuleView( )
    PageMgr.OpenView("src.app.red_generals.view.RedGeneralsRule",nil,{self.panel_rule})
end

return CorpsView