local LoginView = class("LoginView")

function LoginView:ctor()
    self.ui_layout = LoginMgr.ui_login
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui_layout)

    self.ui_left  = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_left/root")
    self.ui_right = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_right/root")
    self.ui_logo  = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/Logo")
    self.ui_info  = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info")
    self.ui_button= wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_rt/root/btn_gonggao")
    self.btn_tag  = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_rt/root/btn_tag")

    local function OpenFB(  )
        Utils.OpenUrl("https://www.facebook.com/1754667184842306",false,nil,nil,nil,nil,nil,self.web)
    end
    self.ui_btn_cs= wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_rt/root/cs")
    self.ui_btn_cs:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,OpenFB)

    self.web = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/web_main")
    local function Close( ... )
        self.web:Hide()
    end
    local close = wolf.UnitUIMgr:GetUINode(self.web, "panel_web_close/close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Close)

    self.ui_info_login_btn_enter    = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/panel_login/btn_enter")
    self.ui_info_login_btn_select   = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/panel_login/panel_server/btn_select")
    self.ui_info_login_label_server = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/panel_login/panel_server/label_info")
    self.ui_info_login_CC_status    = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/panel_login/panel_server/CC_status")
    self.ui_info_CC_login_type      = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/CC_login")
    self.ui_info_login_btn_normal   = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/CC_login/panel_login/btn_login")
    self.ui_info_login_btn_weixin   = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/CC_login/panel_sdk/btn_wx")
    self.ui_info_login_btn_qq       = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/CC_login/panel_sdk/btn_qq")

    if not ProductLine.UseMainland then
        self.ui_info_login_btn_normal:Hide()
    end

    --
    self.ui_info_login_btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... ) self:_DoShowServerList() end)
    self.ui_info_login_btn_normal:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... ) self:_DoLoginBegin() end)
    self.ui_info_login_btn_weixin:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... ) self.login_type = 1 end)
    self.ui_info_login_btn_qq:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... ) self.login_type = 2 end)
    UIbtn.MakeBtn(self.ui_info_login_btn_enter, "san_slg_ui_btn_jinruyouxi", function () self:_DoEnterGame() end)

    -- 版本号
    local game_version = string.format('<FONT template=new_touxiang_caozuo2 size=24>%s</FONT><FONT template=new_touxiang_caozuo size=24>%s</FONT>', Utils.GetString("game_version"), ClientLocalData.ClientVersion())
    wolf.UnitUIMgr:GetUINode(self.ui_left, "label"):SetTextStr(game_version)
    local wolf_version = string.format('<FONT template=new_touxiang_caozuo2 size=24>%s</FONT><FONT template=new_touxiang_caozuo size=24>%s</FONT>', Utils.GetString("wolf_version"), ConstantConfig.buildVersion)
    wolf.UnitUIMgr:GetUINode(self.ui_left, "label_ex"):SetTextStr(wolf_version)

    --测试 / Đổi tài khoản Web
    self.ui_right:Show()
    local btn_switch = wolf.UnitUIMgr:GetUINode(LoginMgr.ui_login, "Layout_right/root/btn_switch")
    btn_switch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() 
        if self:_CanUseNativeAccountDialog() then
            self:_OpenAccountLoginDialog(nil)
        elseif ConstantConfig.isDebug == true then
            self:_DoShowDebugInfo() 
        else
            SdkMgr.CallSwitchAccount()
        end
    end)
    btn_switch:Show()
    --
    if wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/Logo/Logo"):GetImage():GetAction() ~= nil then
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/Logo/Logo"):GetImage():GetAction():AddEventLua(Evt.Evt_Core_Action_Key_Event, function ( ... )
            AudioMgr.PlaySound("Duang")
        end)
    end
    self.ui_button:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        self.ui_button:Hide()
        LoginMgr.GetAnnouncementInfo(function ( ... )
            self.ui_button:Show()
        end)
    end)
    if ProductLine.efunAnroidTS == true then
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/onstore"):Show()
    end
    if ProductLine.useMobo == true then
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/vgp"):Show()
    end
    if ProductLine.useEfun == true then
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_rt/root"):Hide()
    end
    --
    self.login_calback = false
    self.login_type    = 0

    self.btn_tag:Hide()

    self._select = RoleLocalData.GetValueForKey("select_private")
    self.panel_private = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/CC_info/panel_login/panel_private")
    local btn_select_box = wolf.UnitUIMgr:GetUINode(self.panel_private, "btn_select_box")
    local img_select = wolf.UnitUIMgr:GetUINode(btn_select_box, "img_select")
    img_select:SetVisible(self._select)
    local function Select( )
        self._select = not self._select
        img_select:SetVisible(self._select)
        RoleLocalData.SetValueForKey("select_private",self._select)
    end
    btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Select)


    local function ShowPrivate(  )
        PageMgr.OpenView("src.app.roleInfo.view.TermsService",{true,"private.txt"},{ nil, "login_service_title"})
    end
    local btn_private = wolf.UnitUIMgr:GetUINode(self.panel_private, "btn_private")
    btn_private:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,ShowPrivate)
    if not ProductLine.UseMainland or not ProductLine.GetUseTermsService() then
        self.panel_private:Hide()
        self._select = true
    end
end

function LoginView:Start()
    -- 显示背景和logo
    if ProductLine.efunRPIN == true then
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/panel_gc"):Hide()
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/panel_idn"):Show()
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/bg_login"):SetImageInfo("hw_yn_ex")
    elseif ProductLine.efunXM == true then
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/panel_gc"):Hide()
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/panel_idn"):Show()
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/bg_login"):SetImageInfo("hw_xm_ex")
    else
        wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/panel_gc"):Hide()
        if "801" == ConstantConfig.buildChannel then
            wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/bg_login"):SetImageFileInfo("Data/Art/UI_new/gut/gut.module")
            wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/bg_login"):SetImageInfo("menglongguojiang")
        elseif "821" == ConstantConfig.buildChannel
            or "822" == ConstantConfig.buildChannel  then
            wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/bg_login"):SetImageFileInfo("Data/Art/UI_new/gut/gut.module")
            wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/bg_login"):SetImageInfo("xq_sanguozhiqunying")
        else
            wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/panel_gc"):Hide()
            wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_bg/bg_login"):SetImage("Data/Art/UI_new/login_bg_chientet.jpg")
        end
    end
    --
    if SdkMgr.CallGetShowLogo() == true then
        self.ui_logo:Show()
        self.ui_logo:SetIndex(0)
        local image_logo = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_main/Logo/Logo")
        if image_logo then
            image_logo:SetImage("Data/Art/UI_new/login_logo_vn.png")
            image_logo:SetLocalScale(cc.p(0.85, 0.85))
            image_logo:SetLocalPos(cc.p(0.0, 140.0))
        end
    else
        self.ui_logo:Hide()
    end
    --
    self:_DoLoginBegin()
    --
    AppUser.AddUpdate("LoginView", function(_delta) self:Update(_delta) end)
end

function LoginView:Over()
    --
    AppUser.RemoveUpdate("LoginView")
    --

end

function LoginView:Update(delta)
    
    --BT服在切换账号的时候就不主动调用登陆
    if ProductLine.UseBT  and SdkMgr.switch_account then
        return
    end

    --
    if self.login_calback == true then
        self.login_calback = false
        self.ui_info:Hide()
        --
        LoginMgr.GetTermsService(function () self:_DoLoginComplete() end)
    end

    --
    if self.login_type == 0 then
        -- do nothing.
    else
        if     self.login_type == 1 then
            self.login_type = 0
            SdkMgr.CallLogin(function () self.login_calback = true end, "WXLogin")
        elseif self.login_type == 2 then
            self.login_type = 0
            SdkMgr.CallLogin(function () self.login_calback = true end, "QQLogin")
        elseif self.login_type == 3 then
            self.login_type = 0
            SdkMgr.CallLogin(function () self.login_calback = true end, "")
        end

        if self.login_type == 0 then
            self.ui_left:Hide()
            self.ui_logo:Hide()
            --self.ui_info:Hide()
            self.ui_button:Hide()
            self.btn_tag:Hide()
        end
    end
end

function LoginView:_DoLoginBegin()
    --
    self.login_calback = false
    self.login_type    = 0
    self.ui_info:Show()

    --
    if SdkMgr.CallGetLoginType() == "0" then
        --边锋登录
        self.ui_info:SetIndex(1)
        self.ui_info_CC_login_type:SetIndex(0)
        --
        self.login_type = 3
    else
        --第三方登录
        self.ui_info:SetIndex(1)
        self.ui_info_CC_login_type:SetIndex(1)
    end
end

function LoginView:_DoLoginComplete()
    print("LoginView:_DoLoginComplete()")

    self.ui_left:Show()
    if SdkMgr.CallGetShowLogo() == true then
        self.ui_logo:Show()
    else
        self.ui_logo:Hide()
    end
    self.ui_info:SetIndex(0)
    self.ui_info:PlayShow()
    if ProductLine.GetUseAnnouncement() == true then
        self.ui_button:Show()
        self.btn_tag:Hide()

        if ProductLine.efunXM then
            self.ui_btn_cs:Show()
        else
            self.ui_btn_cs:Hide()
        end
    else
        self.ui_button:Hide()
        self.btn_tag:Hide()
        if ProductLine.efunXM then
            self.ui_btn_cs:Show()
        else
            self.ui_btn_cs:Hide()
        end
    end

    self:_DoLastLoginInfo()
end

-- 根据上次登录信息显示服务器
function LoginView:_DoLastLoginInfo()
    if nil ~= LoginMgr.last_login_info and "" ~= LoginMgr.last_login_info and nil ~= LoginMgr.last_login_info.serverId then
        local serverId = tonumber(LoginMgr.last_login_info.serverId)
        if 0 == serverId then
            self:_UpdateServerStatus("login_server_maintenance", 0)
        else
            self:_UpdateServerStatus(LoginMgr.last_login_info.serverName, tonumber(LoginMgr.last_login_info.serverState))
        end
    else
        self:_UpdateServerStatus("login_server_maintenance", 0)
    end
end

-- 刷新服务器状态
function LoginView:_UpdateServerStatus(serverName, state)
    -- 服务器名
    self.ui_info_login_label_server:SetTextStr(serverName)

    -- 状态
    if state > 3 then
        self.ui_info_login_CC_status:SetIndex(0)
    else
        self.ui_info_login_CC_status:SetIndex(state)
    end

    -- 登录按钮
    if     state == 0 then -- 不显示
        UIbtn.ForbidBtn(self.ui_info_login_btn_enter)
    elseif state == 1 then -- 火爆
        UIbtn.ActiveBtn(self.ui_info_login_btn_enter)
    elseif state == 2 then -- 流畅
        UIbtn.ActiveBtn(self.ui_info_login_btn_enter)
    elseif state == 3 then -- 维护
        UIbtn.ForbidBtn(self.ui_info_login_btn_enter)
    else
        UIbtn.ForbidBtn(self.ui_info_login_btn_enter)
    end
end

function LoginView:_DoJumpToAppStore()
    local normal_url = nil
    local channel_id = SdkMgr.CallGetChannelId()
    -- 获得服务器channel.xml文件
    local local_xml_path = wolf.Utility:GetUserSaveDirectory() .. "channel.xml"
    local code = wolf.Downloader:ReadUrlToFile("http://qqsgmgr.bianfeng.com/frontVersion/"..ConstantConfig.buildChannel.."/channel.xml", local_xml_path)
    if 0 == code then
        local xmlParser = require("src.wolf.utility.xmlParser").new()
        local nodeRemote = xmlParser:loadFile(local_xml_path)
        local sizeRemote = nodeRemote.versions:numChildren()

        for i=1, sizeRemote do
            local temNodeRemote = nil
            if 1 == sizeRemote then
                temNodeRemote = nodeRemote.versions.channel
            else
                temNodeRemote = nodeRemote.versions.channel[i]
            end
            local remoteVersion = temNodeRemote["@ID"]
            if channel_id == remoteVersion then
                normal_url = temNodeRemote["@url"]
                break
            end
        end
    end

    if normal_url ~= nil then
        Utils.JumpToBrowser(normal_url)
    else
        -- do nothing.
    end
end

function LoginView:_DoEnterGame()

    local channel_id = SdkMgr.CallGetChannelId()

    if "11000020" == channel_id then
        MessageInfo.ShowMsg("Vui lòng tải phiên bản mới nhất trên trang chủ để tiếp tục chơi!")
        return
    end

    if not self._select then
        MessageInfo.ShowMsgError("login_service_limit_tip")
        return
    end

    -- 强制更新逻辑
    if ClientLocalData.CompareVersion(ConstantConfig.buildVersion, "0.0.0.0") == -1 then
        MessageBox.ShowMsg("hot_update_jump_appstore", "hot_update_jump", function()
            self:_DoJumpToAppStore()
        end)
        
    else
        if self:_CanUseNativeAccountDialog() and tostring(ClientLocalData.UserInfo.web_logged_in or "0") ~= "1" then
            self:_OpenAccountLoginDialog(function()
                self:_DoEnterGame()
            end)
            return
        end
        local function callback()
            local function cb()
                if Network.IsConnect() then
                    -- 向自己的游戏服务器发送信息
                    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
                        if ClientLocalData.new_account and tostring(ClientLocalData.UserInfo.web_logged_in or "0") ~= "1" then
                            LoginMgr.SignIn()
                        else
                            LoginMgr.LoginGameServer()
                        end
                    else
                        LoginMgr.LoginVerify()
                    end
                else
                    print("LoginView.EnterGame connect error")
                end
            end
            LoginMgr.ConnectGameServer(LoginMgr.last_login_info.serverHost, LoginMgr.last_login_info.serverTcpPort, LoginMgr.last_login_info.serverId, cb)
        end

        -- 保存当前登录的服务器地址
        RecentServerData.InitServerInfo(LoginMgr.last_login_info)
        --
        LoginMgr.GetServerInfo(LoginMgr.last_login_info.serverId, function ( ... )
            --
            if LoginMgr.last_login_info.serverState == 0 or LoginMgr.last_login_info.serverState == 3 then
                -- 不能进入游戏
                self:_DoLastLoginInfo()
            else
                LoginMgr.GetAlphaVersion(callback)
            end
        end)
        
        --
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.LoginButtonClick)
    end
end

function LoginView:_DoShowServerList()
    local function callback( ... )
        self:_DoLastLoginInfo()
    end

    LoginMgr.GetRealmListInfo(function ( ... )
        PageMgr.OpenView("src.app.login.view.LoginServerListView", Common.Pack(callback), Common.Pack(nil), false)
    end)
end

function LoginView:_CanUseNativeAccountDialog()
    return LuaJavaBridge ~= nil and LuaJavaBridge.isAndroid == true and type(LuaJavaBridge.callStaticMethod) == "function"
end

function LoginView:_GetWebBaseUrl()
    local host = (LoginFileServer and LoginFileServer.host) or ""
    host = tostring(host):gsub("^https?://", ""):gsub(":%d+.*$", ""):gsub("/.*$", "")
    if host == "" or host == "127.0.0.1" or host == "localhost" then
        host = "160.250.133.81"
    end
    local webPort = (string.find(host, "^192%.168%.") or host == "127.0.0.1" or host == "localhost") and ":8088" or ""
    return "http://" .. host .. webPort .. "/qqsg"
end

function LoginView:_OpenAccountLoginDialog(onSuccess)
    if not self:_CanUseNativeAccountDialog() then
        if onSuccess then onSuccess() end
        return
    end
    local curUser = tostring(ClientLocalData.UserInfo.user_name or "")
    local webUrl = self:_GetWebBaseUrl()
    local cjson = require("cjson_safe")
    LuaJavaBridge.callStaticMethod("org/cocos2dx/lua/AppActivity", "showAccountLoginDialog", {
        curUser,
        webUrl,
        function(payload)
            if type(payload) ~= "string" or payload == "" then return end
            local data = cjson and cjson.decode(payload) or nil
            if type(data) == "table" and data.ok == true and data.username and data.username ~= "" then
                ClientLocalData.UserInfo.user_name = tostring(data.username)
                ClientLocalData.UserInfo.password = tostring(data.password or "")
                ClientLocalData.UserInfo.web_logged_in = "1"
                ClientLocalData.new_account = false
                ClientLocalData.SaveUserInfo()
                MessageInfo.ShowMsg("Đã đăng nhập tài khoản: " .. tostring(data.username))
                if onSuccess then
                    onSuccess()
                end
            end
        end
    }, "(Ljava/lang/String;Ljava/lang/String;I)V")
end

function LoginView:_DoShowDebugInfo()
    local function callback( ... )
        LoginMgr.GetLastLoginInfo(function ( ... )
            self:_DoLastLoginInfo()
        end)
    end

    PageMgr.OpenView("src.app.login.view.LoginDebugView", Common.Pack(callback), Common.Pack(nil), false)
end

return LoginView