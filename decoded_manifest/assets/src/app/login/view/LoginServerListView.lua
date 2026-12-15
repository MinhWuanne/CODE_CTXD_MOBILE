local LoginServerListView = class("LoginServerListView")

--调试界面
function LoginServerListView:ctor()
    self.ui_layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/select_server.layout")
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui_layout)

    --
    self.ui_list_panel_item = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/Panel_server_list/login_select_server")
    self.ui_list_area_box   = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/Panel_server_list/Server_list")

    self.ui_panel_record    = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/Panel_recommend")
    self.ui_record_last_box = wolf.UnitUIMgr:GetUINode(self.ui_panel_record, "Panel_last_login/Box_last_login")
    self.ui_record_recommend_box = wolf.UnitUIMgr:GetUINode(self.ui_panel_record, "Panel_recommend/Box_recommend")

    self.ui_panel_server    = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/Panel_server")
    self.ui_server_box_list = wolf.UnitUIMgr:GetUINode(self.ui_panel_server, "Box_server")

    --
    self.ui_list_area_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:_UpdateAreaItem(event)
    end)
    self.ui_list_area_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function (event)
        local ui = event:GetData_object()
        local item = ui:GetUIControl()
        if item == self.ui_list_area_item then
            self.ui_list_area_item = nil
        end
    end)
    self.ui_record_last_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:_UpdateServerItem(event, 1)
    end)
    self.ui_record_recommend_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:_UpdateServerItem(event, 2)
    end)
    self.ui_server_box_list:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:_UpdateServerItem(event, 3)
    end)

    -- 白名单
    self.enable_password = ""
    self.edit_password = ""
    self.ui_panel_password = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/panel_tips/panel_tips")

    wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/panel_tips/btn_1"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        self.enable_password = self.enable_password .. "1"
    end)
    wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/panel_tips/btn_2"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        self.enable_password = self.enable_password .. "2"
        if self.enable_password == "1232" then
            self.ui_panel_password:Show()
        end
    end)
    wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/panel_tips/btn_3"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        self.enable_password = self.enable_password .. "3"
    end)
    wolf.UnitUIMgr:GetUINode(self.ui_panel_password, "btn_send"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (  )
        SdkMgr.SaveWhiteCode(self.edit_password)
    end)

    local ui_edit = wolf.UnitUIMgr:GetUINode(self.ui_panel_password, "edit")
    ui_edit:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End, function (  )
        self.edit_password = ui_edit:GetText()
    end)

    --
    self.area_id = 0
    self.callback = nil
end

function LoginServerListView:Start(callback)
    --
    UITitle.SetTitle("LoginMgr", "select_server.layout", 1, "login_select_big_area", function ( ... )
        --
    end)
    UITitle.HideCoin()
    --
    self.callback = callback
    -- 初始化记录按钮
    self:_UpdateItemInfo(self.ui_list_panel_item, true, wolf.TranslateMgr:GetInstance():GetText("login_recommend_server_1"), function ( ... )
        self:_DoRecordClick()
        self:_UpdateItemInfo(self.ui_list_panel_item, true)
    end)
    self.ui_list_area_box:SetItemNum(#LoginMgr.server_area_list)
    self.ui_list_area_item = nil

    --
    self.ui_record_last_box:SetItemNum(#LoginMgr.server_record_list)
    self.ui_record_recommend_box:SetItemNum(#LoginMgr.server_recommend_list)
end

function LoginServerListView:Over()
    self.ui_layout:Hide()
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/select_server.layout")
end

function LoginServerListView:_GetIndexByAreaId(area_id)
    local index = 1

    for idx = 1, #LoginMgr.server_area_list do
        if area_id == LoginMgr.server_area_list[idx].realmId then
            index = idx
            break
        end
    end

    return index
end

function LoginServerListView:_DoRecordClick()
    self.ui_panel_record:Show()
    self.ui_panel_server:Hide()
    --
    self.area_id = 0
    self.ui_list_area_box:SetItemNum(#LoginMgr.server_area_list)
end

function LoginServerListView:_DoAreaClick(area_id)
    self.ui_panel_record:Hide()
    self.ui_panel_server:Show()
    --
    self.area_id = self:_GetIndexByAreaId(area_id)
    --
    self.ui_server_box_list:SetItemNum(#LoginMgr.server_area_list[self.area_id].serverList)
end

function LoginServerListView:_DoServerClick(serverInfo)
    -- 记录当前选择的服务器
    LoginMgr.last_login_info = serverInfo

    if self.callback ~= nil then self.callback() end

    PageMgr.CloseView()
end

-- 更新记录按钮显示
function LoginServerListView:_UpdateItemInfo(item, has_select, name, callback)
    local selected = wolf.UnitUIMgr:GetUINode(item, "Selected")
    local unSelect = wolf.UnitUIMgr:GetUINode(item, "UnSelect")

    if has_select == true then
        selected:Show()
        unSelect:Hide()
    else
        selected:Hide()
        unSelect:Show()
    end

    if name ~= nil and callback ~= nil then
        print("_UpdateItemInfo" .. tostring(callback))
        wolf.UnitUIMgr:GetUINode(selected, "label"):SetTextStr(name)
        wolf.UnitUIMgr:GetUINode(unSelect, "label"):SetTextStr(name)

        selected:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, callback)
        unSelect:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, callback)
    else
        print("_UpdateItemInfo!!!")
    end
end

-- 更新区服单元
function LoginServerListView:_UpdateAreaItem(event)
    local ui = event:GetData_object()
    local index = ui:GetIndex() + 1
    local item = ui:GetUIControl()

    local area_info = LoginMgr.server_area_list[index]

    self:_UpdateItemInfo(item, false, area_info.realmName, function ( ... )
        if self.ui_list_area_item ~= nil then
            self:_UpdateItemInfo(self.ui_list_area_item, false)
        end
        self:_DoAreaClick(area_info.realmId)
        self:_UpdateItemInfo(item, true)
        self:_UpdateItemInfo(self.ui_list_panel_item, false)
        self.ui_list_area_item = item
    end)
end

-- 更新服务器单元
function LoginServerListView:_UpdateServerItem(event, itemType)
    local ui = event:GetData_object()
    local index = ui:GetIndex() + 1
    local item = ui:GetUIControl()

    --
    local serverInfo = {}
    local roleInfo = nil

    if     itemType == 1 then
        serverInfo = LoginMgr.server_record_list[index]
        roleInfo = {roleName = serverInfo.roleName,rolePic = serverInfo.rolePic,roleLv = serverInfo.roleLv}
    elseif itemType == 2 then
        serverInfo = LoginMgr.server_recommend_list[index]
    elseif itemType == 3 then
        serverInfo = LoginMgr.server_area_list[self.area_id].serverList[index]
        roleInfo = {roleName = "", rolePic = serverInfo.pic, roleLv = ""}
    else
        return
    end

    -- 更新
    wolf.UnitUIMgr:GetUINode(item, "PushButton_server/Label"):SetTextStr(serverInfo.serverName)
    wolf.UnitUIMgr:GetUINode(item, "PushButton_server"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        if serverInfo.serverState == 3 then
            MessageInfo.ShowMsgError("san_slg_common_unselect_server_tip")
        else
            self:_DoServerClick(serverInfo)
        end
    end)

    local serverState = wolf.UnitUIMgr:GetUINode(item, "PushButton_server/server_state")
    if serverInfo.serverState > 3 then
        serverState:SetIndex(0)
    else
        serverState:SetIndex(serverInfo.serverState)
    end

    local isNew = wolf.UnitUIMgr:GetUINode(item, "PushButton_server/new")
    if nil ~= serverInfo.isNew and true == serverInfo.isNew then
        isNew:Show()
    else
        isNew:Hide()
    end

    local panelAvatar = wolf.UnitUIMgr:GetUINode(item, "PushButton_server/Panel_avatar")
    if nil == roleInfo or nil == roleInfo.roleName or "" == roleInfo.roleName then
        panelAvatar:Hide()
    else
        panelAvatar:Show()

        local data = UIicon.ServerSelect_Avatar(roleInfo)
        data.name = data.name.." ".."lv."..roleInfo.roleLv
        UIicon.SetItem(panelAvatar, data, nil)
    end
end

return LoginServerListView