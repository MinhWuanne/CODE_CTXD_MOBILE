require "src.app.func.ymn.YmnSdkMgr"
require "src.app.hwsdk.HwSdkMgr"
require "src.app.func.TrackerMgr"

SdkMgr = SdkMgr or {}

SdkMgr.StateCode =
{
    -- ç”¨æˆ·ä¸­å¿ƒç›¸å…³
    ACTION_RET_INIT_SUCCESS                 = 100, -- æœ‰çŒ«è…»åˆå§‹åŒ–æˆåŠŸ
    ACTION_RET_INIT_FAIL                    = 101, -- æœ‰çŒ«è…»åˆå§‹åŒ–å¤±è´¥
    
    ACTION_RET_LOGIN_SUCCESS                = 102, -- ç™»å½•æˆåŠŸ
    ACTION_RET_LOGIN_TIMEOUT                = 103, -- ç™»å½•è¶…æ—¶
    ACTION_RET_LOGIN_NO_NEED                = 104, -- æ— éœ€ç™»å½•
    ACTION_RET_LOGIN_FAIL                   = 105, -- ç™»å½•å¤±è´¥
    ACTION_RET_LOGIN_CANCEL                 = 106, -- ç™»å½•å–æ¶ˆ
    
    ACTION_RET_LOGOUT_SUCCESS               = 107, -- ç™»å‡º
    ACTION_RET_LOGOUT_FAIL                  = 108,

    ACTION_RET_ACCOUNTSWITCH_SUCCESS        = 115, -- åˆ‡æ¢å¸å·
    ACTION_RET_ACCOUNTSWITCH_FAIL           = 116,
    ACTION_RET_ACCOUNTSWITCH_NOT_AUTH       = 10006,--æœªå®žåè®¤è¯22-8ä¸èƒ½ç™»é™†
    ACTION_RET_CHARGE_FORBIDEN_NOT_AUTH     = 20008,--æ²¡æœ‰è®¤è¯ä¸èƒ½å……å€¼
    ACTION_RET_ACCOUNTSWITCH_NOT_AGE        = 20009,--8å²ä»¥ä¸‹ç”¨æˆ·ä¸èƒ½å……å€¼
    ACTION_RET_ACCOUNTSWITCH_TO_MUCH        = 20010,--å……å€¼å·²æ»¡
    ACTIVITY_YMN_SET_REALNAME_SUCCESS = 999900011, --è®¾ç½®å®žåéªŒè¯æˆåŠŸï¼ˆæŒ‰éœ€ç›‘å¬ï¼‰
    ACTIVITY_YMN_SET_REALNAME_FAIL = 999900012, --è®¾ç½®å®žåéªŒè¯å¤±è´¥ï¼ˆæŒ‰éœ€ç›‘å¬ï¼‰
    ACTIVITY_YMN_REALNAME_ADULT= 999900013, --å·²éªŒè¯ï¼Œä¸ºæˆäºº
    ACTIVITY_YMN_REALNAME_CHILD= 999900014,--å·²éªŒè¯ï¼Œä¸ºæœªæˆå¹´äºº
    ACTIVITY_YMN_REALNAME_NO_VERIFIED= 999900015,--æœªéªŒè¯
    ACTIVITY_YMN_REALNAME_FAILED= 999900016,--æŸ¥è¯¢å¤±è´¥ï¼Œæˆ–å…¶ä»–é”™è¯¯
    ACTIVITY_YMN_REALNAME_NONSUPPORT_QUERY= 999900017,--ä¸æ”¯æŒæŸ¥è¯¢
    ACTIVITY_YMN_REALNAME_NONSUPPORT_SHOW= 999900018,--ä¸æ”¯æŒå±•ç¤º
}

function SdkMgr.Init()
    --
    SdkMgr.channel_id       = nil
    SdkMgr.enable_share     = nil
    SdkMgr.InitSuccess      = nil
    SdkMgr.LoginSuccess     = false
    SdkMgr.LoginOut         = false
    SdkMgr.InitCallback     = nil
    SdkMgr.LoginCallback    = nil
    SdkMgr.LoginMsg         = {}
    SdkMgr.uid              = nil
    SdkMgr.LogToBT          = false
    --
    SdkMgr.CallInitRealName()
    --
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc = require "src.cocos.cocos2d.luaoc"
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj = require "src.cocos.cocos2d.luaj"
    end
    SdkMgr.cjson = require("cjson_safe")
    --
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        YmnSdkMgr.Init()
    else
        HwSdkMgr.Init()
    end
    TrackerMgr.Init()
    if ProductLine.UseMainland then
        SanMoneyRatio = 10
    else
        SanMoneyRatio = 1
    end
end

function SdkMgr.Free()
    --
    SdkMgr.channel_id       = nil
    SdkMgr.enable_share     = nil
    SdkMgr.InitSuccess      = nil
    SdkMgr.LoginSuccess     = false
    SdkMgr.LoginOut         = false
    SdkMgr.InitCallback     = nil
    SdkMgr.LoginCallback    = nil
    SdkMgr.LoginMsg         = {}
    SdkMgr.uid              = nil
    --
    SdkMgr.CallInitRealName()
    --
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc = nil
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj = nil
    end
    SdkMgr.cjson = nil
    --
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        YmnSdkMgr.Free()
    else
        HwSdkMgr.Free()
    end
    TrackerMgr.Free()
end

function SdkMgr.Start()
    --
    SdkMgr.CallGetChannelId()
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        YmnSdkMgr.Start()
    else
        HwSdkMgr.Start()
        HwSdkMgr.CheckGooglePermissions()
    end
    -- è®¾ç½®SDKè¯­è¨€
    local args = {}
    args[1] = ClientLocalData.UserInfo.language
    SdkMgr.CallFunction("setSdkLanguage", SdkMgr.cjson.encode(args))
end

function SdkMgr.Update(_delta)
    if SdkMgr.LoginOut then
        -- è´¦å·ç™»å‡ºç”¨
        ShowMgr.ChangeUser()
        Network.ReLogin()
        SdkMgr.LoginOut = false
    end
end

-- æœ‰çŒ«è…»ç”¨æˆ·ç³»ç»Ÿå’Œæ”¯ä»˜ç³»ç»Ÿç›‘å¬
function SdkMgr.YmnCallBack(args)
    if args == nil or args == "" then return end
    -- ä¼ è¿‡æ¥çš„å­—æ®µåœ¨è¿™ä¸ªåœ°æ–¹æ‰¾
    local code       = -1
    local msg        = {}
    local deviceId   = nil
    --
    local msgTable = SdkMgr.cjson.decode(args)
    if msgTable ~= nil then
        code       = msgTable.code
        msg        = msgTable.msg
        deviceId   = msgTable.deviceId
    else
        --å½“argsä¸èƒ½jsonåŒ–ï¼Œå°½å¯èƒ½è§£æžå‡ºcodeå€¼
        args = string.gsub(args, "{", "")
        args = string.gsub(args, "}", "")
        local str_args = string.split(args, ",")
        if #str_args >= 1 then
            code = string.gsub(str_args[1], "\"code\":", "")
            code = tonumber(code)
        end
        if code == SdkMgr.StateCode.ACTION_RET_LOGIN_SUCCESS then
            code = SdkMgr.StateCode.ACTION_RET_LOGIN_FAIL
        end
    end

    if     code == SdkMgr.StateCode.ACTION_RET_INIT_SUCCESS then
        -- åŸ‹ç‚¹
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkInit)
        --
        SdkMgr.InitSuccess = true
    elseif code == SdkMgr.StateCode.ACTION_RET_INIT_FAIL then
        --
        SdkMgr.InitSuccess = false
        --
    elseif code == SdkMgr.StateCode.ACTION_RET_LOGIN_SUCCESS then
        --
        SdkMgr.switch_account = false
        SdkMgr.LoginSuccess = true
        --SdkMgr.LoginOut     = false
        SdkMgr.LoginMsg     = msg
        SdkMgr.uid          = SdkMgr.LoginMsg.uid
        SdkMgr.gid          = SdkMgr.LoginMsg.gid
        SdkMgr.deviceId     = deviceId
        SdkMgr.token        = SdkMgr.LoginMsg.platformToken
        SdkMgr.logintype    = SdkMgr.LoginMsg.logintype
        FuncCheckMgr.SetUserId(SdkMgr.uid)
        if not ProductLine.UseMainland and not ProductLine.UseHWYMN then
            HwSdkMgr.SetUserId(SdkMgr.uid)
        end
        --
        SdkMgr.CallInitRealName()
        --
        if nil ~= SdkMgr.LoginCallback then
            SdkMgr.LoginCallback()
            SdkMgr.LoginCallback = nil
        end
    elseif code == SdkMgr.StateCode.ACTION_RET_LOGIN_FAIL or
           code == SdkMgr.StateCode.ACTION_RET_LOGIN_NO_NEED then
        -- åŸ‹ç‚¹
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLoginFailure)
        -- é‡æ–°ç™»å½•
        SdkMgr.CallLogin(SdkMgr.LoginCallback,"LAST")
    elseif code == SdkMgr.StateCode.ACTION_RET_ACCOUNTSWITCH_NOT_AUTH then
        MessageInfo.ShowMsgError("æœªå®žåè®¤è¯22ç‚¹åˆ°æ¬¡æ—¥8ç‚¹ä¸èƒ½ç™»é™†")
    elseif code == SdkMgr.StateCode.ACTION_RET_ACCOUNTSWITCH_NOT_AGE then
        MessageInfo.ShowMsgError("8å²ä»¥ä¸‹ä¸èƒ½å……å€¼")
    elseif code == SdkMgr.StateCode.ACTION_RET_CHARGE_FORBIDEN_NOT_AUTH then
        MessageInfo.ShowMsgError("æœªè®¤è¯ä¸èƒ½å……å€¼") 
    elseif code == SdkMgr.StateCode.ACTION_RET_ACCOUNTSWITCH_TO_MUCH then
        MessageInfo.ShowMsgError("å……å€¼è¾¾åˆ°ä¸Šé™,ä¸èƒ½å……å€¼!")
    elseif code == SdkMgr.StateCode.ACTION_RET_LOGIN_TIMEOUT then
        -- åŸ‹ç‚¹
        TrackerMgr.SendUserEvent(SdkMgr.UserEventKey.SdkLoginTimeOut)
        -- é‡æ–°ç™»å½•
        SdkMgr.CallLogin(SdkMgr.LoginCallback,"LAST")
    elseif code == SdkMgr.StateCode.ACTION_RET_LOGIN_CANCEL then
        -- åŸ‹ç‚¹
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLoginCancel)
        -- é‡æ–°ç™»å½•
        SdkMgr.CallLogin(SdkMgr.LoginCallback,"LAST")
    elseif code == SdkMgr.StateCode.ACTION_RET_ACCOUNTSWITCH_SUCCESS then
        -- åŸ‹ç‚¹
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkSwitchAccount)
        --
        SdkMgr.LogToBT = false
        if ProductLine.UseBT then
            SdkMgr.switch_account = true
        end

        SdkMgr.LoginSuccess = false
        SdkMgr.LoginOut     = true
        SdkMgr.LoginMsg     = nil
        SdkMgr.uid          = nil
        SdkMgr.deviceId     = nil
        --
        SdkMgr.CallInitRealName()
        --
        ClientLocalData.ClearUserInfo()
    elseif code == SdkMgr.StateCode.ACTION_RET_LOGOUT_SUCCESS then
        SdkMgr.LogToBT = false
        -- åŸ‹ç‚¹
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLogout)
        --
        SdkMgr.LoginSuccess = false
        SdkMgr.LoginOut     = true
        SdkMgr.LoginMsg     = nil
        SdkMgr.uid          = nil
        SdkMgr.deviceId     = nil
        if not ProductLine.UseMainland and not ProductLine.UseHWYMN then
            HwSdkMgr.SetUserId(nil)
        end
        --
        SdkMgr.CallInitRealName()
        --
        ClientLocalData.ClearUserInfo()
    --é˜²æ²‰è¿·
    elseif code == SdkMgr.StateCode.ACTIVITY_YMN_REALNAME_ADULT then--å·²ç»è®¤è¯,ä¸ºæˆäºº
        SdkMgr.hasAuth = true
        SdkMgr.isNonage = false
        if YmnSdkMgr.AuthRealNameCallBack then
            YmnSdkMgr.AuthRealNameCallBack()
        end
    elseif code == SdkMgr.StateCode.ACTIVITY_YMN_REALNAME_CHILD or code == SdkMgr.StateCode.ACTIVITY_YMN_REALNAME_NONSUPPORT_QUERY then --å·²éªŒè¯ï¼Œä¸ºæœªæˆå¹´äºº
        SdkMgr.hasAuth = true
        SdkMgr.isNonage = true
        if YmnSdkMgr.AuthRealNameCallBack then
            YmnSdkMgr.AuthRealNameCallBack()
        end
    elseif code == SdkMgr.StateCode.ACTIVITY_YMN_REALNAME_NO_VERIFIED or code == SdkMgr.StateCode.ACTIVITY_YMN_REALNAME_FAILED then --æœªéªŒè¯å’ŒæŸ¥è¯¢å¤±è´¥
        SdkMgr.hasAuth = false
        if YmnSdkMgr.AuthRealNameCallBack then
            YmnSdkMgr.AuthRealNameCallBack()
        end
    elseif code == SdkMgr.StateCode.ACTIVITY_YMN_REALNAME_NONSUPPORT_SHOW then
        SdkMgr.hasAuth = false
        if YmnSdkMgr.AuthRealNameCallBack then
            YmnSdkMgr.AuthRealNameCallBack()
        end

    else
        if ProductLine.UseMainland or ProductLine.UseHWYMN then
            YmnSdkMgr.YmnCallBack(code)
        else
            -- do nothing.
        end 
    end
end

-- SDKåˆå§‹åŒ–
function SdkMgr.CallInitSdk()
    local function _InitOver( ... )
        SdkMgr.YmnCallBack("{\"code\":100, \"msg\":{}, \"deviceId\":\"1\"}")
    end

    if ProductLine.UseSixWaves == true or ProductLine.UseJPSixWaves then
        _InitOver()
    elseif ProductLine.useEfun == true or ProductLine.efunRPIN or ProductLine.efunXM or ProductLine.useMobo == true then
        _InitOver()
    else
        YmnSdkMgr.CallInitSdk()
    end
end

-- SDKèµ„æºåˆå§‹åŒ–
function SdkMgr.CallInitResData()
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        -- do nothing.
    else
        HwSdkMgr.InitResData()
    end
end

-- ç”¨æˆ·ç™»å½•
function SdkMgr.CallLogin(callback, login_type)
    if SdkMgr.LoginSuccess and type(callback) == "function" then
        print("SdkMgr.Login LoginSuccess")
        callback()
    else
        -- åŸ‹ç‚¹
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkCallLogin)
        --
        SdkMgr.LoginCallback = callback
        --
        if ProductLine.UseMainland or ProductLine.UseHWYMN or cc.PLATFORM_OS_WINDOWS == TargetPlatform then
            YmnSdkMgr.CallLogin(nil,login_type)
        else
            HwSdkMgr.CallLogin()
        end
    end
end

-- ç”¨æˆ·ç™»å‡º
function SdkMgr.CallLoginOut()
    SdkMgr.LogToBT = false
    if ClientLocalData and ClientLocalData.UserInfo then
        ClientLocalData.UserInfo.web_logged_in = "0"
        ClientLocalData.SaveUserInfo()
    end
    if ProductLine.UseMainland or ProductLine.UseHWYMN or cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        YmnSdkMgr.CallLoginOut()
    else
        HwSdkMgr.CallLoginOut(true)
    end
end

-- ç½‘è·¯å¼ºåˆ¶ç”¨æˆ·ç™»å‡º
function SdkMgr.CallLoginOutByNet()
    if ProductLine.UseMainland or ProductLine.UseHWYMN or cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        SdkMgr.CallLoginOut()
    end
end

-- ç”¨æˆ·ç™»å‡º
function SdkMgr.CheckLoginOut()
    if ProductLine.UseMainland then
        -- do nothing.
    else
        -- HwSdkMgr.CheckLoginOut()
    end
end

-- ç”¨æˆ·åˆ‡æ¢è´¦å·
function SdkMgr.CallSwitchAccount()
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        -- do nothing.
    else
        HwSdkMgr.ChangeAccount()
    end
end

-- è´¦å·ç®¡ç†ä¸­å¿ƒ
function SdkMgr.CallAccoutManager()
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        -- do nothing.
    else
        HwSdkMgr.ShowAccoutManage()
    end
end

--è®¾ç½®æœ¬åœ°è®¡è´¹ç‚¹åˆ—è¡¨
function SdkMgr.SetPayInfos(infos)
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        -- do nothing.
    else
        HwSdkMgr.SetPayInfos(infos)
    end
end

--æ£€æŸ¥æ¼å•
function SdkMgr.CheckPayStore()
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        -- do nothing.
    else
        HwSdkMgr.CheckPayStore(nfos)
    end
end

-- æ”¯ä»˜ (Kiá»ƒm tra & trá»« VÃ­ Xu trá»±c tiáº¿p qua Web API; thiáº¿u Xu thÃ¬ má»Ÿ Web Náº¡p Xu)
function SdkMgr.Pay(productInfo,cb)
    local host = (LoginFileServer and LoginFileServer.host) or "160.250.133.81"
    host = string.gsub(tostring(host), "^https?://", "")
    host = string.gsub(host, ":%d+.*$", "")
    local webPort = (string.find(host, "^192%.168%.") or host == "127.0.0.1" or host == "localhost") and ":8088" or ""
    local webUrl = "http://" .. host .. webPort .. "/qqsg/account.php?tab=recharge"
    local payId = (productInfo and tonumber(productInfo.pid)) or 0
    local xu = (productInfo and productInfo._xuPrice) or 0
    local xuText = (xu > 0 and (tostring(xu) .. " Xu")) or "Xu"
    local playerId = (PlayerData and tonumber(PlayerData.id)) or 0
    local userName = (ClientLocalData and ClientLocalData.UserInfo and ClientLocalData.UserInfo.user_name) or ""
    local password = (ClientLocalData and ClientLocalData.UserInfo and ClientLocalData.UserInfo.password) or ""

    local function urlEnc(s)
        s = tostring(s or "")
        return string.gsub(s, "([^%w%-_%.~])", function(c)
            return string.format("%%%02X", string.byte(c))
        end)
    end

    local function showAlert(text, onOk, onCancel)
        local html = Utils.GenerateHtmlStr({tostring(text), "new_common", 24})
        if onCancel then
            PageMgr.OpenView("src.app.common.view.UIDialogBox", Common.Pack("title_chongzhi", html, nil, "san_slg_common_ok", function()
                PageMgr.CloseView()
                if onOk then onOk() end
            end, "san_slg_common_cancel", function()
                PageMgr.CloseView()
                onCancel()
            end))
        else
            PageMgr.OpenView("src.app.common.view.UIDialogBox", Common.Pack("title_chongzhi", html, nil, "san_slg_common_ok", function()
                PageMgr.CloseView()
                if onOk then onOk() end
            end))
        end
    end

    local function doBuyWithXu()
        local apiUrl = "http://" .. host .. webPort .. "/qqsg/api/buy_with_xu.php"
        local postBody = "playerId=" .. urlEnc(playerId)
            .. "&userName=" .. urlEnc(userName)
            .. "&password=" .. urlEnc(password)
            .. "&payId=" .. urlEnc(payId)
        if Waiting and Waiting.Show then Waiting.Show() end
        wolf.NetHttp:GetInstance():HttpPost(apiUrl, postBody, #postBody, function(evt_data)
            if Waiting and Waiting.Hide then Waiting.Hide() end
            local body = ""
            if evt_data and evt_data.GetData_object then
                local nm = evt_data:GetData_object()
                if nm and nm.GetDataMSG then body = nm:GetDataMSG() or "" end
            end
            local ok, res = pcall(function()
                return SdkMgr.cjson.decode(body ~= "" and body or "{}")
            end)
            if ok and type(res) == "table" and res.ok == true then
                showAlert(res.msg or "Mua thành công!", function()
                    if ChargeMgr and ChargeMgr.RequestInfo then
                        pcall(ChargeMgr.RequestInfo)
                    end
                end)
            elseif ok and type(res) == "table" and res.code == "INSUFFICIENT_XU" then
                local msg = (res.msg or "Số dư Ví Xu không đủ!") .. "\nNhấn Đồng ý để mở Web tạo Ticket Nạp Xu?"
                showAlert(msg, function()
                    if Utils and Utils.JumpToBrowser then Utils.JumpToBrowser(webUrl) end
                end, function() end)
            else
                local errMsg = (ok and type(res) == "table" and res.msg) or "Không kết nối được máy chủ Web Ví Xu. Vui lòng thử lại!"
                showAlert(errMsg)
            end
        end, false)
    end

    local confirmMsg = "Xác nhận mua gói này với giá " .. xuText .. " từ Ví Xu Web?\n(Nếu đủ Xu sẽ trừ Xu và cộng KNB + điểm VIP ngay lập tức)"
    showAlert(confirmMsg, doBuyWithXu, function() end)
end

function SdkMgr.OtherPay(platform,productInfo)
    if ProductLine.UseMainland and cc.PLATFORM_OS_ANDROID == TargetPlatform then
        productInfo.platform = platform
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "thirdPay", { SdkMgr.cjson.encode(productInfo) }, "(Ljava/lang/String;)V")
        MessageInfo.ShowMsgError("è¿›å…¥ä¸‰æ–¹æ”¯ä»˜")
        TrackerMgr.SendChargeOrderRequest(productInfo)
    end
end

-- æ”¯ä»˜å®Œï¼ŒæŽ¥å—æ”¶è´§
function SdkMgr.ReceiptGoods(recvdata)
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        -- do nothing.
    else
        PayMentMgr.ReceiptGoods(recvdata)
    end
end

-- å¹¿å‘Šå¢™
function SdkMgr.CallAddWall(isbefore,callback,force)
    if ProductLine.UseMainland == true or cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        if callback then callback() end
    else
        HwSdkMgr.efunAddWall(isbefore,callback,force)
    end
end

--æ¸¸æˆæŽ¨è
function SdkMgr.ShowRecommend()
    if ProductLine.UseMainland == false then
        if ProductLine.UseSixWaves == true then
            HwSdkMgr.ShowXSellPopUp()
        end
    end
end

-- è®¾ç½®æ‚¬æµ®çª—çš„å¯è§æ€§
function SdkMgr.CallSetToolBarVisible(visible)
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        YmnSdkMgr.CallSetToolBarVisible(visible)
    else
        -- do nothing.
    end
end

--ä¸Šä¼ ä»»åŠ¡ç­‰çº§ä¿¡æ¯
function SdkMgr.CallSubmitData(event, playerId, playerName, playerLv, playerVip, createTime, spent)
    if ProductLine.UseMainland or ProductLine.UseHWYMN then --ProductLine.UseMainland
        YmnSdkMgr.CallSubmitData(event, playerId, playerName, playerLv, playerVip, createTime, spent)
    else
        HwSdkMgr.CallSubmitData(playerId, playerName, playerLv, playerVip, createTime, spent)
    end
end

-- åˆ¤æ–­åŠŸèƒ½æ’ä»¶æ˜¯å¦æ”¯æŒ
function SdkMgr.CallIsSupportFunction(func_name)
    local is_support = true

    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        is_support = YmnSdkMgr.CallYmnIsSupportFunction(func_name)
    else
        is_support = HwSdkMgr.IsSupportFunc(func_name)
    end

    return is_support
end

-- è°ƒç”¨åŠŸèƒ½æ’ä»¶
function SdkMgr.CallFunction(func_name, args, success_recv, fail_recv)
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        YmnSdkMgr.CallYmnCallFunction(func_name, args, success_recv, fail_recv)
    else
        HwSdkMgr.CallFunc(func_name, args, success_recv, fail_recv)
    end
end

--æ›´æ–°å¤´åƒ
function SdkMgr.GetRoleInfoComplete()
    -- Utils.Delay(function ( ... )
    --         MessageBox.ShowMsg("å‘èµ·æ›´æ–°å¤´åƒè¯·æ±‚", "å…³é—­", PageMgr.CloseView)
    --     end,1)
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        -- ç”ŸæˆäºŒç»´ç 
        if PlayerData.uniqueId ~= nil then
            SdkMgr.CallCreateQRcode(string.format("%s&uniqueId=%s&shareServerUrl=%s&shareType=%s", tostring(PlayerData.shareUrl), tostring(PlayerData.uniqueId), tostring(PlayerData.shareServerUrl), "10"), 144, 144, 4)
            SdkMgr.CallCreateQRcode(string.format("%s&uniqueId=%s&shareServerUrl=%s&shareType=%s", tostring(PlayerData.shareUrl), tostring(PlayerData.uniqueId), tostring(PlayerData.shareServerUrl), "1"), 144, 144, 1)
            SdkMgr.CallCreateQRcode(string.format("%s&uniqueId=%s&shareServerUrl=%s&shareType=%s", tostring(PlayerData.shareUrl), tostring(PlayerData.uniqueId), tostring(PlayerData.shareServerUrl), "2"), 144, 144, 2)
            SdkMgr.CallCreateQRcode(string.format("%s&uniqueId=%s&shareServerUrl=%s&shareType=%s", tostring(PlayerData.shareUrl), tostring(PlayerData.uniqueId), tostring(PlayerData.shareServerUrl), "3"), 144, 144, 3)
        end
        -- Utils.Delay(function ( ... )
        --     MessageBox.ShowMsg("å‘èµ·æ›´æ–°å¤´åƒè¯·æ±‚", "ç¡®å®š", PageMgr.CloseView)
        -- end,1)
        -- åŒæ­¥å®žåè®¤è¯ä¿¡æ¯
        if SdkMgr.hasAuth then
            local net_msg = {}
            if SdkMgr.isNonage then
                net_msg["isAdult"] = 0
            else
                net_msg["isAdult"] = 1
            end
            net_msg["birthYear"] = SdkMgr.years or 0
            Network.Send_A("player@updatePlayerAdult", net_msg, nil)
        end
    else
        -- do nothing.
    end
end

-- æ›´æ–°çŽ©å®¶å¤´åƒ
function SdkMgr.UpdateHeadPic(player_pic)
    if ProductLine.UseMainland or ProductLine.UseHWYMN then
        YmnSdkMgr.UpdateHeadPic(player_pic)
    else
        -- do nothing.
    end
end

-- åˆå§‹åŒ–å®žåä¿¡æ¯
function SdkMgr.CallInitRealName()
    if ProductLine.UseMainland then
        YmnSdkMgr.CallInitRealName()
    else
        -- å›½å¤–æ— å®žåè®¤è¯
        SdkMgr.hasAuth = true
        SdkMgr.isNonage = false
        SdkMgr.isGuest = nil
    end
end

-- æŸ¥è¯¢å®žåè®¤è¯ä¿¡æ¯
function SdkMgr.CallGetRealName(callback)
    if ProductLine.UseMainland then
        if true then
            YmnSdkMgr.CallGetRealName(callback)
        else
            -- åªé™åˆ¶æ¸¸å®¢ç™»é™†ï¼Œæ£€æŸ¥å®žåè®¤è¯
            YmnSdkMgr.CallIsGuestAccount(callback)
        end
    else
        -- do nothing.
    end
end

-- è®¾ç½®å®žåè®¤è¯ä¿¡æ¯
function SdkMgr.CallSetRealName(name, identity_number, callback)
    if ProductLine.UseMainland then
        YmnSdkMgr.CallSetRealName(name, identity_number, callback)
    else
        -- do nothing.
    end
end

-- æŸ¥è¯¢ç”¨æˆ·æ˜¯å¦ä¸ºæ¸¸å®¢
function SdkMgr.CallIsGuestAccount(callback)
    if ProductLine.UseMainland  then
        YmnSdkMgr.CallIsGuestAccount(callback)
    else
        -- do nothing.
    end
end

---------------------------------------------------------------------------------------------------------------------------------------------
-- èŽ·å–æ¸¸æˆçš„æ¸ é“å·
function SdkMgr.CallGetChannelId()
    if SdkMgr.channel_id ~= nil then
        return SdkMgr.channel_id
    else
        SdkMgr.channel_id = "0"
        --
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.luaoc.callStaticMethod("RootViewController", "getChannelId", { func = function(args) SdkMgr.channel_id = args end })
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local func = function(arg) SdkMgr.channel_id = arg end
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getChannelID", { func }, "(I)V")
        end
        ProductLine.CheckUseCustomImageRes()
        return SdkMgr.channel_id
    end
end

-- èŽ·å–è®¾å¤‡ä¿¡æ¯(è®¾å¤‡å·#æœºåž‹#ç½‘ç»œçŽ¯å¢ƒ,è¿è¥å•†)
function SdkMgr.CallGetPhoneInfo()
    if SdkMgr.phone_info ~= nil then
        return SdkMgr.phone_info
    else
        SdkMgr.phone_info = "unknown#PC#unknown"
        --
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.luaoc.callStaticMethod("RootViewController", "getDeviceInfo", { func = function(args) SdkMgr.phone_info = args end })
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local func = function(arg) SdkMgr.phone_info = arg end
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getPhoneInfo", { func }, "(I)V")
        end
        --
        return SdkMgr.phone_info
    end
end

-- èŽ·å–èŽ·å–è®¾å¤‡è¯­è¨€ä¿¡æ¯ 
function SdkMgr.CallGetPhoneLanguage()
    if SdkMgr.language ~= nil then
        return SdkMgr.language
    else
        --
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            if SdkMgr.luaoc == nil then SdkMgr.luaoc = require "src.cocos.cocos2d.luaoc" end
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            if SdkMgr.luaj == nil then SdkMgr.luaj = require "src.cocos.cocos2d.luaj" end
        end
        --
        SdkMgr.language = "zh-CN"
        --
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.luaoc.callStaticMethod("RootViewController", "getDeviceLanguage", { func = function(args) SdkMgr.language = args end })
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local func = function(arg) SdkMgr.language = arg end
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "GetDeviceLanguage", { func }, "(I)V")
        end
        --
        SdkMgr.language = string.split(SdkMgr.language, "-")[1]
        --
        return SdkMgr.language
    end
end

-- èŽ·å–è®¾å¤‡å®‰å…¨åŒºåŸŸ
function SdkMgr.CallGetPhoneSafeArea()
    if SdkMgr.safe_area ~= nil then
        return SdkMgr.safe_area
    else
        SdkMgr.safe_area = {}
        SdkMgr.safe_area.top    = 0
        SdkMgr.safe_area.left   = 0
        SdkMgr.safe_area.bottom = 0
        SdkMgr.safe_area.right  = 0
        --
        local version_strs = string.split(ConstantConfig.buildVersion, ".")
        if tonumber(version_strs[4]) < 44400 then
            -- do nothing.
        else
            if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
                SdkMgr.luaoc.callStaticMethod("RootViewController", "getPhoneSafeArea", { func = function(args)
                    args = string.gsub(args, "{", "")
                    args = string.gsub(args, "}", "")
                    args = string.split(args, ",")
                    SdkMgr.safe_area.top    = tonumber(args[1]) * 2
                    SdkMgr.safe_area.left   = tonumber(args[2]) * 2
                    SdkMgr.safe_area.bottom = tonumber(args[3]) * 2
                    SdkMgr.safe_area.right  = tonumber(args[4]) * 2
                end })
            end
        end
        --
        return SdkMgr.safe_area
    end
end

--èŽ·å–ç™»å½•æ–¹å¼çš„è®¾ç½®(0 è¾¹é”‹ç™»å½•  1 æ¸¸æˆå†…ç™»å½•)
function SdkMgr.CallGetLoginType()
    if SdkMgr.login_type ~= nil then
        return SdkMgr.login_type
    else
        SdkMgr.login_type = "0"
        --
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.login_type = "0"
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local parm = { "SLG_ENABLE_LOGIN", function(args) SdkMgr.login_type = args end }
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getManifestValue", parm, "(Ljava/lang/String;I)V")
        end
        --
        return SdkMgr.login_type
    end
end

--èŽ·å–ç™»å½•æ–¹å¼çš„è®¾ç½®(0 å®Œå…¨æ’ä»¶æŽ§åˆ¶  1 å¾®ä¿¡ 2 æ”¯ä»˜å® 3æ”¯ä»˜å®å’Œå¾®ä¿¡)
function SdkMgr.CallGetChargeType()
    if SdkMgr.charge_type ~= nil then
        return SdkMgr.charge_type
    else
        SdkMgr.charge_type = "0"
        --
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.charge_type = "0"
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local parm = { "SLG_CHARGE_TYPE", function(args) SdkMgr.charge_type = args or "0" end }
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getManifestValue", parm, "(Ljava/lang/String;I)V")
        end
        --
        return SdkMgr.charge_type
    end
end

-- èŽ·å–macåœ°å€
function SdkMgr.CallGetMacAddress()
    if SdkMgr.mac ~= nil then
        return SdkMgr.mac
    else
        SdkMgr.mac = "unknown"
        --
        if cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local func = function(arg) SdkMgr.mac = arg end
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getMac", { func }, "(I)V")
        end
        --
        return SdkMgr.mac
    end
end

function SdkMgr.CheckBuildVersion( target_version )
    print("CheckBuildVersion:  ".. target_version)
    local signs = string.split(ConstantConfig.buildVersion,".")
    local version = tonumber(signs[4])
    local target_ver = tonumber(target_version)
    if version >= target_ver then
        return true
    end
    return false
end

function SdkMgr.CallAndroidIMEI(  )
    if SdkMgr.imei then
        return SdkMgr.imei
    end
    if not SdkMgr.phone_info then
        SdkMgr.CallGetPhoneInfo()
    end
    SdkMgr.imei = nil
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local temp = string.split(SdkMgr.phone_info,"#")
        SdkMgr.imei = temp[1]
    end
    return SdkMgr.imei
end

function SdkMgr.CallGetAndroidId(  )
    if not SdkMgr.CheckBuildVersion(45203) then
        return
    end

    if SdkMgr.android_id then
        return SdkMgr.android_id
    end

    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) SdkMgr.android_id = arg end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getAndroidIDToLua", { func }, "(I)V")
    end
    return SdkMgr.android_id
end

function SdkMgr.CallGetIDFA(  )
    if not SdkMgr.CheckBuildVersion(44727) then
        return
    end
    if SdkMgr.idfa then
        return SdkMgr.idfa
    end
    SdkMgr.idfa = nil
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "getADUid", { func = function(args) SdkMgr.idfa = args end  })
    end
    return SdkMgr.idfa
end

function SdkMgr.CallGetIDFV(  )
    if not SdkMgr.CheckBuildVersion(45203) then
        return
    end
    if SdkMgr.idfv then
        return SdkMgr.idfv
    end
    SdkMgr.idfv = nil
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "getADVindor", { func = function(args) SdkMgr.idfv = args end })
    end
    return SdkMgr.idfv
end

--ä¿å­˜ç™½åå•
function SdkMgr.SaveWhiteCode(code)
    local subStrs = string.split(code, " ")
    if subStrs[1] == "*debug" then
        if subStrs[2] == "1" then
            ClientLocalData.UserInfo.debug = "1"
        else
            ClientLocalData.UserInfo.debug = "0"
        end
    else
        ClientLocalData.UserInfo.white_code = code
    end
    ClientLocalData.SaveUserInfo()
end

--èŽ·å–ç™½åå•
function SdkMgr.GetWhiteCode()
    if ClientLocalData.UserInfo.white_code ~= nil then
        return ClientLocalData.UserInfo.white_code
    else
        return ""
    end
end

--åˆ¤æ–­æ˜¯å¦åˆ†äº«åŠŸèƒ½
function SdkMgr.CallGetShareEnable()
    if SdkMgr.enable_share == nil then
        --
        SdkMgr.enable_share = true
        --
        if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
            -- do nothing.
        elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            --
            SdkMgr.enable_share = SdkMgr.CallIsSupportFunction("sharesdk_show_share_wx")
            --
            local invalid_channels = { "22000113", "22000114", "22000120", "22000121", "22000122", "22000123", "22000124", "22000125", "22000126", "22000127" }
            --
            for idx = 1, #invalid_channels do
                if SdkMgr.CallGetChannelId() == invalid_channels[idx] then
                    SdkMgr.enable_share = false
                    break
                end
            end
            --
            if     ProductLine.useEfun == true 
                or ProductLine.useMobo == true
                or ProductLine.efunRPIN == true
                or ProductLine.efunXM == true then
                SdkMgr.enable_share = true
            end
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            --
            SdkMgr.enable_share = SdkMgr.CallIsSupportFunction("sharesdk_show_share_wx")
            --
            local invalid_channels = { "90003", "900031", "900171", "90004", "90001", "90002", "90013", "90008", "90010", "90015", "90012", "90038", "90011", "90021", "90007",
                                       "90039", "90009", "90019", "90042", "90043", "90045", "90020", "90046", "90041", "90047", "90048", "90049", "90050", "90051", "90052",
                                       "900531", "900532", "90054", "90055", "90056", "90057", "90058", "90063", "900631", "900024" }
            --
            for idx = 1, #invalid_channels do
                if SdkMgr.CallGetChannelId() == invalid_channels[idx] then
                    SdkMgr.enable_share = false
                    break
                end
            end
            --
            if     ProductLine.useEfun == true 
                or ProductLine.useMobo == true
                or ProductLine.efunRPIN == true
                or ProductLine.efunXM == true then
                SdkMgr.enable_share = true
            end
        end
    end
    --
    return SdkMgr.enable_share
end

--åˆ¤æ–­æ˜¯å¦éœ€è¦æ˜¾ç¤ºlogo
function SdkMgr.CallGetShowLogo()
    if SdkMgr.enable_show_logo == nil then
        --
        SdkMgr.enable_show_logo = true
        --
        if ProductLine.UseBT == true then
            SdkMgr.enable_show_logo = false
        elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            --
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local func = function(arg)
                if arg == "0" then
                    SdkMgr.enable_show_logo = false
                end
            end
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getManifestValue", { "show_logo" , func }, "(Ljava/lang/String;I)V")
        end
    end
    --
    return SdkMgr.enable_show_logo
end

--åˆ¤æ–­æ˜¯å¦éœ€è¦é«˜çº§VIP
function SdkMgr.CallGetVIPEnable()
    if SdkMgr.enable_show_vip == nil then
        --
        if ProductLine.UseMainland == false then
            SdkMgr.enable_show_vip = false
        else
            SdkMgr.enable_show_vip = true
        end
        --
        local invalid_channels = { "900531", "900532", "22000120", "22000125", "900024" }
        --
        for idx = 1, #invalid_channels do
            if SdkMgr.CallGetChannelId() == invalid_channels[idx] then
                SdkMgr.enable_show_vip = false
                break
            end
        end
    end
    --
    return SdkMgr.enable_show_vip
end

--åˆ¤æ–­æ˜¯å¦éšè—ç‰ˆæœ¬ä¿¡æ¯
function SdkMgr.CallCopyrightEnable()
    if SdkMgr.enable_copyright == nil then
        --
        SdkMgr.enable_copyright = true
        --
        if     ProductLine.UseMainland == false then
            SdkMgr.enable_copyright = false
        elseif ConstantConfig.buildChannel == "761" or
                ConstantConfig.buildChannel == "821" or
                ConstantConfig.buildChannel == "822" or
                ProductLine.UseBT == true then
            SdkMgr.enable_copyright = false
        else
            if SdkMgr.CallGetChannelId() == "22000121" 
            or SdkMgr.CallGetChannelId() == "22000126" 
            or SdkMgr.CallGetChannelId() == "22000127" 
            or SdkMgr.CallGetChannelId() == "22000360"
            or SdkMgr.CallGetChannelId() == "22000361"
            or SdkMgr.CallGetChannelId() == "22000362"
            or SdkMgr.CallGetChannelId() == "22000363"
            or SdkMgr.CallGetChannelId() == "22000364"
            or SdkMgr.CallGetChannelId() == "22000365"
            or SdkMgr.CallGetChannelId() == "22000366"
            or SdkMgr.CallGetChannelId() == "22000370"
            or SdkMgr.CallGetChannelId() == "22000371"
            or SdkMgr.CallGetChannelId() == "22000440"
            or SdkMgr.CallGetChannelId() == "22000441"
            or SdkMgr.CallGetChannelId() == "22000500"
            or SdkMgr.CallGetChannelId() == "900024" then
                SdkMgr.enable_copyright = false
            end
        end
    end
    --
    return SdkMgr.enable_copyright
end

--åˆ¤æ–­æ˜¯å¦éšè—ç¤¼å“ç ä¿¡æ¯
function SdkMgr.CallRedeemCodeEnable()
    if SdkMgr.enable_redeemcode == nil then
        SdkMgr.enable_redeemcode = true
        if RecentServerData.ServerInfo.serverId == "490001" 
            or ConstantConfig.buildChannel == "851"
            or RecentServerData.ServerInfo.serverId == "290001" 
            or RecentServerData.ServerInfo.serverId == "590001" 
            or RecentServerData.ServerInfo.serverId == "690001"
            or SdkMgr.CallGetChannelId() == "22000365"
            or SdkMgr.CallGetChannelId() == "22000370"
            or SdkMgr.CallGetChannelId() == "22000371" 
            or SdkMgr.CallGetChannelId() == "22000440"
            or SdkMgr.CallGetChannelId() == "22000441" then
                SdkMgr.enable_redeemcode = false
        end
    end
    return SdkMgr.enable_redeemcode
end

--æ ¹æ®å­—ç¬¦ä¸²ç”ŸæˆäºŒç»´ç (è€—æ—¶ï¼Œæ–°çš„çº¿ç¨‹æ‰§è¡Œ)
function SdkMgr.CallCreateQRcode(url, width, height, type)
    -- åˆ é™¤æ—§çš„äºŒç»´ç 
    local file_name = string.format("%sQRcode_%s_%s.png", wolf.Utility:GetUserSaveDirectory(), PlayerData.uniqueId, type)
    if cc.FileUtils:getInstance():isFileExist(file_name) then
        cc.FileUtils:getInstance():removeFile(file_name)
    end
    --
    file_name = string.format("%sQRcode_%s_%s_%s.png", wolf.Utility:GetUserSaveDirectory(), PlayerData.uniqueId, type, width)
    --
    if cc.FileUtils:getInstance():isFileExist(file_name) == false then
        if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
            print("SdkMgr.CallCreateQRcode(" .. tostring(url) .. ")")
        elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.luaoc.callStaticMethod("RootViewController", "createQRcode", { url = url, width = width , height = height , file_name = file_name })
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "createQRcode", { url, width, height, file_name }, "(Ljava/lang/String;IILjava/lang/String;)V")
        end
    end
end

--ä¿å­˜å›¾ç‰‡è‡³ç›¸å†Œ
function SdkMgr.CallSaveImageToAlbum(need_screen_shot, node, callback)
    if need_screen_shot then
        SdkMgr.CallScreenShot(node, function ( ... )
            SdkMgr.CallSaveImageToAlbum(false, node, callback)
        end)
    else
        local file_name = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
            print("SdkMgr.CallSaveImageToAlbum")
            if callback ~= nil then callback(-1) end
        elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.luaoc.callStaticMethod("RootViewController", "saveImageToAlbum", { file_name = file_name, func = function(args)
                local code = tonumber(args)
                if callback ~= nil then callback(code) end
            end })
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "saveImageToAlbum", { file_name}, "(Ljava/lang/String;)V")
            if callback ~= nil then callback(0) end
        end
    end
end

--æˆªå›¾
function SdkMgr.CallScreenShot(node, callback)
    local rect = node:GetAABBRect()
    rect.x = (rect.x)/wolf.SystemData:GetScaleMin()
    rect.y = (rect.y)/wolf.SystemData:GetScaleMin()
    --rect.w = (rect.w)/wolf.SystemData:GetScaleMin()
    --rect.h = (rect.h)/wolf.SystemData:GetScaleMin()
    --
    wolf.GameRoot:GetInstance():CaptureScreen("ScreenShot.png", node:GetWorldPos().x, node:GetWorldPos().y, rect.w, rect.h)
    return Utils.Delay(function( ... )
        if callback ~= nil then callback() end
    end, 0.2)
end

function SdkMgr.GetFristLoadingFileName( )
    local file = ""
    if ProductLine.isUseCustomImage then
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            local function InitFile( _file )
                file = _file
            end
            SdkMgr.luaoc.callStaticMethod("RootViewController", "getLoadingImageFile", { func = InitFile})
        end
    end
    if file and string.len(file) < 3 then
        file = nil
    end
    return file
end

function SdkMgr.CheckCustomImageEnable()
    if type(SdkMgr.custom_image_res_enable) ~= "nil" then
        return SdkMgr.custom_image_res_enable
    end
    SdkMgr.custom_image_res_enable = false
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local function Set( enable )
            SdkMgr.custom_image_res_enable = enable
        end
        SdkMgr.luaoc.callStaticMethod("RootViewController", "IsUseCustomImage", { func = Set})
    end
    return SdkMgr.custom_image_res_enable
end

function SdkMgr.GetLoginBgFileName( )
    local file = ""
    if ProductLine.isUseCustomImage then
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            local function InitFile( _file )
                file = _file
            end
            SdkMgr.luaoc.callStaticMethod("RootViewController", "getLoginImageFile", { func = InitFile})
        end
    end
    if file and string.len(file) < 3 then
        file = nil
    end
    return file
end

function SdkMgr.GetLoginBgVisible(  )
    local visible = false
    if ProductLine.isUseCustomImage then
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            local function SetVisible( bool )
                visible = bool
            end
            SdkMgr.luaoc.callStaticMethod("RootViewController", "getGongChengBGVisible", { func = SetVisible})
        end
    end
    return visible
end

function SdkMgr.GetLogoFileName( )
    local file = ""
    if ProductLine.isUseCustomImage then
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            local function InitFile( _file )
                file = _file
            end
            SdkMgr.luaoc.callStaticMethod("RootViewController", "getLogoImageFile", { func = InitFile})
        end
    end
    if file and string.len(file) < 3 then
        file = nil
    end
    return file
end

