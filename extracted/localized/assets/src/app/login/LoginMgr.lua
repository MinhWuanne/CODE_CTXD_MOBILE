LoginMgr = tableEx("LoginMgr", LoginMgr)

function LoginMgr.Init()
    --
    LoginMgr.server_area_list      = nil
    LoginMgr.server_record_list    = nil
    LoginMgr.server_recommend_list = nil
    --
    LoginMgr.last_login_info       = nil
end

function LoginMgr.Free()
    --
    LoginMgr.server_area_list      = nil
    LoginMgr.server_record_list    = nil
    LoginMgr.server_recommend_list = nil
    --
    LoginMgr.last_login_info       = nil
end

function LoginMgr.Start()
    --
    AudioMgr.PlayMusic(AudioMgr.MusicType.LoginBg)
    --
    RecentServerData.Init()
    --
    SdkMgr.CallInitResData()
    --
    LoginMgr.ui_login  = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/login_main.layout")
    --
    PageMgr.OpenView("src.app.login.view.LoginView", Common.Pack(nil), Common.Pack(nil), true)
end

function LoginMgr.Over()
    PageMgr.CloseMgrViews("LoginMgr")
    --
    LoginMgr.ui_login = nil
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/login_main.layout")
end

function LoginMgr.OverUI()
    LoginMgr.ui_login = nil
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/login_main.layout")
end

-------- HTTP -------------------------------------------------------------------------------------------------------------------
--获取当前大版本号
function LoginMgr.GetMaxVersion()
    local strs = string.split(ClientLocalData.ClientVersion(), ".")
    local max_version = strs[1].."."..strs[2].."."..strs[3]

    return max_version
end

--服务条款
function LoginMgr.GetTermsService(call_back)
    local isAccecpt = RoleLocalData.GetValueForKey("isAccecpt")
    --
    if not isAccecpt and ProductLine.GetUseTermsService() == true then
        PageMgr.OpenView("src.app.roleInfo.view.TermsService",{true},{ function () LoginMgr.GetAnnouncementInfo(call_back) end })
        --
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShowTermsService)
    else
        LoginMgr.GetAnnouncementInfo(call_back)
        -- 检查实名认证情况
        SdkMgr.CallGetRealName()
    end
end

--游戏公告
function LoginMgr.GetAnnouncementInfo(call_back)
    local function Recv(evt_data)
        Waiting.Hide()
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data then
            if UserDefine.MsgRecvOK == recv_data.state then
                --
                RoleInfoMgr.proclamation = recv_data.data
                --
                if ProductLine.useEfun == true then
                    LoginMgr.GetLastLoginInfo(call_back)
                else
                    PageMgr.OpenView("src.app.login.view.LoginAnnouncement", Common.Pack(recv_data.data.announcement, recv_data.data.title, call_back))
                end
            else
                print("http getLoginAnnouncement error : " .. recv_data.data.msg)
                --
                PageMgr.OpenView("src.app.login.view.LoginAnnouncement", Common.Pack("", "", call_back), Common.Pack(nil))
            end
        else
            print("http getLoginAnnouncement not answer ...")
            MessageBox.ShowMsg(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_time_out"), "", function() LoginMgr.GetAnnouncementInfo(call_back) end)
        end
    end
    --

    if ProductLine.GetUseAnnouncement() == true then
        Waiting.Show()
        local net_msg = {}
        net_msg["productId"] = LoginFileServer.product_id
        net_msg["channel"] = SdkMgr.channel_id
        net_msg["userId"] = SdkMgr.uid or "ff3c5720fd5541bd856ad73a589bfe3c"
        net_msg["yx"] = SdkMgr.LoginMsg.thirdparty or "bianfeng"
        Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "game@getLoginAnnouncement", net_msg, Recv)
        print("http getLoginAnnouncement begin!")
    else
        LoginMgr.GetLastLoginInfo(call_back)
    end
end

--获得玩家最近登录的服务器信息
function LoginMgr.GetLastLoginInfo(call_back)
    local function Recv(evt_data)
        Waiting.Hide()
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data then
            if UserDefine.MsgRecvOK == recv_data.state then
                -- 老玩家首次进灰度服务器，切换至灰度状态后，服务显示上次选择的
                if RecentServerData.ServerInfo.serverId ~= nil and RecentServerData.ServerInfo.record == 1 then
                    LoginMgr.last_login_info = RecentServerData.GetServerInfo()
                else
                    LoginMgr.last_login_info = recv_data.data
                end
                --
                if call_back ~= nil then call_back() end
                --
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GetLastLoginInfo)
            else
                print("http getLastLoginInfo error : " .. recv_data.data.msg)
                MessageBox.ShowMsg(recv_data.data.msg, "net_chongshi", function() LoginMgr.GetLastLoginInfo(call_back) end)
                --
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GetLastLoginInfoFail)
            end
        else
            print("http getLastLoginInfo not answer ...")
            MessageBox.ShowMsg(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_time_out"), "", function() LoginMgr.GetLastLoginInfo(call_back) end)
            --
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GetLastLoginInfoFail)
        end
    end

    Waiting.Show()
    local net_msg = {}
    net_msg["productId"] = LoginFileServer.product_id
    net_msg["channel"] = SdkMgr.channel_id
    net_msg["tagId"] = SdkMgr.GetWhiteCode()
    net_msg["version"] = LoginMgr.GetMaxVersion()
    net_msg["userId"] = SdkMgr.uid or "ff3c5720fd5541bd856ad73a589bfe3c"
    net_msg["yx"] = SdkMgr.LoginMsg.thirdparty or "bianfeng"
    Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "getLastLoginInfo", net_msg, Recv)
    print("http getLastLoginInfo begin!")
end

--获得所有游戏大区的信息
function LoginMgr.GetRealmListInfo(call_back)
    local function Recv(evt_data)
        Waiting.Hide()
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data then
            if UserDefine.MsgRecvOK == recv_data.state then
                --
                LoginMgr.server_area_list = recv_data.data
                --
                if LoginMgr.server_record_list == nil or LoginMgr.server_recommend_list == nil then
                    LoginMgr.GetRecommendInfo(call_back)
                else
                    if call_back ~= nil then call_back() end
                end
                -- 埋点
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GetServerListSuccess)
            else
                print("http getGameServerList error : " .. recv_data.data.msg)
                -- 埋点
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GetServerListFailure)
                MessageBox.ShowMsg(recv_data.data.msg, "net_chongshi", function() LoginMgr.GetRealmListInfo(call_back) end)
            end
        else
            print("http getGameServerList not answer ...")
            MessageBox.ShowMsg(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_time_out"), "", function() LoginMgr.GetRealmListInfo(call_back) end)
        end
    end

    Waiting.Show()
    local net_msg = {}
    net_msg["productLineId"] = LoginFileServer.product_id
    net_msg["tagId"] = SdkMgr.GetWhiteCode()
    net_msg["channel"] = SdkMgr.channel_id
    net_msg["version"] = LoginMgr.GetMaxVersion()
    net_msg["userId"] = SdkMgr.uid or "null"
    net_msg["yx"] = SdkMgr.LoginMsg.thirdparty or "bianfeng"
    Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "getGameServerList", net_msg, Recv)
    -- 埋点
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GetServerList)
end

--获得玩家最近登录服务器列表和推荐服务器列表
function LoginMgr.GetRecommendInfo(call_back)
    local function Recv(evt_data)
        Waiting.Hide()
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data then
            if UserDefine.MsgRecvOK == recv_data.state then
                LoginMgr.server_record_list = recv_data.data.recentList
                LoginMgr.server_recommend_list = recv_data.data.recommandList
                --
                if call_back ~= nil then call_back() end
            else
                print("http getRecommendInfo error : " .. recv_data.data.msg)
                MessageBox.ShowMsg(recv_data.data.msg, "net_chongshi", function() LoginMgr.GetRecommendInfo(call_back) end)
            end
        else
            print("http getRecommendInfo not answer ...")
            MessageBox.ShowMsg(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_time_out"), "", function() LoginMgr.GetRecommendInfo(call_back) end)
        end
    end 

    Waiting.Show()
    local net_msg = {}
    net_msg["productLineId"] = LoginFileServer.product_id
    net_msg["tagId"] = SdkMgr.GetWhiteCode()
    net_msg["channel"] = SdkMgr.channel_id
    net_msg["version"] = LoginMgr.GetMaxVersion()
    net_msg["userId"] = SdkMgr.uid or "ff3c5720fd5541bd856ad73a589bfe3c"
    net_msg["yx"] = SdkMgr.LoginMsg.thirdparty or "bianfeng"
    Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "getRecommendInfo", net_msg, Recv)
end

--获得服务器状态
function LoginMgr.GetServerInfo(server_id, call_back)
    local function Recv(evt_data)
        Waiting.Hide()
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data then
            if UserDefine.MsgRecvOK == recv_data.state then
                LoginMgr.last_login_info = recv_data.data
                --
                if call_back ~= nil then call_back() end
            else
                print("http getServerInfo error : " .. recv_data.data.msg)
                MessageBox.ShowMsg(recv_data.data.msg, "net_chongshi", function() LoginMgr.GetServerInfo(server_id, call_back) end)
            end
        else
            print("http getServerInfo not answer ...")
            MessageBox.ShowMsg(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_time_out"), "", function() LoginMgr.GetServerInfo(server_id, call_back) end)
        end
    end 

    Waiting.Show()
    local net_msg = {}
    net_msg["productId"] = LoginFileServer.product_id
    net_msg["serverId"]  = server_id  
    net_msg["tagId"]     = SdkMgr.GetWhiteCode()
    net_msg["channel"]   = SdkMgr.channel_id
    net_msg["version"]   = LoginMgr.GetMaxVersion()
    net_msg["yx"]        = SdkMgr.LoginMsg.thirdparty or "bianfeng"
    Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "getServerInfoByServerId", net_msg, Recv)
end

--获得当前服务器的热更列表
function LoginMgr.GetAlphaVersion(callback)
    Utils.Delay(function ( ... )
        if LoginFileServer.UpdateVersionInfo ~= nil then
            local has_alpha  = tonumber(ClientLocalData.UserInfo.alpha_updated)
            local need_alpha = 0
            for idx = 1, #LoginFileServer.UpdateVersionInfo.alphaServerList do
                if tonumber(LoginFileServer.UpdateVersionInfo.alphaServerList[idx]) == tonumber(LoginMgr.last_login_info.serverId) then
                    need_alpha = 1
                    break
                end
            end

            local alpha_version = "0.0.0.0"
            for idx = 1, #LoginFileServer.UpdateVersionInfo.versionInfoList do
                local data = LoginFileServer.UpdateVersionInfo.versionInfoList[idx]
                if data.isAlpha == 1 and ClientLocalData.CompareVersion(data.version, alpha_version) == 1 then
                    alpha_version = data.version
                    break
                end
            end

            -- 若没有灰度版本，只有普通模式，清楚灰度下载的资源
            if alpha_version == "0.0.0.0" then
                need_alpha = 0
                cc.FileUtils:getInstance():removeDirectory(wolf.Utility:GetUserSaveDirectory() .. "Alpha/")
            end

            if has_alpha ~= need_alpha then
                --
                local pre_paths = cc.FileUtils:getInstance():getSearchPaths()
                local root_path = ""
                for idx = 1, #pre_paths do
                    if string.find(pre_paths[idx], "Alpha/") == nil and pre_paths[idx] ~= wolf.Utility:GetUserSaveDirectory() then
                        root_path = pre_paths[idx]
                    end
                end
                --
                if need_alpha == 1 then
                    -- 已是普通模式，选择测试服
                    ClientLocalData.UserInfo.alpha_updated = "1"
                    ClientLocalData.SaveUserInfo()
                    --
                    local cur_paths = {}
                    table.insert(cur_paths, wolf.Utility:GetUserSaveDirectory() .. "Alpha/")
                    table.insert(cur_paths, root_path)
                    table.insert(cur_paths, wolf.Utility:GetUserSaveDirectory())
                    cc.FileUtils:getInstance():setSearchPaths(cur_paths)
                else
                    -- 已是灰度模式，选择非测试服
                    ClientLocalData.UserInfo.alpha_updated = "0"
                    ClientLocalData.SaveUserInfo()
                    --
                    local cur_paths = {}
                    table.insert(cur_paths, wolf.Utility:GetUserSaveDirectory())
                    table.insert(cur_paths, root_path)
                    cc.FileUtils:getInstance():setSearchPaths(cur_paths)
                end
                --
                RecentServerData.ServerInfo.record = 1
                RecentServerData.SaveServerInfo()
                --
                wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/login_main.layout")
                wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/select_server.layout")
                --
                AppSystem.RestartLua()
            else
                -- 正常进入游戏
                callback()
            end
        else
            -- Error
            callback()
        end
    end, 0.0)
end

-------- Socket -------------------------------------------------------------------------------------------------------------------
--获得数据的接口
function LoginMgr.ConnectGameServer(server_host, server_port, server_id, callback)
    --
    LoginMgr.host     = server_host
    LoginMgr.port     = server_port
    LoginMgr.serverId = server_id
    --
    Network.ClearMsg()
    Network.Connect(LoginMgr.port, LoginMgr.host, callback)
end

--校验第三方登录信息
function LoginMgr.LoginVerify()
    -- sdk向自己的服务器验证
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if ProductLine.useMobo then
                SdkMgr.uid = recv_data.data.userId
                FuncCheckMgr.SetUserId(SdkMgr.uid)
            end
            -- 获取游戏服账号
            LoginMgr.GetRoleList()
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.LoginGameSuccess)
        else
            SdkMgr.LoginSuccess = false
            -- 重新登录
            MessageBox.ShowMsg(recv_data.data.msg, "net_chongshi", function() SdkMgr.CallLogin(LoginMgr.LoginVerify) end)
        end
    end
    print("will send deviceId")
    local net_msg = {}
    net_msg["thirdparty"] = SdkMgr.LoginMsg.thirdparty
	--by huangds. 2018/7/5
    --net_msg["sid"] = SdkMgr.LoginMsg.session
	net_msg["sid"] = SdkMgr.LoginMsg.uid
    net_msg["deviceId"] = SdkMgr.deviceId
    net_msg["channelId"] = SdkMgr.channel_id
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        net_msg["clientType"] = "PC"
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        net_msg["clientType"] = "IOS"
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        net_msg["clientType"] = "ANDROID"
        if ProductLine.efunAnroidTS == true then
            net_msg["clientType"] = "ANDROID_EFUN_TSTORE"
        end
        if ProductLine.UseSwMyCard == true then
            net_msg["clientType"] = "ANDROID_MYCARD"
        end
    end
    if ProductLine.UseSixWaves == true then
        print("trace:"..tostring(net_msg))
        Network.Send_A("foreignArea@login", net_msg, Recv)
    elseif ProductLine.useEfun == true then
        print("trace:"..tostring(net_msg))
        print("efun@login")
        net_msg["timeStamp"] = EfunSdkData.user_info.timestamp
        net_msg["sign"]      = EfunSdkData.user_info.sign
        print(net_msg)

        Network.Send_A("efun@login", net_msg, Recv)
    elseif ProductLine.efunRPIN then
        net_msg["timeStamp"] = EfunRPINSdkData.user_info.timestamp
        net_msg["sign"]      = EfunRPINSdkData.user_info.sign
        Network.Send_A("indonesia@login", net_msg, Recv)
    elseif ProductLine.efunXM then
        net_msg["timeStamp"] = EfunXMSdkData.user_info.timestamp
        net_msg["sign"]      = EfunXMSdkData.user_info.sign
        Network.Send_A("xm@login", net_msg, Recv)
    elseif ProductLine.useMobo == true then
        print("trace:"..tostring(net_msg))
        print("mobo@login")
        net_msg["accessToken"] = SdkMgr.uid
        net_msg["sid"] = nil
        print(net_msg)

        Network.Send_A("vietnam@login", net_msg, Recv)
    elseif ProductLine.UseJPSixWaves == true then
        print("trace:"..tostring(net_msg))
        Network.Send_A("JP@login", net_msg, Recv)
    else
        Network.Send_A("ymn@login", net_msg, Recv)
    end
end

-- 注册用户
function LoginMgr.SignIn()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            LoginMgr.LoginGameServer()
            -- 修改状态
            ClientLocalData.new_account = false
        else
            print("SignIn error: " .. recv_data.data.msg)
        end
    end

    local net_msg = {}
    net_msg["userName"] = ClientLocalData.UserInfo.user_name
    net_msg["password"] = ClientLocalData.UserInfo.password
    net_msg["yx"]       = SdkMgr.LoginMsg.thirdparty or "bianfeng"
    Network.Send_A("user@createUser", net_msg, Recv)
end

--登录 游戏服务器
function LoginMgr.LoginGameServer()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            FuncCheckMgr.SetUserId(recv_data.data.userId)
            -- 获取游戏服账号
            LoginMgr.GetRoleList()
            -- 埋点
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.LoginGameSuccess)
        else
            print("Login error: " .. tostring(recv_data.data and recv_data.data.msg))
            if tostring(ClientLocalData.UserInfo.web_logged_in or "0") == "1" then
                ClientLocalData.UserInfo.web_logged_in = "0"
                ClientLocalData.SaveUserInfo()
                MessageInfo.ShowMsgError(tostring((recv_data.data and recv_data.data.msg) or "Sai tài khoản hoặc mật khẩu!"))
            else
                LoginMgr.SignIn()
            end
            -- 埋点
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.LoginGameFailure)
        end
    end

    local net_msg = {}
    net_msg["userName"] = ClientLocalData.UserInfo.user_name
    net_msg["password"] = ClientLocalData.UserInfo.password
    local seq = Network.Send_A("user@login", net_msg, Recv)
    if Network.NET_SEQ_NULL == seq then
        --MessageBox.ShowMsg("登录失败", "")
    end
end

--获取用户列表
function LoginMgr.GetRoleList()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local role = recv_data["data"]["playerList"][1]
            if not role then
                LoginMgr.CreateRole()
            else
                LoginMgr.LoginRole(role.playerId, function(arg_data)
                    --
                    SdkMgr.CallSubmitData("enterServer", tostring(arg_data.playerId), tostring(arg_data.playerName), tostring(arg_data.playerLv), "0", arg_data.createTime,arg_data.spendMoney)
                    --
                    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLoginSuccess)
                    if role.forceId ~= 0 then
                        LoginMgr.GetRoleInfo(role["playerId"], function()
                            --统计用户信息
                            Network.InLogin()
                            SdkMgr.CheckPayStore()
                            WorldMgr.SetFromLogin(true)
                            SdkMgr.CallAddWall(false, function()
                                if WKfyzMgr.IsCanInKfyz() == true then
                                    PageMgr.EnterScene("EptScene")
                                else
                                    PageMgr.EnterScene("WorldScene")
                                end
                            end)
                        end)
                    else
                        FuncCheckMgr.GetFuncIsDone(FuncCheckMgr.TP.GAMESTORY, function(result)
                            Network.InLogin()
                            if result then
                                PageMgr.EnterScene("CountryScene")
                            else
                                if not ProductLine.UseMainland and ConstantConfig.buildChannel ~= "411" then
                                    PageMgr.EnterScene("ShowScene")
                                elseif ConstantConfig.isMinPack then
                                    PageMgr.EnterScene("CountryScene")
                                else
                                    PageMgr.EnterScene("ShowScene")
                                end
                                
                            end
                        end)
                    end
                    --同步语言信息
                    if ProductLine.efunRPIN == true then
                        local net_msg = {}
                        net_msg["languageId"] = ClientLocalData.UserInfo.language
                        Network.Send_A("player@setPlayerLanguage", net_msg, nil)
                    end
                end)
            end
        else
            print(recv_data.data.msg)
            SdkMgr.CallLoginOut()
        end
    end

    local net_msg = {}
    net_msg["serverId"] = LoginMgr.serverId
    Network.Send_A("getRoleList", net_msg, Recv)
end

-- 创角
function LoginMgr.CreateRole()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --

            local data = recv_data.data
            PlayerData.InitID(data)
            if data.cbTestState then
                PageMgr.OpenView("src.app.common.view.UIDialogBox",
                    Common.Pack("  ", Utils.GenerateHtmlStr({data.cbTestState, "new_common", 25}), nil--[[txt2]], "san_slg_btn_common_ok", function ( ... )

                    end))
                return
            end

            LoginMgr.LoginRole(recv_data.data.playerId, function(arg_data)
                --
                SdkMgr.CallSubmitData("createRole", tostring(arg_data.playerId), tostring(arg_data.playerName), tostring(arg_data.playerLv), "0", arg_data.createTime)
                SdkMgr.CallSubmitData("enterServer", tostring(arg_data.playerId), tostring(arg_data.playerName), tostring(arg_data.playerLv), "0", arg_data.createTime)
                SdkMgr.UpdateHeadPic("")
                
                --
                FuncCheckMgr.GetFuncIsDone(FuncCheckMgr.TP.GAMESTORY,function(result)
                    Network.InLogin()
                    if result then
                        PageMgr.EnterScene("CountryScene")
                    else
                        if not ProductLine.UseMainland and ConstantConfig.buildChannel ~= "411" then
                            PageMgr.EnterScene("ShowScene")
                        elseif ConstantConfig.isMinPack then
                            PageMgr.EnterScene("CountryScene")
                        else
                            PageMgr.EnterScene("ShowScene")
                        end
                    end
                end)
                --同步语言信息
                if ProductLine.efunRPIN == true then
                    local net_msg = {}
                    net_msg["languageId"] = ClientLocalData.UserInfo.language
                    Network.Send_A("player@setPlayerLanguage", net_msg, nil)
                end
            end)
            -- 埋点
            TrackerMgr.SendRegisterUserAccount(nil)--热云
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.CreateRole)--魔方
        else
            print(recv_data.data.msg)
            SdkMgr.CallLoginOut()
        end
    end

    local net_msg = {}
    -- 优先第三方用户名
    if SdkMgr.LoginMsg ~= nil and SdkMgr.LoginMsg.username ~= nil then
        net_msg["playerName"] = SdkMgr.LoginMsg.username
    else
        net_msg["playerName"] = tostring(wolf.Random:GetInstance():Rand(10000000))
    end
    net_msg["serverId"] = LoginMgr.serverId
    Network.Send_A("createRole", net_msg, Recv)
end

-- 登录角色
function LoginMgr.LoginRole(playerId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            PlayerData.InitSimple(recv_data.data)
            --
            print("LoginMgr.LoginRole")
            RoleInfoMgr.SynchronizePush(recv_data.data.serverTime)
            local data = {}
            data.userId    = SdkMgr.uid
            data.name      = recv_data.data.playerName
            data.player_lv = recv_data.data.playerLv or 1
            data.serverId  = string.format("%s%04d", tostring(LoginFileServer.product_id),recv_data.data.serverId)
            TrackerMgr.SendUserAccount(data)
            if callback then
                callback(recv_data.data)
            end
            LoginMgr.UpdatePhoneInfo()
        else
            print(recv_data.data.msg)
            SdkMgr.CallLoginOut()
        end
    end
    Network.Send_A("loginRole", {playerId = playerId}, Recv)
end

function LoginMgr.UpdatePhoneInfo( )
    if not ProductLine.UseMainland then
        return
    end

    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

        else

        end
    end
    Network.Send_B("player@updatePhoneInfo", {idfa = SdkMgr.CallGetIDFA(),idfv = SdkMgr.CallGetIDFV(),imei = SdkMgr.CallAndroidIMEI(),androidId = SdkMgr.CallGetAndroidId()}, Recv)
end

--获取玩家信息
function LoginMgr.GetRoleInfo(player_id, callback)
    PlayerData.id = player_id

    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --

            print("recv_data") print(recv_data)
            PlayerData.Init(recv_data["data"])
            --
            ValueModify.Init(recv_data["data"]["updateData"])
            --
            ValueConst.Init(recv_data["data"]["constantsData"])
            --
            UnLockMgr.InitList(recv_data["data"]["funcList"])
            --
            RedPointMgr.InitList(recv_data["data"]["prompts"])   
            --
            WJjbhMgr.InitJjbhSeason(recv_data["data"]["season"])
            --
            WKfyzMgr.InitKfyzData(recv_data["data"]["yzObject"])
            --
            SdkMgr.SetPayInfos(recv_data["data"]["payInfos"])  
            --
            VersionMgr.InitVersionInfo(recv_data["data"]["swList"])  
            --
            local loginday = recv_data["data"]["loginDays"]
            if ProductLine.useEfun == true and loginday ~= nil then
                if loginday > 0 then
                    TrackerMgr.SendEfunTrace(TrackerMgr.UserEventKey.LoginDay,loginday)
                end
            end
            SdkMgr.CallSubmitData("enterServer")

            if nil == ClientLocalData.UserInfo["auto_play_voice"] then
                ChatMgr.auto_play_voice = PlayerData.player_lv >= 13
            end
            
            if callback then
                callback()
            end
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GetRoleInfo)
        else
            print(recv_data.data.msg)
            SdkMgr.CallLoginOut()
        end
    end

    local net_msg = {}
    -- net_msg["playerId"] = player_id
    Network.Send_A("getRoleInfo", net_msg, Recv)
end

