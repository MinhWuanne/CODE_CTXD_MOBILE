YmnSdkMgr = YmnSdkMgr or {}

YmnSdkMgr.StateCode =
{
    ACTION_RET_PLATFORM_ENTER               = 109,
    ACTION_RET_PLATFORM_BACK                = 110,
    
    ACTION_RET_PAUSE_PAGE                   = 111,
    ACTION_RET_EXIT_PAGE                    = 112,
    
    ACTION_RET_ANTIADDICTIONQUERY           = 113,
    ACTION_RET_REALNAMEREGISTER             = 114,

    ACTION_RET_PAYRESULT_SUCCESS            = 200,

    ACTION_SHARE_SUCCESS                    = 801, -- 分享成功
    ACTION_SHARE_FAILED                     = 802, -- 分享失败
    ACTION_SHARE_FAILED_LIMITED             = 803, -- 分享拒绝权限
    ACTION_SHARE_FAILED_UNKNOW              = 804, -- 分享未知状态

    ACTION_REAL_NAME_HAS_AUTH               = 901, -- 已进行实名认证
    ACTION_REAL_NAME_NOT_AUTH               = 902, -- 未进行实名认证
    ACTION_REAL_NAME_AUTH_SUCCESS           = 903, -- 实名认证成功
    ACTION_REAL_NAME_AUTH_FAILED            = 904, -- 实名认证失败
}

function YmnSdkMgr.Init()
    --
end

function YmnSdkMgr.Free()
    --
end

function YmnSdkMgr.Start()
    --
    YmnSdkMgr.CallRegisterListener()
    YmnSdkMgr.CallInitSdk()
end

-- 有猫腻用户系统和支付系统监听
function YmnSdkMgr.YmnCallBack(code, args)
    if code == YmnSdkMgr.StateCode.ACTION_RET_PAYRESULT_SUCCESS then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("sdk_pay_info") end, 0.3)
    elseif code == YmnSdkMgr.StateCode.ACTION_SHARE_SUCCESS then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_success") end, 0.3)
        DoEvent.ResponseEvent(Evt.Evt_Share_Result)
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareComplete)
    elseif code == YmnSdkMgr.StateCode.ACTION_SHARE_FAILED then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_failed") end, 0.3)
    elseif code == YmnSdkMgr.StateCode.ACTION_SHARE_FAILED_LIMITED then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_failed_limit") end, 0.3)
    elseif code == YmnSdkMgr.StateCode.ACTION_SHARE_FAILED_UNKNOW then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_failed_unknow") end, 0.3)
    elseif code == YmnSdkMgr.StateCode.ACTION_REAL_NAME_HAS_AUTH then
        -- SdkMgr.hasAuth = true
        -- if     tonumber(msg) == 1 then
        --     SdkMgr.isNonage = true
        -- elseif tonumber(msg) == 2 then
        --     SdkMgr.isNonage = false
        -- end
    elseif code == YmnSdkMgr.StateCode.ACTION_REAL_NAME_NOT_AUTH then
        -- SdkMgr.hasAuth = false
    elseif code == YmnSdkMgr.StateCode.ACTION_REAL_NAME_AUTH_SUCCESS then
        -- SdkMgr.hasAuth = true
        -- --
        -- YmnSdkMgr.CallYmnCallFunction("queryRealNameStaus", nil, nil, nil)
    elseif code == YmnSdkMgr.StateCode.ACTION_REAL_NAME_AUTH_FAILED then
        -- SdkMgr.hasAuth = false
        -- SdkMgr.isNonage = true
    end
end

-- 注册回调函数
function YmnSdkMgr.CallRegisterListener()
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        -- do nothing.
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "registerYmnListener", { ls = function(args) SdkMgr.YmnCallBack(args) end })
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(args) SdkMgr.YmnCallBack(args) end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "setYmnCallBackFunc", { func }, "(I)V")
    end
end

-- 有猫腻初始化
function YmnSdkMgr.CallInitSdk()
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        SdkMgr.YmnCallBack("{\"code\":100, \"msg\":{}, \"deviceId\":\"1\"}")
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "ymnSdkInit", { })
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(args) SdkMgr.YmnCallBack(args) end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "setYmnInit", { func }, "(I)V")
    end
end

-- 用户登录
function YmnSdkMgr.CallLogin(callback, login_type)
    if "LAST" ~= login_type then
        YmnSdkMgr.login_type = login_type
    end
    
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        SdkMgr.YmnCallBack("{\"code\":102, \"msg\":{}, \"deviceId\":\"1\"}")
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "login", { })
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        if nil == YmnSdkMgr.login_type then YmnSdkMgr.login_type = "" end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "loginYmnSdk", { YmnSdkMgr.login_type }, "(Ljava/lang/String;)V")
    end
end

-- 用户登出
function YmnSdkMgr.CallLoginOut()
    SdkMgr.LoginSuccess = false
    SdkMgr.LoginMsg     = nil
    SdkMgr.uid          = nil
    SdkMgr.LoginOut     = true
end

-- 支付
local order_data = {
    order_id        = "",   -- 订单id
    product_id      = "",   -- 商品id
    product_price   = "",   -- 商品价格
    product_count   = "",   -- 商品数量
    product_name    = "",   -- 商品名称
    role_id         = "",   -- 角色id
    role_name       = "",   -- 角色名字
    role_grade      = "",   -- 角色等级
    role_banence    = "",   -- 剩余钻石
    server_id       = "",   -- 服务器id
    notify_url      = "",   -- 支付通知地址
    ext             = "",   -- 额外信息
}

local function _OrderData()
    local data = clone(order_data)
    data.product_name   = "diamond"
    data.order_id       = os.date("%Y-%m-%d_%H:%M:%S")
    data.role_id        = PlayerData.id
    data.role_name      = PlayerData.name
    data.role_grade     = PlayerData.player_lv
    data.role_banence   = ValueModify.GetValue(ValueModify.type.diamond)
    if SdkMgr.CallGetChannelId() == "22000127" then
        data.server_id  = LoginMgr.last_login_info.serverName or "unknow"
    else
        data.server_id  = PlayerData.serverId
    end
    data.notify_url     = PlayerData.ymnPayNotifyUrl
    data.ext            = PlayerData.uniqueId
    return data
end

-- 钻石订单的生成
function YmnSdkMgr.DiamondOrder(args)
    local data = _OrderData()
    data.product_id     = args.pid
    data.product_count  = 1
    data.product_price  = args.cost
    data.product_name = args.name
    return data
end

-- 创建订单
function YmnSdkMgr.CallPayment(args)
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        --
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "pay", args)
        TrackerMgr.SendChargeOrderRequest(args)
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func_name = "createCpOrders"
        if ProductLine.UseHWYMN then
            func_name = "createGpOrders"
        end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", func_name, { SdkMgr.cjson.encode(args) }, "(Ljava/lang/String;)V")
        TrackerMgr.SendChargeOrderRequest(args)
    end
end

function YmnSdkMgr.Pay(args,cb)
    --
    if ProductLine.UseBT or LoginFileServer.product_id == 83 or LoginFileServer.product_id == 84 then
        args.serverName = PlayerData.serverName
    end
    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if cb then
                cb(recv_data.data.orderId)
            else
                args.order_id = recv_data.data.orderId
                YmnSdkMgr.CallPayment(args)
            end
            --
            MessageInfo.ShowMsgError("sdk_pay_oder_info")
        else
            local texts = Utils.GenerateHtmlStr({"sdk_pay_oder_error_info", "new_common", 35})
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("title_chongzhi", texts, nil, "san_slg_common_ok", PageMgr.CloseView))
        end
    end
    --
    if not SdkMgr.hasAuth then
        if cc.PLATFORM_OS_ANDROID == TargetPlatform then
            YmnSdkMgr.AuthRealNameCallBack = function (  )
                if not SdkMgr.hasAuth or  SdkMgr.isNonage then -- 未成年不关闭弹窗view，如果强制关闭的话就退出游戏
                    MessageInfo.ShowMsgError("请去对应的认证界面认证身份证!")
                    return 
                end
                SdkMgr.GetRoleInfoComplete()
                MessageInfo.ShowMsgError("同步成功")
                return
            end
            YmnSdkMgr.CallYmnCallFunction("show_verify_realname", SdkMgr.cjson.encode({}))
            return
        end
        -- 未成年或者未实名的玩家不允许支付
        PageMgr.OpenView("src.app.addiction.view.addictionView", Common.Pack(nil), Common.Pack(nil), false)
    else
        if not PlayerData.isAuth then
            local net_msg = {}
            if SdkMgr.isNonage then
                net_msg["isAdult"] = 0
            else
                net_msg["isAdult"] = 1
            end
            net_msg["birthYear"] = SdkMgr.years or 0
            Network.Send_A("player@updatePlayerAdult", net_msg, function ( evt_data )
                local recv_data = Network.RecvEvt(evt_data)
                if UserDefine.MsgRecvOK == recv_data.state then
                    PlayerData.isAdult = net_msg["isAdult"]
                    PlayerData.isAuth = true
                    YmnSdkMgr.Pay(args)
                end
            end)
        else
            if nil ~= args then
                local net_msg = {}
                net_msg["pid"] = args.product_id
                net_msg["num"] = args.product_count
                Network.Send_A("ymn@createOrder", net_msg, Recv)
            else
                MessageInfo.ShowMsgError("sdk_pay_error_args")
            end
        end
    end
end

-- 设置悬浮窗的可见性
function YmnSdkMgr.CallSetToolBarVisible(visible)
    --
    local func  = ""
    if visible then
        func = "showToolBar"
    else
        func = "hideToolBar"
    end
    --
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", func, nil)
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", func, nil, "()V")
    end
end

function YmnSdkMgr.ChcekBTLogEvent()
    return SdkMgr.LogToBT
end

--上传任务等级信息
function YmnSdkMgr.CallSubmitData(event, playerId, playerName, playerLv, playerVip, createTime, spent)
    --bt服务器屏蔽几个用户日志
    if ProductLine.UseBT and YmnSdkMgr.ChcekBTLogEvent() then
        if event == "levelUp" then
            local lv = playerLv or ValueModify.GetValue(ValueModify.type.player_lv)
            local args = { tostring(lv) }
            YmnSdkMgr.CallYmnCallFunction("bt_onRoleLevelUpgrade", SdkMgr.cjson.encode(args))
        end
        return
    end
    SdkMgr.LogToBT = true
    local sid   = RecentServerData.ServerInfo.serverId
    local sname = RecentServerData.ServerInfo.serverName

    if ProductLine.UseBT then
        sid   = PlayerData.serverId
        sname = PlayerData.serverName
    end

    if playerId == nil then
        playerId = tostring(ValueModify.GetValue(ValueModify.type.player_id))
    end
    if playerName == nil then
        playerName = tostring(ValueModify.GetValue(ValueModify.type.player_name))
    end
    if playerLv == nil then
        playerLv = tostring(ValueModify.GetValue(ValueModify.type.player_lv))
    end
    if playerVip == nil then
        playerVip = tostring(ValueModify.GetValue(ValueModify.type.player_vip) or 0)
    end
    --
    local playerPower   = tostring(ValueModify.GetValue(ValueModify.type.player_fight) or 0)
    local playerDiamond = tostring(ValueModify.GetValue(ValueModify.type.diamond) or 0)
    if createTime == nil then
        if YmnSdkMgr.createTime == nil then
            YmnSdkMgr.createTime = 1528991130000
        end
        createTime = YmnSdkMgr.createTime
    else
        YmnSdkMgr.createTime = createTime
    end
    --
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        --
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        --
        local args = { playerId, playerName, playerLv, sid, sname, event }
        YmnSdkMgr.CallYmnCallFunction("submitData", SdkMgr.cjson.encode(args))

        if "22000500"  == SdkMgr.CallGetChannelId() and "createRole" == event then
            event = "getRoleInfo"
        end

        local args = {
            roleid       = playerId,
            rolename     = playerName,
            rolelevel    = playerLv,
            zoneid       = sid,
            zonename     = sname,
            type         = event,
            gender       = "0",
            professionid = "0",
            profession   = "0",
            power        = playerPower,
            vip          = playerVip,
            partyid      = "0",
            partyname    = "0",
            partyroleid  = "0",
            partyrolename= "0",
            friendlist   = "0",
            rolectime    = tostring(math.floor(createTime/1000)),
            balance      = playerDiamond,
        }

        local args2 = { SdkMgr.cjson.encode(args) }
        -- if ProductLine.UseBT or "22000500"  == SdkMgr.CallGetChannelId() or "901021"  == SdkMgr.CallGetChannelId() then
            if "22000500"  == SdkMgr.CallGetChannelId() and (event ~= "getRoleInfo" and event ~= "levelUp" ) then
                return
            end
            YmnSdkMgr.CallYmnCallFunction("submitUserInfo", SdkMgr.cjson.encode(args2))
        -- end

    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        --
        local args1 = { playerId, playerName, playerLv, sid, sname, event }
        YmnSdkMgr.CallYmnCallFunction("submitData", SdkMgr.cjson.encode(args1))
        --
        local args = {
            roleid       = playerId,
            rolename     = playerName,
            rolelevel    = playerLv,
            zoneid       = sid,
            zonename     = sname,
            type         = event,
            gender       = "0",
            professionid = "0",
            profession   = "0",
            power        = playerPower,
            vip          = playerVip,
            partyid      = "0",
            partyname    = "0",
            partyroleid  = "0",
            partyrolename= "0",
            friendlist   = "0",
            rolectime    = tostring(math.floor(createTime/1000)),
            balance      = playerDiamond,
        }
        local args2 = { SdkMgr.cjson.encode(args) }
        -- if playerPower ~= "0" or ProductLine.UseBT then
        --     YmnSdkMgr.CallYmnCallFunction("submitUserInfo", SdkMgr.cjson.encode(args2))
        -- end
        --由于运营需求上报接口对所有事件开放
        YmnSdkMgr.CallYmnCallFunction("submitUserInfo", SdkMgr.cjson.encode(args2))
    end
end

-- 判断有猫腻功能插件是否支持
function YmnSdkMgr.CallYmnIsSupportFunction(func_name)
    --
    local is_support = true
    if func_name == "loginout" then
        func_name = "logout"
    end

    if ClientLocalData.CompareVersion(ConstantConfig.buildVersion, "1.1.0.32807") == -1 and ConstantConfig.buildChannel ~= "791" then
        is_support = false
    else
        if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
            print("YmnSdkMgr.CallYmnIsSupportFunction(" .. tostring(func_name) .. ")")
        elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            print("YmnSdkMgr.CallYmnIsSupportFunction(" .. tostring(func_name) .. ")")
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local func = function(arg) if arg == "false" then is_support = false end end
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "callYmnIsSupportFunction", { func_name, func }, "(Ljava/lang/String;I)V")
        end
    end

    return is_support
end

-- 调用有猫腻插件
function YmnSdkMgr.CallYmnCallFunction(func_name, args, success_recv, fail_recv)
    if func_name == nil then
        func_name = ""
    end
    if args == nil then
        args = {}
        args = SdkMgr.cjson.encode(args)
    end

    --
    local code = 0

    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        print("YmnSdkMgr.CallYmnCallFunction(" .. tostring(func_name) .. ", " .. args .. ")")
        code = -1
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "callYmnCallFunction", { func_name = func_name, args = args, func = function(args) code = tonumber(args) end })
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) code = tonumber(arg) end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "callYmnCallFunction", { func_name, args, func }, "(Ljava/lang/String;Ljava/lang/String;I)V")
    end

    if code == 0 then
        if success_recv ~= nil then success_recv() end
    else
        if fail_recv ~= nil then fail_recv() end
    end
end

-- 更新玩家头像
function YmnSdkMgr.UpdateHeadPic(player_pic)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            ValueModify.ModifyValue(ValueModify.type.player_pic, SdkMgr.LoginMsg.headimgurl)
        end
    end

    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        -- PC 端测试
        local test_url = {
            "http://wx.qlogo.cn/mmopen/f4OuXpDeiahmic4AF0GUpt0QQ6XPvgdGhxnP88SR6xQU1AHVCU9y2Suz8fjfLcQaiaMicVWAggwFvPJGHoGN5mkYgC4zYDWcltwp/96",
            "http://qzapp.qlogo.cn/qzapp/222222/8C75BBE3DC6B0E9A64BD31449A3C8CB0/100",
            "http://q.qlogo.cn/qqapp/101363719/787D15D76E6EB9ABA671AB208377379F/100",
            "http://wx.qlogo.cn/mmopen/g3MonUZtNHkdmzicIlibx6iaFqAc56vxLSUfpb6n5WKSYVY0ChQKkiaJSgQ1dZuTOgvLLrhJbERQQ4eMsv84eavHiaiceqxibJxCfHe/96",
        }
        SdkMgr.LoginMsg.headimgurl = test_url[math.random(1, #test_url)]
    end

    if SdkMgr.LoginMsg ~= nil and SdkMgr.LoginMsg.headimgurl ~= nil and SdkMgr.LoginMsg.headimgurl ~= "" then
        if player_pic ~= SdkMgr.LoginMsg.headimgurl then
            local net_msg = {}
            net_msg.pic = SdkMgr.LoginMsg.headimgurl
            Network.Send_A("changePlayerPic", net_msg, Recv)
        end
    end
end

-- 初始化实名信息
function YmnSdkMgr.CallInitRealName()
    if SdkMgr.LoginMsg ~= nil and SdkMgr.LoginMsg.thirdparty ~= nil then
        if SdkMgr.LoginMsg.thirdparty == "opensdk" then
            -- 边锋账号体系
            SdkMgr.hasAuth = false
            SdkMgr.isNonage = true
        else
            -- 第三方渠道
			SdkMgr.hasAuth = true
            SdkMgr.isNonage = false
        end
    else
        -- 未登陆状态
        SdkMgr.hasAuth = true
        SdkMgr.isNonage = false
    end

    SdkMgr.isGuest = nil

    print("YmnSdkMgr.CallInitRealName(" .. tostring(SdkMgr.hasAuth) .. "," .. tostring(SdkMgr.isNonage) .. ")")
end

-- 查询实名认证信息
function YmnSdkMgr.CallGetRealName(callback)
    SdkMgr.years = nil
    if SdkMgr.hasAuth == true then
        if callback ~= nil then
            callback()
        end
        return
    end

    if cc.PLATFORM_OS_WINDOWS ~= TargetPlatform and cc.PLATFORM_OS_ANDROID ~= TargetPlatform then
        Waiting.Show()
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        YmnSdkMgr.AuthRealNameCallBack = callback
        YmnSdkMgr.CallYmnCallFunction("get_verify_realname_info", SdkMgr.cjson.encode({}))
        return
    end
    --
    local appid       = "1024"
    local utype       = "0"
    local area_id     = "60003"
    local numid       = SdkMgr.LoginMsg.uid or ""
    local pt_username = ""
    local pt_appid    = ""
    local pt_area_id  = ""
    local time        = tostring(os.time())
    -- key需要按数组排序
    local net_msg = ""
    net_msg = net_msg .. "appid=" .. appid
    net_msg = net_msg .. "&area_id=" .. area_id
    net_msg = net_msg .. "&numid=" .. numid
    net_msg = net_msg .. "&pt_appid=" .. pt_appid
    net_msg = net_msg .. "&pt_area_id=" .. pt_area_id
    net_msg = net_msg .. "&pt_username=" .. pt_username
    net_msg = net_msg .. "&time=" .. time
    net_msg = net_msg .. "&type=" .. utype
    net_msg = net_msg .. "&sign=" .. wolf.Downloader:GetMd5OfString(string.format("%s&%s", net_msg, "b019378b2e5ae8f7e9de8586410f0a2c"))
    --

    print(net_msg)
    wolf.NetHttp:GetInstance():HttpGet("http://ymn.bianfeng.com/v1/player/getRealName?" .. net_msg, nil, 0, function (recv_data)
        if cc.PLATFORM_OS_WINDOWS ~= TargetPlatform then
            Waiting.Hide()
        end

        local msg_data = Network.RecvEvt(recv_data)
        print("YmnSdkMgr.CallGetRealName")
        print(msg_data)
        -- MessageInfo.ShowMsgError("有猫腻返回...---> "..msg_data.data.status)
        if msg_data.code == 0 and SdkMgr.LoginSuccess == true then
            -- 实名认证状态，0-未认证，1-已认证，未成年，2-已认证，已成年
            if     msg_data.data.status == 0 then
                SdkMgr.hasAuth = false
                SdkMgr.isNonage = true
            elseif msg_data.data.status == 1 then
                SdkMgr.hasAuth = true
                SdkMgr.isNonage = true
            elseif msg_data.data.status == 2 then
                SdkMgr.hasAuth = true
                SdkMgr.isNonage = false
            end
            local temp_num_str = tostring(msg_data.data.identity_number)
            SdkMgr.years = tonumber(temp_num_str:sub(7,10))
        else
            -- do nothing.
        end

        if callback ~= nil then
            callback()
        end
    end, false)
end

-- 设置实名认证信息
function YmnSdkMgr.CallSetRealName(name, identity_number, callback)
    if cc.PLATFORM_OS_WINDOWS ~= TargetPlatform then
        Waiting.Show()
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        YmnSdkMgr.AuthRealNameCallBack = callback
        YmnSdkMgr.CallYmnCallFunction("get_verify_realname_info", SdkMgr.cjson.encode({}))
        return
    end
    --
    local appid       = "1024"
    local utype       = "0"
    local area_id     = "60003"
    local numid       = SdkMgr.LoginMsg.uid or ""
    local pt_username = ""
    local pt_appid    = ""
    local pt_area_id  = ""
    local time        = tostring(os.time())
    local temp_num_str = tostring(identity_number)
    SdkMgr.years = tonumber(temp_num_str:sub(7,10))
    print("SdkMgr.years------------->")
    print(SdkMgr.years)
    --
    local net_msg = ""
    net_msg = net_msg .. "appid=" .. appid
    net_msg = net_msg .. "&area_id=" .. area_id
    net_msg = net_msg .. "&identity_number=" .. string.urlencode(identity_number)
    net_msg = net_msg .. "&name=" .. string.urlencode(name)
    net_msg = net_msg .. "&numid=" .. numid
    net_msg = net_msg .. "&pt_appid=" .. pt_appid
    net_msg = net_msg .. "&pt_area_id=" .. pt_area_id
    net_msg = net_msg .. "&pt_username=" .. pt_username
    net_msg = net_msg .. "&time=" .. time
    net_msg = net_msg .. "&type=" .. utype
    net_msg = net_msg .. "&sign=" .. wolf.Downloader:GetMd5OfString(string.format("%s&%s", net_msg, "b019378b2e5ae8f7e9de8586410f0a2c"))
    --
    print(net_msg)
    wolf.NetHttp:GetInstance():HttpGet("http://ymn.bianfeng.com/v1/player/setRealName?" .. net_msg, nil, 0, function (recv_data)
        if cc.PLATFORM_OS_WINDOWS ~= TargetPlatform then
            Waiting.Hide()
        end

        local msg_data = Network.RecvEvt(recv_data)
        print("YmnSdkMgr.CallSetRealName")
        print(msg_data)
        SdkMgr.isNonage = false
        SdkMgr.hasAuth = true
        if msg_data.code == 0 then
            MessageInfo.ShowMsgError("实名认证成功！")
            --
            YmnSdkMgr.CallGetRealName(callback)
        else
            SdkMgr.years = nil
            MessageInfo.ShowMsgError(msg_data.msg)
        end
    end, false)
end

-- 查询用户是否为游客
function YmnSdkMgr.CallIsGuestAccount(callback)
    if SdkMgr.isGuest ~= nil or SdkMgr.hasAuth == true then
        YmnSdkMgr.CallGetRealName(callback)
        return
    end

    if cc.PLATFORM_OS_WINDOWS ~= TargetPlatform then
        Waiting.Show()
    end
    --
    local appid   = "1024"
    local gid     = SdkMgr.LoginMsg.gid or ""
    local uid     = SdkMgr.LoginMsg.uid or ""
    --
    local net_msg = ""
    net_msg = net_msg .. "appid=" .. appid
    net_msg = net_msg .. "&gid=" .. gid
    net_msg = net_msg .. "&uid=" .. uid
    --
    print(net_msg)
    wolf.NetHttp:GetInstance():HttpGet("http://opensdk.bianfeng.com/v1/ext/woa/isGuestAccount?" .. net_msg, nil, 0, function (recv_data)
        if cc.PLATFORM_OS_WINDOWS ~= TargetPlatform then
            Waiting.Hide()
        end

        local msg_data = Network.RecvEvt(recv_data)
        print("YmnSdkMgr.CallIsGuestAccount")
        print(msg_data)
        if msg_data.code == 0 then
            -- 是否为游客，0-否，1-是
            if msg_data.data.isGuest == 0 then
                SdkMgr.isGuest = false
                --
                SdkMgr.hasAuth = true
                SdkMgr.isNonage = false
            else
                SdkMgr.isGuest = true
            end
        end
        --
        YmnSdkMgr.CallGetRealName(callback)
    end, false)
end
