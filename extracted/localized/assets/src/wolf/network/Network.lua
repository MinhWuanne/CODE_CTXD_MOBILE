
local cjson = require("cjson_safe")

Network = Network or {}

local MsgType = {}
MsgType.N   = -1
MsgType.A   = 0
MsgType.A_2 = 1
MsgType.B   = 2
MsgType.B_2 = 3
MsgType.B_3 = 4
MsgType.C   = 5

Network.ConnectState = {}
Network.ConnectState.wait = 1
Network.ConnectState.on   = 2
Network.ConnectState.off  = 3

local NET_SEQ_NULL   = -1
local NET_SEQ_SERVER = 0

local NET_TIME_LIMIT = 8

local NET_NONE  = 0 -- 网络断开
local NET_WIFI  = 1 -- WIFI网络
local NET_PHONE = 2 -- 2G|3G|4G

---------------------------------------------------------------

local server_push_time = 0
local server_push_cur  = 0
local server_push_num  = 0
local server_push_data = {}

---------------------------------------------------------------

local NET_connect_state = Network.ConnectState.off
local NET_in_login      = false
local NET_in_reconnet   = false
local NET_in_relogin    = false
local NET_retry_count   = 0

function Network.InLogin()
    print("Network.InLogin")
    NET_in_login = true
end

function Network.IsLogin()
    return NET_in_login
end

function Network.OutRelogin()
    print("Network.OutRelogin")
    NET_in_relogin = false
end

local function SetReconnet(state)
    NET_in_reconnet = state
    wolf.NetLua:GetInstance():SetReconnet(state)
end

-----

local function ForceClear()
    print("ForceClear")
    --
    SdkMgr.CheckLoginOut()
    SdkMgr.LoginSuccess = false

    SetReconnet(false)
    --
    NET_connect_state = Network.ConnectState.off
    NET_in_login      = false
    NET_in_reconnet   = false
    NET_in_relogin    = true
    NET_retry_count   = 0
    --
    server_push_time = 0
    server_push_cur  = 0
    server_push_num  = 0
    server_push_data = {}
    --
    Network.DisConnect()
    Network.ClearMsg()
end

---------------------------------------------------------------

local SERVER_error = 
{
    "T_COMM_10002",
    "T_COMM_10003",
    "T_COMM_10004"
}

local NET_MSG_SEND_UESR   = "Send(User)";
local NET_MSG_RECV_UESR   = "Recv(User)";
local NET_MSG_RECV_SERVER = "Recv(Server)";
local NET_MSG_RECV_HTTP   = "Recv(Http)";

---------------------------------------------------------------

local UIType = {}
UIType.root             = 0
UIType.waiting          = 1
UIType.waiting_c        = 2
UIType.logout           = 3
UIType.reconnect_logout = 4
UIType.retry_logout     = 5
UIType.retry_cancel     = 6

local function DoUI(type, visible)
    if not Network.ui_root then
        print("Network DoUI error, Network.ui_root is nil")
        return
    end
    if visible then
        print("Network DoUI show type:" .. type)
    else
        print("Network DoUI hide type:" .. type)
    end
    -----
    local ui_waiting = wolf.UnitUIMgr:GetUINode(Network.ui_root, "layout_waiting/waiting")
    ui_waiting:Hide()
    --
    local ui_waiting_c = wolf.UnitUIMgr:GetUINode(Network.ui_root, "layout_waiting/waiting_connect")
    ui_waiting_c:Hide()
    --
    local ui_dialog = wolf.UnitUIMgr:GetUINode(Network.ui_root, "layout_logout")
    ui_dialog:Hide()
    --
    local ui_logout = wolf.UnitUIMgr:GetUINode(ui_dialog, "logout")
    ui_logout:Hide()
    --
    local ui_reconnect_logout = wolf.UnitUIMgr:GetUINode(ui_dialog, "reconnect_logout")
    ui_reconnect_logout:Hide()
    --
    local ui_retry_logout = wolf.UnitUIMgr:GetUINode(ui_dialog, "retry_logout")
    ui_retry_logout:Hide()
    --
    local ui_retry_cancel = wolf.UnitUIMgr:GetUINode(ui_dialog, "retry_cancel")
    ui_retry_cancel:Hide()
    -----
    local function NetRoot(visible)
        if visible then
            Network.ui_root:Show()
        else
            Network.ui_root:Hide()
        end
        --
        ui_waiting:Hide()
        ui_waiting_c:Hide()
        ui_dialog:Hide()
        ui_logout:Hide()
        ui_reconnect_logout:Hide()
        ui_retry_logout:Hide()
        ui_retry_cancel:Hide()
    end
    --
    local function NetWaiting(visible)
        NetRoot(visible)
        --
        if visible then
            ui_waiting:PlayShow()
        end
    end
    --
    local function NetWaitingC(visible)
        NetRoot(visible)
        --
        if visible then
            ui_waiting_c:PlayShow()
        end
    end
    --
    local function NetLogout(visible)
        NetRoot(visible)
        --
        if visible then
            ui_logout:Show()
            ui_dialog:PlayShow()
            --
            Network.UIShowEvt()
        end
    end
    --
    local function NetReconnectLogout(visible)
        NetRoot(visible)
        --
        if visible then
            ui_reconnect_logout:Show()
            ui_dialog:PlayShow()
            --
            Network.UIShowEvt()
        end
    end
    --
    local function NetRetryLogout(visible)
        NetRoot(visible)
        --
        if visible then
            ui_retry_logout:Show()
            ui_dialog:PlayShow()
            --
            Network.UIShowEvt()
        end
    end
    --
    local function NetRetryCancel(visible)
        NetRoot(visible)
        --
        if visible then
            ui_retry_cancel:Show()
            ui_dialog:PlayShow()
            --
            Network.UIShowEvt()
        end
    end
    --
    local function Logout(evt)
        SdkMgr.CallLoginOutByNet()
        ForceClear()
        --
        NetRoot(false)
        --
        AppSystem.NetReLogin()
    end
    local function Reconnect(evt)
        if NET_in_login then
            Network.ReConnect()
        else
            DoUI(UIType.logout, true)
        end
    end
    local function Retry(evt)
        if NET_retry_count < 0 then
            NET_retry_count = NET_retry_count + 1
            --
            if Network.IsConnect() then
                Network.WaitA(true)
            else
                if NET_in_login then
                    SetReconnet(false)
                    Network.ReConnect()
                else
                    DoUI(UIType.logout, true)
                end
            end
        else
            if NET_in_login then
                SetReconnet(false)
                Network.ReConnect()
            else
                DoUI(UIType.logout, true)
            end
        end
    end
    local function Cancel(evt)
        NET_retry_count = 0
        NetRoot(false)
        wolf.NetLua:GetInstance():RemoveMsg_A_2()
    end
    -----
    local btn_logout    = nil
    local btn_reconnect = nil
    local btn_retry     = nil
    local btn_cancel    = nil
    --
    btn_logout = wolf.UnitUIMgr:GetUINode(ui_logout, "logout")
    btn_logout:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Logout)
    --
    btn_reconnect = wolf.UnitUIMgr:GetUINode(ui_reconnect_logout, "reconnect")
    btn_logout    = wolf.UnitUIMgr:GetUINode(ui_reconnect_logout, "logout")
    btn_reconnect:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Reconnect)
    btn_logout:   AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Logout)
    --
    btn_retry  = wolf.UnitUIMgr:GetUINode(ui_retry_logout, "retry")
    btn_logout = wolf.UnitUIMgr:GetUINode(ui_retry_logout, "logout")
    btn_retry: AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Retry)
    btn_logout:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Logout)
    --
    btn_retry  = wolf.UnitUIMgr:GetUINode(ui_retry_cancel, "retry")
    btn_cancel = wolf.UnitUIMgr:GetUINode(ui_retry_cancel, "cancel")
    btn_retry: AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Retry)
    btn_cancel:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Cancel)
    -----
    if UIType.root == type then
        NetRoot(visible)
    elseif UIType.waiting == type then
        NetWaiting(visible)
    elseif UIType.waiting_c == type then
        NetWaitingC(visible)
    elseif UIType.logout == type then
        NetLogout(visible)
    elseif UIType.reconnect_logout == type then
        NetReconnectLogout(visible)
    elseif UIType.retry_logout == type then
        NetRetryLogout(visible)
    elseif UIType.retry_cancel == type then
        NetRetryCancel(visible)
    end
end

-----

local NET_wait_tiemr = nil
local NET_wait_msg_type = MsgType.N

function Network.WaitA(visible, msg_type)
    if NET_wait_tiemr then
        wolf.TimerMgr:GetInstance():RemoveTimer(NET_wait_tiemr)
        NET_wait_tiemr = nil
    end
    --
    if visible then
        if not msg_type then msg_type = NET_wait_msg_type end
        --
        local function TimeOver()
            NET_wait_tiemr = nil
            DoUI(UIType.waiting, false)
            --
            if MsgType.A == msg_type then
                DoUI(UIType.retry_logout, true)
            elseif MsgType.A_2 == msg_type then
                DoUI(UIType.retry_cancel, true)
            else
                DoUI(UIType.retry_logout, true)
            end
        end
        NET_wait_tiemr = wolf.TimerMgr:GetInstance():CreateTimer(TimeOver, NET_TIME_LIMIT)
        --
        NET_wait_msg_type = msg_type
        DoUI(UIType.waiting, true)
    else
        NET_wait_msg_type = MsgType.N
        DoUI(UIType.waiting, false)
    end
end

---------------------------------------------------------------

function Network.Init()
    print('Network.Init')
    -----
    wolf.NetLua:GetInstance():InitNet()
    wolf.NetLua:GetInstance():SetTimeLimit(NET_TIME_LIMIT)
    wolf.NetLua:GetInstance():MsgInfoFunc(Network.ShowMsgInfo)
    wolf.NetLua:GetInstance():ServerMsgFunc(Network.ServerMsg)
    -----
    Network.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/network.layout", true)
    wolf.UnitUIMgr:GetInstance():SetUILevel(Network.ui_root, 12)
    if not Network.ui_root then
        print('Network init failed')
        return
    end
    Network.ui_root:Hide()
    -----
    local function NetConnectWait(evt)
        print("NetConnectWait")
        --
        NET_connect_state = Network.ConnectState.wait
        Network.WaitA(false)
        DoUI(UIType.waiting_c, true)
    end
    --
    local function NetConnectResult(evt)
        print("NetConnectResult")
        --
        DoUI(UIType.waiting_c, false)
    end
    --
    local function NetConnect(evt)
        print("NetConnect")
        --
    end
    --
    local function NetDisConnect(evt)
        print("NetDisConnect")
        --
    end
    --
    local function NetError(evt)
        print("NetError")
        --
        if Network.ConnectState.wait == NET_connect_state then
            print("NetError wait connect")
            return
        end
        --
        local type = evt:GetData_int()
        if MsgType.A == type then
            --
        elseif MsgType.A_2 == type then
            --
        elseif MsgType.B == type then
            --
        elseif MsgType.B_2 == type then
            --
        elseif MsgType.B_3 == type then
            --
        elseif MsgType.C == type then
            --
        end
        --
        if MsgType.C ~= type then
            Network.WaitA(false)
            --
            if NET_in_login then
                Network.ReConnect()
            else
                DoUI(UIType.logout, true)
            end
        end
    end
    --
    local function NetSend(evt)
        print("NetSend")
        --
        local type = evt:GetData_int()
        if MsgType.A == type then
            Network.WaitA(true, MsgType.A)
        elseif MsgType.A_2 == type then
            Network.WaitA(true, MsgType.A_2)
        end
    end
    local function NetRecv(evt)
        print("NetRecv")
        --
        local type = evt:GetData_int()
        if MsgType.A == type then
            NET_retry_count = 0
            Network.WaitA(false)
        elseif MsgType.A_2 == type then
            NET_retry_count = 0
            Network.WaitA(false)
        end
    end
    --
    wolf.GameRoot:GetMgrEventNode():AddEventLua(Evt.Evt_Core_NetLua_Connect_Wait,   NetConnectWait)
    wolf.GameRoot:GetMgrEventNode():AddEventLua(Evt.Evt_Core_NetLua_Connect_Result, NetConnectResult)
    wolf.GameRoot:GetMgrEventNode():AddEventLua(Evt.Evt_Core_NetLua_Connect,        NetConnect)
    wolf.GameRoot:GetMgrEventNode():AddEventLua(Evt.Evt_Core_NetLua_DisConnect,     NetDisConnect)
    wolf.GameRoot:GetMgrEventNode():AddEventLua(Evt.Evt_Core_NetLua_Error,          NetError)
    wolf.GameRoot:GetMgrEventNode():AddEventLua(Evt.Evt_Core_NetLua_Send,           NetSend)
    wolf.GameRoot:GetMgrEventNode():AddEventLua(Evt.Evt_Core_NetLua_Recv,           NetRecv)
    -----
    wolf.TimerMgr:GetInstance():CreateTimer(Network.Heartbeat, 60, false)
    -----
    print('Network init success')
end

---------------------------------------------------------------

-- mode 1
-- 目前push量太大，在突发量过大时，必须做多帧处理
-- 一旦触发多帧处理，理论上无法保证和send消息的正确时序
--
-- mode 2
-- 不做多帧处理
--
local push_mode = 2

local function _PorcessPush(limit)
    while server_push_time < limit do
        if server_push_cur < server_push_num then
            local data = server_push_data[server_push_cur]
            --
            server_push_data[server_push_cur] = nil
            server_push_cur = server_push_cur+1
            --
            if data then
                wolf.Utility:TraceTimeBegin(30)
                AppUser.ServerMsg(data.cmd, data.body)
                server_push_time = server_push_time + wolf.Utility:TraceTimeEnd("")
            else
                break
            end
        else
            break
        end
    end
end

function Network.Update(delta)
    if 1 == push_mode then
        server_push_time = 0
        _PorcessPush(100)
        if server_push_cur < server_push_num then
            print("net push waiting for process")
        end
        server_push_time = 0
    elseif 2 == push_mode then
        --
    end
end

---------------------------------------------------------------
local function Translate(value)
    if string.find(value, "&&") == nil then
        if string.find(value, "{{") == nil then
            value = wolf.TranslateMgr:GetInstance():GetText(value)
        else
            local strs = string.split(value, "{{")
            value = wolf.TranslateMgr:GetInstance():GetText(strs[1])
            for idx = 2, #strs do
                local temp = string.gsub(strs[idx], "}}", "")
                temp = wolf.TranslateMgr:GetInstance():GetText(temp)
                temp = string.gsub(temp, "%%", "%%%%")
                value = string.gsub(value, "{" .. tostring(idx - 2) .. "}", temp)
            end
        end
        return value
    else
        local strs = string.split(value, "&&")
        value = ""
        for idx = 1, #strs do
            value = value .. Translate(strs[idx])
        end
        return value
    end
end

local function Traversa(_table)
    if type(_table) == "table" then
        for _key, _value in pairs(_table) do
            if     type(_value) == "table" then
                _table[_key] = Traversa(_value)
            elseif type(_value) == "string" then
                _table[_key] = Translate(_value)
            end
        end
    elseif type(_table) == "string" then
        _table = Translate(_table)
    end

    return _table
end

local function Recv(_msg, _mode)
    local data = cjson.decode(_msg:GetDataMSG())
    if not data then
        wolf.Utility:Print("cjson.decode error!!")
        wolf.Utility:Print(_msg:GetDataMSG())
    end
    --
    if _mode ~= nil then
--        print(
--            'Net(not translate) ' .. _mode .. '(' .. _msg:GetCMD() .. '):\n' .. 
--            '  Head:\n' .. 
--            '    cmd  : ' .. _msg:GetCMD()  .. '\n' .. 
--            '    seq  : ' .. _msg:GetSEQ()  .. '\n' .. 
--            '    size : ' .. _msg:GetSize() .. '\n' .. 
--            '  Body:')
--        print(data, _mode)
    end
    --
    return Traversa(data)
end

-----

function Network.ShowMsgInfo(_msg, _mode)
--    if "Recv(Server)" == _mode then
--        return
--    end
    --
    local recv_msg = Recv(_msg, _mode)
    --
    print(
        'Net ' .. _mode .. '(' .. _msg:GetCMD() .. '):\n' .. 
        '  Head:\n' .. 
        '    cmd  : ' .. _msg:GetCMD()  .. '\n' .. 
        '    seq  : ' .. _msg:GetSEQ()  .. '\n' .. 
        '    size : ' .. _msg:GetSize() .. '\n' .. 
        '  Body:')
    print(recv_msg, _mode)
    --
    if recv_msg then
        if 0 == recv_msg["state"] or 2 == recv_msg["state"] or 5 == recv_msg["state"] then
            if recv_msg["data"]["msg"] then
                MessageInfo.ShowMsgError(recv_msg["data"]["msg"])
            end
        end
        --
        if 0 == recv_msg["state"] or 2 == recv_msg["state"] then
            if recv_msg["data"]["errorCode"] then
                for __, code in pairs(SERVER_error) do
                    if recv_msg["data"]["errorCode"] == code then
                        ForceClear()
                        DoUI(UIType.logout, true)
                    end
                end
            end
        end
    end
end

function Network.ServerMsg(_msg)
    if 1 == push_mode then
        local net_data = {}
        net_data.cmd  = _msg:GetCMD()
        net_data.body = Recv(_msg)
        --
        server_push_data[server_push_num] = net_data
        server_push_num = server_push_num+1
        --
        _PorcessPush(30)
        --
        if server_push_cur < server_push_num then
            print("cur push waiting for process")
        end
    elseif 2 == push_mode then
        AppUser.ServerMsg(_msg:GetCMD(), Recv(_msg))
    end
end

-----

function Network.RecvEvt(_evt)
    if not _evt then
        return nil
    end
    local evt_type = _evt:GetEventType()
    local evt_msg  = _evt:GetData_object()
    return Recv(evt_msg)
end

function Network.IsConnect()
    return Network.ConnectState.on == NET_connect_state
end

local function FixIp( ip )
    local content = cc.FileUtils:getInstance():getStringFromFile("Data/Config/domain_to_ip.txt")
    if content and string.len(content) > 5 then
        local ips = SdkMgr.cjson.decode(content)
        for k,v in pairs(ips) do
            if k == ip then
                ip = v
                break
            elseif v == ip then
                ip = k
                break
            end
        end
    end
    return ip
end

function Network.Connect(port, ip, cb)
    local function func(state)
        NET_connect_state = state
        --
        if cb and "function" == type(cb) then
            cb(state)
        end
    end
    --
    if Network.IsConnect() then
        NET_connect_state = Network.ConnectState.off
    end
    ip = FixIp(ip)
    wolf.NetLua:GetInstance():ConnectThread(port, ip, func)
end

function Network.DisConnect()
    if Network.IsConnect() then
        NET_connect_state = Network.ConnectState.off
    end
    wolf.NetLua:GetInstance():DisConnectThread()
end

function Network.ClearMsg()
    return wolf.NetLua:GetInstance():ClearMsg()
end

function Network.ReLogin()
    ForceClear()
    --
    if Network.ui_root then
        Network.ui_root:Hide()
    end
    --
    AppSystem.NetReLogin()
end

function Network.UIShowEvt()
    AppSystem.NetShowEvtEvt()
end

-----

function Network.CalcURL(_url)
    return _url .. "/root/gateway.action"
end

function Network.Send_http(_url, _cmd, _msg, recv)
    local buffer = string.urlencode("command") .. "=" .. string.urlencode(_cmd) .. "&" .. URL_encode(_msg)
    return wolf.NetHttp:GetInstance():HttpPost(_url, buffer, string.len(buffer), recv, false)
end

function Network.Send_A(_cmd, _msg, _recv)
    if NET_in_relogin then
        print("Network.Send_A error: NET_in_relogin")
        return NET_SEQ_NULL
    end
    --
    local buffer = cjson.encode(_msg)
    return wolf.NetLua:GetInstance():Send_A(_cmd, buffer, string.len(buffer), _recv)
end

function Network.Send_A_2(_cmd, _msg, _recv, _timeout)
    if NET_in_relogin then
        print("Network.Send_A_2 error: NET_in_relogin")
        return NET_SEQ_NULL
    end
    --
    local buffer = cjson.encode(_msg)
    return wolf.NetLua:GetInstance():Send_A_2(_cmd, buffer, string.len(buffer), _recv, _timeout)
end

function Network.Send_B(_cmd, _msg, _recv, _timeout)
    if NET_in_relogin then
        print("Network.Send_B error: NET_in_relogin")
        return NET_SEQ_NULL
    end
    --
    local buffer = cjson.encode(_msg)
    return wolf.NetLua:GetInstance():Send_B(_cmd, buffer, string.len(buffer), _recv, _timeout)
end

function Network.Send_B_2(_cmd, _msg, _recv, _timeout)
    if NET_in_relogin then
        print("Network.Send_B_2 error: NET_in_relogin")
        return NET_SEQ_NULL
    end
    --
    local buffer = cjson.encode(_msg)
    return wolf.NetLua:GetInstance():Send_B_2(_cmd, buffer, string.len(buffer), _recv, _timeout)
end

function Network.Send_B_3(_cmd, _msg, _recv)
    if NET_in_relogin then
        print("Network.Send_B_3 error: NET_in_relogin")
        return NET_SEQ_NULL
    end
    --
    local buffer = cjson.encode(_msg)
    return wolf.NetLua:GetInstance():Send_B_3(_cmd, buffer, string.len(buffer), _recv)
end

function Network.Send_C(_cmd, _msg)
    if NET_in_relogin then
        print("Network.Send_C error: NET_in_relogin")
        return NET_SEQ_NULL
    end
    --
    local buffer = cjson.encode(_msg)
    wolf.NetLua:GetInstance():Send_C(_cmd, buffer, string.len(buffer))
end

function Network.Remove_B(_seq)
    wolf.NetLua:GetInstance():RemoveMsg_B(_seq)
end

function Network.Heartbeat()
    if Network.IsConnect() then
        if NET_in_login and not NET_in_reconnet then
            print("~Heartbeat~")
            Network.Send_C("system@heartbeat")
        end
    end
end

function Network.Heartbeat_A()
    if NET_in_login and not NET_in_reconnet then
        print("~Heartbeat~_A")
        Network.Send_A("system@heartbeat")
    end
end

---------------------------------------------------------------

local s_net_state = 0

function Network.GetNetState()
    return s_net_state
end

function Network.ChangeState(state)
    if     1 == state then
        print("Net State: WiFi")
    elseif 2 == state then
        print("Net State: 2G|3G|4G")
    else
        print("Net State: error")
    end
    --
    s_net_state = state
    --
    if LoginMgr and LoginMgr.port and LoginMgr.host then
        Network.ReConnect()
    end
    --
    wolf.DownloadMgr:GetInstance():SetNetworkStatus(state)
end

-- 推送当前网络状态(0:无网络;1:WiFi;2:2G|3G|4G)
function Network.RegistNet()
    local application = cc.Application:getInstance()
    if not application then return end 
    --
    local platform = application:getTargetPlatform()
    if platform == cc.PLATFORM_OS_WINDOWS then
        --
    elseif platform == cc.PLATFORM_OS_IPHONE or platform == cc.PLATFORM_OS_IPAD then
        local luaoc = require "src.cocos.cocos2d.luaoc"
        luaoc.callStaticMethod(
            "AppController", 
            "registNetListener", 
            {ls = function(netdata) Network.ChangeState(tonumber(netdata["state"])) end})
    elseif platform == cc.PLATFORM_OS_ANDROID then
        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/NetListener"
        local arg = {function(state) Network.ChangeState(tonumber(state)) end}
        local ok, ret = luaj.callStaticMethod(clz, "setFuncId", arg, "(I)V")
        if not ok then 
            print("Network.RegistNet failed")
        end
    end
end

function Network.ReConnect()
    if not NET_in_login then
        print("Network.ReConnect error: not NET_in_login")
        return
    end
    if NET_in_reconnet then
        print("Network.ReConnect error: NET_in_reconnet")
        return
    end
    print("Network.ReConnect try")
    --
    NET_retry_count = 0
    SetReconnet(true)
    --
    Network.DisConnect()
    --
    if not PlayerData.sessionKey then
        print("Network ReConnect: PlayerData.sessionKey is nil")
        ForceClear()
        DoUI(UIType.logout, true)
        return
    end
    --
    local function Connect()
        local function Send_R(_cmd, _msg, _recv)
            local buffer = cjson.encode(_msg)
            return wolf.NetLua:GetInstance():Send_R(_cmd, buffer, string.len(buffer), _recv)
        end
        --
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                SetReconnet(false)
                --
                PlayerData.sessionKey = recv_data.data["sessionKey"]
                DoUI(UIType.root, false)
                wolf.NetLua:GetInstance():ResendMsg()
                --
                AppSystem.NetReConnect()
            else
                print("Network ReConnect: server error")
                PlayerData.sessionKey = nil
                ForceClear()
                DoUI(UIType.logout, true)
            end
        end
        --
        local ret = Send_R("reconnect", {sessionKey = PlayerData.sessionKey}, Recv)
        if NET_SEQ_NULL == ret then
            print("Network ReConnect: reconnect failed")
            Network.DisConnect()
            SetReconnet(false)
            DoUI(UIType.retry_logout, true)
        end
    end
    --
    local function connect_try(state)
        if Network.IsConnect() then
            Connect()
        else
            local function try_more(state)
                if Network.IsConnect() then
                    Connect()
                else
                    print("Network ReConnect: connect failed")
                    SetReconnet(false)
                    DoUI(UIType.reconnect_logout, true)
                end
            end
            --
            print("Network ReConnect: try_more")
            Network.Connect(LoginMgr.port, LoginMgr.host, try_more)
        end
    end
    Network.Connect(LoginMgr.port, LoginMgr.host, connect_try)
end
