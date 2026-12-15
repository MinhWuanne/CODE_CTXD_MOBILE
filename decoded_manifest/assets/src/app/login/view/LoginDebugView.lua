local LoginDebugView = class("LoginDebugView", require("src.app.common.view.UIDialogNew"))

--调试界面
function LoginDebugView:ctor()
    self.super.ctor(self, DialogType.black)

    --
    self.ui_root = wolf.UnitUIMgr:GetUINode(LoginMgr.ui_login, "Layout_debug/root")
    self.ui_root:Show()

    --
    self.local_servers = {
        {port = 8010, host = "10.246.107.24",   name = "QA测试服",    serverId = ""},
        {port = 8016, host = "10.246.107.24",   name = "周版本服",    serverId = ""},
        {port = 8013, host = "10.246.107.24",   name = "时间修改服",  serverId = ""},
        {port = 8100, host = "10.246.107.24",   name = "预发布服",    serverId = ""},

        {port = 8020, host = "10.246.107.31",   name = "策划体验服",  serverId = ""},
        {port = 8030, host = "10.246.107.31",   name = "数值体验服",  serverId = ""},
        {port = 8040, host = "10.246.107.31",   name = "开发服",      serverId = ""},
        {port = 8090, host = "10.246.107.31",   name = "内网英文服",  serverId = ""},

        {port = 8010, host = "10.246.107.72",   name = "董彦",      serverId = ""},
        {port = 8010, host = "10.246.93.31",   name = "徐阳",      serverId = ""},
        {port = 8012, host = "10.246.93.71",   name = "席亚威",      serverId = ""},
        {port = 8010, host = "10.246.107.75",   name = "刘振",      serverId = ""},

        {port = 9046, host = "10.246.107.40",   name = "310013",      serverId = ""},
        {port = 9044, host = "10.246.107.24",   name = "210002",      serverId = ""},
        {port = 9048, host = "10.246.107.40",   name = "410004",      serverId = ""},

        {port = 8015, host = "123.207.215.150", name = "线上测试服", serverId = ""},
        {port = 9000, host = "122.152.197.220", name = "线上开发服", serverId = ""},
        {port = 9000, host = "10.246.107.24",   name = "港台内网测试服", serverId = ""},

        {port = 8010, host = "10.246.107.31",   name = "合服测试-线1", serverId = "600001"},
        {port = 8010, host = "10.246.107.31",   name = "合服测试-线2", serverId = "600002"},

        {port = 8050, host = "10.246.107.31",   name = "攻城战测试",  serverId = ""},

        {port = 8840, host = "10.246.107.31",   name = "无效服",      serverId = ""},
        {port = 8010, host = "120.26.161.54",   name = "评测服",      serverId = ""},

        {port = 8012, host = "10.246.107.31",   name = "战役服",      serverId = ""},
        {port = 9048, host = "10.246.107.40",   name = "9048",      serverId = ""},
    }

    self.local_list_servers = {
        {port = nil, host = "http://10.246.107.31:80",           name = "内网测试", lineId = "01"},
        {port = nil, host = "http://qqsglist.bianfeng.com",      name = "国内线上", lineId = "60"},
        {port = nil, host = "http://threekings-list.6waves.com", name = "港台线上", lineId = "11"},
        {port = nil, host = "http://qqsg-serlist.efunkr.com",    name = "韩国线上", lineId = "21"},
        {port = nil, host = "http://qqsglist-32.vgplay.vn",          name = "越南线上", lineId = "41"},
        {port = nil, host = "https://qqsglist-idn.efunen.com",   name = "印尼线上", lineId = "51"},
        {port = nil, host = "http://qqsglist-xm.efunen.com",     name = "新马线上", lineId = "61"},
        {port = nil, host = "http://threekingsjp-list.6waves.com",name = "日本线上", lineId = "31"},
    }
end

function LoginDebugView:Start(callback)
    self.super.Start(self, self.ui_root, "", true, false, false, function()
        if ClientLocalData.UserInfo.user_name ~= self.edit_name:GetText() then
            ClientLocalData.UserInfo.user_name = self.edit_name:GetText()
            ClientLocalData.UserInfo.password = self.edit_password:GetText()
            ClientLocalData.SaveUserInfo()
        end
        if self.callback ~= nil then self.callback() end
    end)
    self._dialog_bg[self.dialog_type]:Hide()
    --
    self.callback = callback
    --
    self:_InitFunctionBtns()
    self:_InitLocalServer()
    self:_InitListServer()
    self:_InitInputBtns()
end

function LoginDebugView:Over()
    self.ui_root:Hide()

    self.super.Over(self)
end

function LoginDebugView:_InitFunctionBtns()
    local panel_func = wolf.UnitUIMgr:GetUINode(self.ui_root, "panel_func")
    --
    local function ClearPress(evt_data)
        ClientLocalData.ClearUserInfo()
        --
        self.edit_name:SetText(ClientLocalData.UserInfo.user_name)
        self.edit_password:SetText(ClientLocalData.UserInfo.password)
    end
    wolf.UnitUIMgr:GetUINode(panel_func, "clear"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClearPress)
    --
    local function UsedOutServer(evt_data)
        LoginMgr.ConnectGameServer(LoginMgr.last_login_info.serverHost, LoginMgr.last_login_info.serverTcpPort, LoginMgr.last_login_info.serverId, function ( ... )
            MessageInfo.ShowMsgError("切换至" .. LoginMgr.last_login_info.serverName .. "！")
        end)
    end
    wolf.UnitUIMgr:GetUINode(panel_func, "server_out"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, UsedOutServer)
    --
    local function ChangeProduct(evt_data)
        local product = tonumber(wolf.UnitUIMgr:GetUINode(panel_func, "product/product"):GetText())
        if product ~= nil then
            LoginFileServer.product_id = product
        end
    end
    wolf.UnitUIMgr:GetUINode(panel_func, "product_btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ChangeProduct)
    local function ChangeProductLine(evt_data)
        local line = wolf.UnitUIMgr:GetUINode(panel_func, "product/product"):GetText()
        if line == nil or tonumber(line) == nil then
            return
        end
        ConstantConfig.buildChannel = line
        PageMgr.CloseView()
        Utils.Delay(function ( ... )
            self:_ExchangeProductLine()
         end, 0.2)
    end
    wolf.UnitUIMgr:GetUINode(panel_func, "line_btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ChangeProductLine)
end

function LoginDebugView:_ExchangeProductLine(  )
    --clear and reload lua
    package.loaded["src.app.common.config.ProductLine"] = nil
    require "src.app.common.config.ProductLine"
    package.loaded["src.app.common.config.GameConfig"] = nil
    require "src.app.common.config.GameConfig"
    package.loaded["src.app.func.SdkMgr"] = nil
    require "src.app.func.SdkMgr"
    
    --restart lua
    SdkMgr.Init()
    AppSystem.App:run("InitScene")
end

function LoginDebugView:_InitLocalServer()
    local function ShowServerList(event)
        local item  = event:GetData_object()
        local ui    = item:GetUIControl()
        local index = item:GetIndex() + 1

        local data = self.local_servers[index]

        local lbl_name = wolf.UnitUIMgr:GetUINode(ui, "name")
        lbl_name:SetTextStr(data.name)

        local function Connect()
            LoginMgr.ConnectGameServer(data.host, data.port, data.serverId, nil)
        end

        ui:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Connect)
    end
    --
    local box_server = wolf.UnitUIMgr:GetUINode(self.ui_root, "box_server")
    box_server:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ShowServerList)
    box_server:SetItemNum(#self.local_servers)
end

function LoginDebugView:_InitListServer()
    local function ShowServerList(event)
        local item  = event:GetData_object()
        local ui    = item:GetUIControl()
        local index = item:GetIndex() + 1

        local data = self.local_list_servers[index]

        local lbl_name = wolf.UnitUIMgr:GetUINode(ui, "name")
        lbl_name:SetTextStr(data.name)

        local function Connect()
            LoginFileServer.host = data.host
            LoginFileServer.port = data.port
            LoginFileServer.product_id = data.lineId
            --
            MessageInfo.ShowMsgError("切换至 " .. data.name .. " ！")
        end

        ui:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Connect)
    end
    --
    local box_list = wolf.UnitUIMgr:GetUINode(self.ui_root, "box_list")
    box_list:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ShowServerList)
    box_list:SetItemNum(#self.local_list_servers)
end

function LoginDebugView:_InitInputBtns()
    local panel_login = wolf.UnitUIMgr:GetUINode(self.ui_root, "login")
    --
    self.edit_name = wolf.UnitUIMgr:GetUINode(panel_login, "zhanghao/zhanghao")
    self.edit_password = wolf.UnitUIMgr:GetUINode(panel_login, "mima/mima")
    if not ClientLocalData.first_login then
        self.edit_name:SetText(ClientLocalData.UserInfo.user_name)
        self.edit_password:SetText(ClientLocalData.UserInfo.password)
    end
    --
    local function Online(evt_data)
        self.callback = nil
        PageMgr.CloseView()
        --
        ClientLocalData.UserInfo.user_name = self.edit_name:GetText()
        ClientLocalData.UserInfo.password = self.edit_password:GetText()
        ClientLocalData.SaveUserInfo()
        --
        LoginMgr.LoginGameServer()
    end
    wolf.UnitUIMgr:GetUINode(panel_login, "online"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Online)
    --
    local function Random(evt_data)
        self.callback = nil
        PageMgr.CloseView()
        --
        ClientLocalData.ClearUserInfo()
        --
        LoginMgr.LoginGameServer()
    end
    wolf.UnitUIMgr:GetUINode(panel_login, "random"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Random)
end

return LoginDebugView