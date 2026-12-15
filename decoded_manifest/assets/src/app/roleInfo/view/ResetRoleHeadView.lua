local ResetRoleHeadView = class("ResetRoleHeadView", require("src.app.common.view.UIDialogNew"))

function ResetRoleHeadView:ctor()
    self.view_type = 1
    self.box = nil
    self.datas = nil
end

function ResetRoleHeadView:Start(layout)
    self.layout = layout
    self.layout:Show()
    self.ui = wolf.UnitUIMgr:GetUINode(layout, "panel")

    RoleInfoMgr.view.isChange = true
    RoleInfoMgr.view:HideMainLayout()

    local close = wolf.UnitUIMgr:GetUINode(self.ui, "close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:Over()
    end)

    local tab_top = wolf.UnitUIMgr:GetUINode(self.ui, "tab_top")
    tab_top:InitTab(self.view_type - 1)
    tab_top:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
        self.view_type = event:GetData_int() + 1
        self:ShowView()
    end)

    self:ShowView()
end

function ResetRoleHeadView:Over()
    self.layout:Hide()
    self.view_type = 1
    RoleInfoMgr.view.isChange = false
    RoleInfoMgr.view:ShowMainLayout()
end

function ResetRoleHeadView:ShowView()
    local function callback()
        local label_title = wolf.UnitUIMgr:GetUINode(self.ui, "label_title")
        if self.view_type == 1 then
            self.datas = RoleInfoMgr.dataMgr.pics
            label_title:SetTextStr("role_info_md_title_avatar")
        else
            self.datas = RoleInfoMgr.dataMgr.headframes
            label_title:SetTextStr("role_info_md_title_headframe")
        end

        self:ShowBox()
    end
    RoleInfoMgr.requestHeadViewData(self.view_type, callback)
end

function ResetRoleHeadView:ShowBox()
    if self.box then
        self.box:Hide()
    end

    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "img_box_bg/box"..self.view_type)
    self.box:Show()

    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( evt )
        self:ShowBoxItem(evt)
    end)
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function ( evt )
        if self.view_type == 1 then
            DownloadMgr.DeleteDownloadPic("ResetRoleHeadView", evt:GetData_int() + 1)
        end
    end)
    self.box:SetItemNum(#self.datas)

    local left = wolf.UnitUIMgr:GetUINode(self.ui, "img_box_bg/panel_left_btn/btn")
    local right = wolf.UnitUIMgr:GetUINode(self.ui, "img_box_bg/panel_right_btn/btn")
    right:SetUIState(true)

    left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.box:SetCurScroll(self.box:GetCurScroll()-132, false)
    end)
    right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.box:SetCurScroll(self.box:GetCurScroll()+132, false)
    end)

    local function BoxChangeScroll(event)
        local isTail = self.box:IsOnTail()
        local isHead = self.box:IsOnHead()
        if isTail and isHead then
            right:Hide()
            left:Hide()
        elseif isHead and not isTail then
            right:Show()
            left:Hide()
        elseif isTail and not isHead then
            right:Hide()
            left:Show()
        elseif not isTail and not isHead then
            right:Show()
            left:Show()
        end
    end
    self.box:GetScroll():SendEvtWhenChange()
    self.box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()
end

function ResetRoleHeadView:ShowBoxItem(evt)
    if self.view_type == 1 then
        self:ShowRolePicItem(evt)
    elseif self.view_type == 2 then
        self:ShowRoleHeadframeItem(evt)
    end
end

function ResetRoleHeadView:ShowRolePicItem( evt )
    local item = evt:GetData_object():GetUIControl()
    local idx = evt:GetData_object():GetIndex()

    local data = self.datas[idx + 1]

    local select_func = function (  )
        if not data.recruit then
            MessageInfo.ShowMsgError("role_info_change_avatar_error")
            return
        end

        RoleInfoMgr.TryToChangeAvatar(data.pic, function ()
            self:Over()
        end)
    end

    UIicon.SetItem(item, UIicon.RolePics(data),select_func)
    DownloadMgr.AddDownloadPic("ResetRoleHeadView", data.pic, item, idx)
    item:SetUIState(data.recruit)

    if RoleInfoMgr.dataMgr.info_player.playerPic == data.pic then
        UIicon.SelectItem(item, true)
        if not self.pic_item_last_select then
            self.pic_item_last_select = item
        end 
    else
        UIicon.SelectItem(item, false)
    end
end

function ResetRoleHeadView:ShowRoleHeadframeItem( evt )
    local item = evt:GetData_object():GetUIControl()
    local idx = evt:GetData_object():GetIndex()

    local data = self.datas[idx + 1]
    item:SetUIState(data.recruit)

    local btn_select = wolf.UnitUIMgr:GetUINode(item, "btn_select")
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        if not data.recruit then
            MessageInfo.ShowMsgError("role_info_change_headframe_error")
            return
        end
        
        RoleInfoMgr.TryToChangeHeadframe(data, function ()
            self:Over()
        end)
    end)

    local label_using = wolf.UnitUIMgr:GetUINode(btn_select, "label_using")
    if RoleInfoMgr.dataMgr.info_player.headframe == data.headframe then
        label_using:Show()
    else
        label_using:Hide()
    end

    local panel_headframe = wolf.UnitUIMgr:GetUINode(btn_select, "panel_headframe")
    UIicon.SetHeadframe(data.headframe, btn_select, panel_headframe)
end

return ResetRoleHeadView
