require "src.app.hwsdk.HwUtils"
require "src.app.hwsdk.sixwaves.account.SixWaveMgr"
require "src.app.hwsdk.sixwavesJP.account.SixWaveJPMgr"
require "src.app.hwsdk.efunc.account.EfunMgr"
require "src.app.hwsdk.efunc_rpin.account.EfunRPINMgr"
require "src.app.hwsdk.efunc_xm.account.EfunXMMgr"

require "src.app.hwsdk.mobo.account.MoboMgr"
require "src.app.hwsdk.payment.PayMentMgr"
require "src.app.hwsdk.usertrace.UserTraceMgr"

HwSdkMgr = HwSdkMgr or {}

HwSdkMgr.PAY = {
    PAY_ACT_CHECK_RECEIPT                  = 100001,
    PAY_ACT_QUERY_PRICES                   = 100002,
    PAY_ACT_QUERY_PRICES_FAIL              = 100003,
    PAY_ACT_MYCARD_ORDER_CHECK             = 100004,

    PAY_MSG_INIT_FAIL                      = 200001,
    PAY_MSG_QUERY_NULL                     = 200002,
    PAY_MSG_PAY_FAIL                       = 200003,
    PAY_MSG_PAY_SUCC                       = 200004,
    PAY_MSG_QUERY_FAIL                     = 200005,
    PAY_MSG_CHECK_ORDERS                   = 200006,
    PAY_MSG_INSTALL_GGP                    = 200007,
}

HwSdkMgr.MESSAGECODE = {
    LOGIN_EXCEP                            = 10000,
    LOGIN_SUC                              = 10001,
    LOGIN_FAIL                             = 10002,
    LOGIN_TIMEOUT                          = 10004,
    LOGIN_NONEED                           = 10005,
    LOGIN_CANCEL                           = 10006,
    LOGIN_OUT_EXCEP                        = 10100,
    LOGIN_OUT_SUC                          = 10101,
    LOGIN_OUT_FAIL                         = 10102,
    LOGINLAYER_BACK                        = 10199,
}

-- 钻石订单的生成
function HwSdkMgr.DiamondOrder(args)
    local data          = {}
    data.product_id     = args.pid..""
    data.product_count  = "1"

    data.user_id        = PlayerData.userId..""        --SDK玩家ID
    data.role_id        = PlayerData.uniqueId..""      --玩家ID
    data.role_name      = PlayerData.name..""          --玩家名字
    data.role_grade     = PlayerData.player_lv..""     --玩家等级
    data.server_id      = PlayerData.serverId..""      --服务器ID

    data.currency       = args.currency                --货币符号:￥
    data.amount         = args.amount                  --货币单价:72
    data.productId      = args.productId               --商品ID:com.three.gp.1
    data.gameDiamond    = args.reward.num              --获得元宝

    data.product_price  = args.amount..args.currency
    print("订单:") print(data)
    return data
end

function HwSdkMgr.InitEnv()
    HwSdkMgr.SetSdk()
end

function HwSdkMgr.SetSdk( )
    if ProductLine.UseSixWaves then
        HwSdkMgr.sdk = SixWaveMgr
    elseif ProductLine.useEfun then
        HwSdkMgr.sdk = EfunMgr
    elseif ProductLine.efunRPIN then
        HwSdkMgr.sdk = EfunRPINMgr
    elseif ProductLine.useMobo then
        HwSdkMgr.sdk = MoboMgr
    elseif ProductLine.efunXM then
        HwSdkMgr.sdk = EfunXMMgr
    elseif ProductLine.UseJPSixWaves then
        HwSdkMgr.sdk = SixWaveJPMgr
    else
        HwSdkMgr.sdk = SixWaveMgr
    end
end

function HwSdkMgr.Init()
    HwSdkMgr.InitEnv()
    HwUtils.Init()
    HwSdkMgr.sdk.Init()
    PayMentMgr.Init()
    UserTraceMgr.Init()
    HwSdkMgr.InitHwSDK()
    HwSdkMgr.userId = ""
end

function HwSdkMgr.Start()
    HwSdkMgr.CallRegisterListener()
    HwSdkMgr.sdk.Start()
    UserTraceMgr.Start()
end

function HwSdkMgr.Over()
    HwSdkMgr.sdk.Over()
    PayMentMgr.Over()
    UserTraceMgr.Over()
end

function HwSdkMgr.Free()
    HwSdkMgr.sdk.Free()
    PayMentMgr.Free()
    UserTraceMgr.Free()
end

function HwSdkMgr.SetUserId(uid)
    HwSdkMgr.userId = uid
end

function HwSdkMgr.GetUserId()
    return HwSdkMgr.userId or ""
end

function HwSdkMgr.InitHwSDK()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "InitHwSDK", {pl = ConstantConfig.buildChannel})
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        if SdkMgr.CheckBuildVersion(43243) then
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "InitHwSDK", {ConstantConfig.buildChannel}, "(Ljava/lang/String;)V")
        else
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "InitHwSDK", nil, "()V")
        end
    end
end

function HwSdkMgr.InitResData()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local res = {}
        res["charge_wait_tip"]          = Utils.GetString("charge_wait_tip");
        res["charge_cant_find"]         = Utils.GetString("charge_cant_find");
        res["charge_store_error_tip"]   = Utils.GetString("charge_store_error_tip");
        res["addiction_tips"]           = Utils.GetString("addiction_tips");
        SdkMgr.luaoc.callStaticMethod("RootViewController", "InitResData", res)
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        --SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "InitHwSDK", nil, "()V")
    end
end

function HwSdkMgr.CheckGooglePermissions(  )

    if not SdkMgr.CheckBuildVersion(51118) then
        SdkMgr.InitSuccess = true
        return
    end

    local checked = ClientLocalData.UserInfo["permissionView"]
    if cc.PLATFORM_OS_ANDROID == TargetPlatform and ProductLine.CheckAndriodPermission and not checked then
        HwSdkMgr.CheckFunc = function ( result )
            if result == "true" then
                SdkMgr.InitSuccess = true
                return
            end
            Utils.Delay(HwSdkMgr.ShowGooglePermissionView,0.2)
        end
        local args = {["cb"] = HwSdkMgr.CheckFunc}
        HwSdkMgr.CallFunc("checkGooglePermissions",args)
    else
        SdkMgr.InitSuccess = true
    end
end

function HwSdkMgr.RequestGooglePermissions( cb )
    local succ = false
    local function Run( )

        if not ( ConstantConfig.buildChannel == "211" and SdkMgr.CheckBuildVersion(57543) ) then
            succ = "true"
        end

        if succ == "false" then
            MessageInfo.ShowMsgError("android_permission_error_tip")
            return
        end
        if HwSdkMgr.permissionView then
            HwSdkMgr.permissionView:Over()
            HwSdkMgr.permissionView = nil
            ClientLocalData.UserInfo["permissionView"] = "1"
            ClientLocalData.SaveUserInfo()
        end
        SdkMgr.InitSuccess = true 
    end
    HwSdkMgr.RequestFunc = function ( result )
        succ = result
        Utils.Delay(Run,0.2)
    end
    
    local args = {["cb"] = HwSdkMgr.RequestFunc}
    HwSdkMgr.CallFunc("requestGooglePermissions",args)
end

function HwSdkMgr.ShowGooglePermissionView( )
    HwSdkMgr.permissionView = require("src.app.hwsdk.AndriodPermissionView").new()
    HwSdkMgr.permissionView:Start()
    -- PageMgr.OpenView("src.app.hwsdk.AndriodPermissionView",{})
end

function HwSdkMgr.ShowPermissionView( cb )
    local args = nil
    if cb then
        HwSdkMgr.ShowPermissionViewFunc = function()
            Utils.Delay(function() cb() end, 0.2)
        end
        args = {["cb"] = HwSdkMgr.ShowPermissionViewFunc}
    end
    print("HwSdkMgr.ShowPermissionView")
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        print(1)
        print(args)
        HwSdkMgr.CallFunc("showPrivacyProtocol:",cb)
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        print(2)
        HwSdkMgr.CallFunc("ShowPermissionView",args)
    end
end

-- 注册回调函数
function HwSdkMgr.CallRegisterListener()
    HwSdkMgr.CallBackFunc = function(args)
        Utils.Delay(function()
            HwSdkMgr.HwCallBack(args)
        end, 0.2)
    end
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "registerListener", { ls = HwSdkMgr.CallBackFunc })
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "registerListener", {HwSdkMgr.CallBackFunc}, "(I)V")
    end
end

-- 支付系统监听
function HwSdkMgr.HwCallBack(args)
    print("HwCallBack-args"..args)
    if args == nil or args == "" then 
        print("PAY:HwCallBack args == nil")
        return 
    end

    local code,receipt,gameorder = -1,"",""
    local msgTable = SdkMgr.cjson.decode(args)
    print("PAY:msgTable"..Tab2String(msgTable))
    if msgTable ~= nil then
        code       = tonumber(msgTable.code)
    end

    if code == HwSdkMgr.MESSAGECODE.LOGIN_SUC then
        local msg = msgTable.msg
        print(msg)
        HwSdkMgr.SetLoginInfo(msg)
        return
    elseif code == HwSdkMgr.MESSAGECODE.LOGIN_OUT_SUC then
        HwSdkMgr.ChangeAccount()
        return
    end

    if code == HwSdkMgr.PAY.PAY_ACT_CHECK_RECEIPT then
        print("PAY:code HwSdkMgr.PAY.PAY_ACT_CHECK_RECEIPT")
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            HwSdkMgr.CheckRecipt(msgTable.gmorderId or "",msgTable.receipt,"","",msgTable.transId)
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            HwSdkMgr.CheckRecipt(msgTable.gmorderId or "",msgTable.receipt,msgTable.signature,msgTable.gporderId or "","")
        end
        return
    end

    if code == HwSdkMgr.PAY.PAY_ACT_QUERY_PRICES then
        print("PAY:code HwSdkMgr.PAY.PAY_ACT_QUERY_PRICES")
        PayMentMgr.CheckLocalPrices(msgTable)
        return
    end

    if code == HwSdkMgr.PAY.PAY_ACT_QUERY_PRICES_FAIL then
        print("PAY:code HwSdkMgr.PAY.PAY_ACT_QUERY_PRICES_FAIL")
        PayMentMgr.CheckLocalPrices(nil)
        return
    end
    if code == HwSdkMgr.PAY.PAY_ACT_MYCARD_ORDER_CHECK then
        print("PAY:code HwSdkMgr.PAY.PAY_ACT_MYCARD_ORDER_CHECK")
        PayMentMgr.MyCardOrderCheck(msgTable.authcode)
        return
    end

    if code == HwSdkMgr.PAY.PAY_MSG_INIT_FAIL then
        MessageInfo.ShowMsgError("sdk_init_fail")
        return
    end

    if code == HwSdkMgr.PAY.PAY_MSG_QUERY_NULL then
        print("PAY:code HwSdkMgr.PAY.PAY_ACT_QUERY_PRICES_FAIL")
        PayMentMgr.CheckLocalPrices(nil)
        return
    end

    if code == HwSdkMgr.PAY.PAY_MSG_PAY_FAIL then
        MessageInfo.ShowMsgError("sdk_pay_fail")
        return
    end

    if code == HwSdkMgr.PAY.PAY_MSG_PAY_SUCC then
        MessageInfo.ShowMsgError("sdk_pay_succ")
        return
    end    

    if code == HwSdkMgr.PAY.PAY_MSG_QUERY_FAIL then
        MessageInfo.ShowMsgError("sdk_query_fail")
        return
    end 

    if code == HwSdkMgr.PAY.PAY_MSG_CHECK_ORDERS then
        PayMentMgr.CheckBadPayOrder()
        return
    end

    if code == HwSdkMgr.PAY.PAY_MSG_INSTALL_GGP then
        MessageInfo.ShowMsgError("sdk_install_ggp")
        return
    end

    -- 分享
    if     code == 801 then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_success") end, 0.3)
        DoEvent.ResponseEvent(Evt.Evt_Share_Result)
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareComplete)
    elseif code == 802 then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_failed") end, 0.3)
    elseif code == 803 then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_success") end, 0.3)
    elseif code == 804 then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_failed") end, 0.3)
    elseif code == 805 then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_success") end, 0.3)
    elseif code == 806 then
        Utils.Delay(function ( ... ) MessageInfo.ShowMsgError("activity_share_failed") end, 0.3)
    end
end

--调用三方sdk插件方法--
function HwSdkMgr.CallFunc( func_name, args, cb )
    if func_name == nil then
        func_name = ""
    end

    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local parma = {}
        if type(args) == "table" then
            local keys = ""
            for k,v in pairs(args) do
                if string.len(keys) > 1 then
                    keys = keys..","
                end
                parma[tostring(k)] = v
                keys = keys..k
            end
            args = " "
            parma.keys = keys
        end
        parma["func_name"] = func_name
        parma["func"]      = cb
        parma["args"]      = args
        SdkMgr.luaoc.callStaticMethod("RootViewController", "calHWFunc", parma)
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local value = -1
        if args == nil then
            args = {}
            args = SdkMgr.cjson.encode(args)
        elseif type(args) == "table" then
            local key = nil
            for k,v in pairs(args) do
                if type(v) == "function" then
                    value = v
                    args[k] = nil
                    break
                end
            end
            args = SdkMgr.cjson.encode(args)
        end
        local signs = string.split(ConstantConfig.buildVersion,".")
        local version = tonumber(signs[4])
        if version <= 40827 then
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "calHWFunc", { func_name, args }, "(Ljava/lang/String;Ljava/lang/String;)V")
        else
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "calHWFunc", { func_name, args,value }, "(Ljava/lang/String;Ljava/lang/String;I)V")
        end
    end
end

--上传等级信息
function HwSdkMgr.CallSubmitData( playerId, playerName, playerLv, playerVip, createTime,user_spent)
    print("SdkMgr.CallSubmitData")
    local sid   = RecentServerData.ServerInfo.serverId
    local sname = RecentServerData.ServerInfo.serverName
    HwSdkMgr.user_spent = user_spent or HwSdkMgr.user_spent
    playerId = PlayerData.uniqueId
    print(HwSdkMgr.user_spent)
    -- if playerId == nil then
    --     playerId = tostring(ValueModify.GetValue(ValueModify.type.player_id))
    -- end
    if playerName == nil then
        playerName = tostring(ValueModify.GetValue(ValueModify.type.player_name))
    end
    if playerLv == nil then
        playerLv = tostring(PlayerData.player_lv)
    end
    if playerVip == nil then
        playerVip = tostring(PlayerData.player_vip)
    end
    if createTime == nil then
        if SdkMgr.createTime == nil then
            SdkMgr.createTime = 1528991130000
        end
        createTime = SdkMgr.createTime
    else
        SdkMgr.createTime = createTime
    end

    local args = {["6w_account_id"] = SixWaveMgr.access_uid, 
                    server_id = tostring(sid),
                    user_id = tostring(playerId),
                    user_name = tostring(playerName),
                    user_level =  tostring(playerLv),
                    user_vip_level = tostring(playerVip),
                    user_creation_date = tostring(createTime),
                    ["user_spent"] = tostring(HwSdkMgr.user_spent),
                    user_guild_name = " "  }

    --
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        --
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "calHWCommitUserData", args)
        HwSdkMgr.CallFunc("conmitMetaData",args)
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        if ProductLine.useEfun or ProductLine.efunRPIN or ProductLine.efunXM or ProductLine.useMobo then
            HwSdkMgr.CallFunc("setUserInfo",SdkMgr.cjson.encode(args))
        else
            HwSdkMgr.CallFunc("setMetadata",SdkMgr.cjson.encode(args))
        end
    end
end

function HwSdkMgr.AddUserSpent( spent )
    if not ProductLine.UseSixWaves then
        return
    end
    HwSdkMgr.user_spent = HwSdkMgr.user_spent + spent
    HwSdkMgr.CallSubmitData(nil, nil, nil, nil, nil,HwSdkMgr.user_spent)
end

function HwSdkMgr.SendLevelUpEvent( level )
    HwSdkMgr.CallFunc("event_levelup",{["userlevel"] = tostring(level)})
end

function HwSdkMgr.SendPurchaseEvent( orderId )
    local purchase_info = PayMentMgr.pays[orderId]
    HwSdkMgr.CallFunc("event_pay",{["currency"] = purchase_info.currency,["price"] = tostring(purchase_info.val),["order_id"] = orderId,["sku"] = purchase_info.item})
end

--------游戏登录--------

--切换账号
function HwSdkMgr.ChangeAccount(need_logout)
    PayMentMgr.ChangeAccount()
    HwSdkMgr.sdk.ChangeAccount(need_logout)
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkSwitchAccount)
    print("Login:ChangeAccount")
end

--游戏登入
function HwSdkMgr.CallLogin()
    HwSdkMgr.sdk.ShowLoginView()
end

function HwSdkMgr.SetLoginInfo( msg )
    
    if HwSdkMgr.sdk and HwSdkMgr.sdk.SetLoginInfo then
        HwSdkMgr.sdk.SetLoginInfo(msg)
    end

end

function HwSdkMgr.CheckLoginOut( )
    if ProductLine.useMobo then
        MoboMgr.force_loginout = true
    end
end

--游戏登出
function HwSdkMgr.CallLoginOut(need_logout)
    HwSdkMgr.ChangeAccount(need_logout)
    print("Login:CallLoginOut")
end

--清理账号
function HwSdkMgr.ClearWebViewCookie()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "clearWebViewCookie", {})
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "ClearWebViewCookie", nil, "()V")
    end
end

--账户管理
function HwSdkMgr.ShowAccoutManage()
    HwSdkMgr.sdk.ShowAccoutManage()
end

--------游戏统计--------

-- 当用户完成教程时，消除请求。
function HwSdkMgr.InitTraceSdk()
    UserTraceMgr.InitTraceSdk()
end

function HwSdkMgr.UserAccess()
    UserTraceMgr.UserAccess()
end

--当用户完成交易时，触发请求。
function HwSdkMgr.ItemPurchase(productId,price,currency,receipt)
    UserTraceMgr.ItemPurchase(productId,price,currency,receipt)
    HwSdkMgr.AddUserSpent(price)
end

-- 在ftue（首次用户体验）会议，消防的要求当用户完成每一步。触发值必须是一个数字，没有“0”作为开始数字（例如，1, 2, 3……10, 11, 12…）。请伸出时跟踪步骤所需ftue。
-- 当用户完成教程时，消除请求。
function HwSdkMgr.TutorialFTUE(step)
     UserTraceMgr.TutorialFTUE(step)
end

-- 当用户完成教程时，消除请求。
function HwSdkMgr.TutorialComplete()
    UserTraceMgr.TutorialComplete()
end

-- 当用户开始玩游戏或从后台恢复游戏时，触发该请求。
function HwSdkMgr.UserLevel(level)
    UserTraceMgr.UserLevel(level)
end

-- AF玩家等级统计
function HwSdkMgr.SendUserLevel(level)
    if ProductLine.UseSixWaves == true or ProductLine.UseJPSixWaves then
        UserTraceMgr.SendAFLeveleUpEvent(level)
    end
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.RoleUpGrade,{})
    if level == 12 then
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GuideOver)
    end
end

-- 当用户开始玩游戏或从后台恢复游戏时，触发请求。 
function HwSdkMgr.GameLife()
    UserTraceMgr.GameLife()
end

 -- 当用户开始玩游戏或从后台恢复游戏时，请点火。 
function HwSdkMgr.GameDiamond(diamond)
   UserTraceMgr.GameDiamond(diamond)
end

 -- 当用户开始玩游戏时，触发请求。每60秒设置一次定时器间隔。每次定时器的间隔时间过去，如果应用程序在前台，则触发该请求, 如果应用程序在后台，则不需要执行任何操作。 
function HwSdkMgr.HeartBeat()
    UserTraceMgr.PlayHeartBeat()
end

--------游戏支付--------
--检查漏单
function HwSdkMgr.MoboPay(cardtype,price,pid,pname)
    PayMentMgr.MoboPay(cardtype,price,pid,pname)
end

function HwSdkMgr.MyCardPay(cardtype,price)
    PayMentMgr.MyCardPay(cardtype,price)
end
--检查漏单
function HwSdkMgr.CheckPayStore()
    PayMentMgr.Start()
end

--请求支付
function HwSdkMgr.Pay(args)
    PayMentMgr.Pay(args)
end

--查询商店价格
function HwSdkMgr.QueryLocalPrice()
    PayMentMgr.QueryLocalPrice()
end

-- 支付校验
function HwSdkMgr.CheckRecipt(gmorderId,receipt,signature,gporderId,transId)
    print("PAY:CheckRecipt"..tostring(gmorderId).."    "..receipt.."    "..signature.."  "..gporderId)
    PayMentMgr.CheckReceipt(gmorderId,receipt,signature,gporderId,transId)
end

-- 支付系统监听
function HwSdkMgr.OnCheckReciptCallBack(result,gporderId,state)
    PayMentMgr.OnCheckReciptCallBack(result,gporderId,state)
end

--接受收货
function HwSdkMgr.ReceiptGoods(recvdata)
    PayMentMgr.ReceiptGoods(recvdata)
end

--设置本地计费点列表
function HwSdkMgr.SetPayInfos(infos)
    if infos ~= nil and ProductLine.UseSixWaves == true then
        PayMentMgr.SetPayInfos(infos)
    end
end

--------游戏推广--------
--XSell推广
function HwSdkMgr.ShowXSellPopUp()
    if ProductLine.UseSixWaves == true and PageMgr.IsInWorldMgr() == true then
        SixWaveMgr.ShowXSellPopUp()
    end
end

--Efun统计(将扩展为统计的统一接口)
function HwSdkMgr.efunTrace(arges)
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "efunTrace", arges)
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
		HwSdkMgr.CallFunc("efunTrace",SdkMgr.cjson.encode(arges))
    end
end

function HwSdkMgr.efunAddWall(isbefore,closeback,force)
    if ProductLine.useEfun == true or force then
        if isbefore == true then
            if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
                SdkMgr.luaoc.callStaticMethod("RootViewController", "showAdWallBefore", {cb = closeback})
            elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
                HwSdkMgr.efunAddWallBeforeFunc = function()
                    Utils.Delay(function() closeback() end, 0.3)
                end
                local args = {"showAdWallBefore",SdkMgr.cjson.encode({roleId = ""}), HwSdkMgr.efunAddWallBeforeFunc}
                SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "calHWFunc", args, "(Ljava/lang/String;Ljava/lang/String;I)V")
            end
        else
            if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
                local args = {args = SdkMgr.cjson.encode({roleId = SdkMgr.uid}) ,cb = closeback}
                SdkMgr.luaoc.callStaticMethod("RootViewController", "showAdWallAfter", args)
            elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
                HwSdkMgr.efunAddWallAfterFunc = function()
                    Utils.Delay(function() closeback() end, 0.3)
                end
                local args = {"showAdWallAfter",SdkMgr.cjson.encode({roleId = SdkMgr.uid}), HwSdkMgr.efunAddWallAfterFunc}
                SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "calHWFunc", args, "(Ljava/lang/String;Ljava/lang/String;I)V")
            end
        end
    else
        if closeback then closeback() end
    end
end

--调用是否支持三方sdk插件方法--
function HwSdkMgr.IsSupportFunc(func_name)
    --
    local is_support = true

    if false then
        is_support = false
    else
        if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
            print("HwSdkMgr.IsSupportFunc(" .. tostring(func_name) .. ")")
        elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            local res = {}
            res["func_name"] = func_name
            res["func"] = function(arg) if arg == "false" then is_support = false end end
            SdkMgr.luaoc.callStaticMethod("RootViewController", "calHWIsSupportFunc", res)
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local func = function(arg) if arg == "false" then is_support = false end end
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "calHWIsSupportFunc", { func_name, func }, "(Ljava/lang/String;I)V")
        end
    end

    return is_support
end
