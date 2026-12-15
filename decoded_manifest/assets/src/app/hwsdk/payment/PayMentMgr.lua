require "src.app.hwsdk.payment.PaymentInfo"
require "src.app.hwsdk.payment.PaymentData"
require "src.app.hwsdk.payment.PayStoreData"

PayMentMgr = PayMentMgr or {}

PayMentMgr.AppStorePoints = {
    [1] = "com.sixwaves.threekings.60yb",
    [2] = "com.sixwaves.threekings.300yb",
    [3] = "com.sixwaves.threekings.980yb",
    [4] = "com.sixwaves.threekings.2000yb",
    [5] = "com.sixwaves.threekings.3380yb",
    [6] = "com.sixwaves.threekings.6780yb",
    [7] = "com.sixwaves.threekings.basic_m_card",
    [8] = "com.sixwaves.threekings.adv_m_card",
}

PayMentMgr.GooglePayGTPoints = {
    [1] = "com.sixwaves.threekings.gp.60yb",
    [2] = "com.sixwaves.threekings.gp.300yb",
    [3] = "com.sixwaves.threekings.gp.980yb",
    [4] = "com.sixwaves.threekings.gp.2000yb",
    [5] = "com.sixwaves.threekings.gp.3380yb",
    [6] = "com.sixwaves.threekings.gp.6780yb",
    [7] = "com.sixwaves.threekings.gp.basic_m_card",
    [8] = "com.sixwaves.threekings.gp.adv_m_card",
}

PayMentMgr.GooglePayJPPoints = {
    [1] = "com.sixwaves.threekingsjp.gp.60yb",
    [2] = "com.sixwaves.threekingsjp.gp.300yb",
    [3] = "com.sixwaves.threekingsjp.gp.1020yb",
    [4] = "com.sixwaves.threekingsjp.gp.2020yb",
    [5] = "com.sixwaves.threekingsjp.gp.3380yb",
    [6] = "com.sixwaves.threekingsjp.gp.6780yb",
    [7] = "com.sixwaves.threekingsjp.gp.platinum",
    [8] = "com.sixwaves.threekingsjp.gp.gold",
}

PayMentMgr.MapCfg = {
    [1] = 1,
    [2] = 2,
    [3] = 4,
    [4] = 5,
    [5] = 6,
    [6] = 7,
    [7] = 8,
    [8] = 9,
}

function PayMentMgr.GetSkuList(  )
    local list = {}
    if ProductLine.UseSixWaves then
        list = PayMentMgr.GooglePayGTPoints
    elseif ProductLine.UseJPSixWaves then
        list = PayMentMgr.GooglePayJPPoints
    end
    return list
end

function PayMentMgr.Init()
    PayMentMgr.paylist = {}
    PaymentData.Init()
    PayStoreData.Init()
    PayMentMgr.localprices = {}
end

function PayMentMgr.Start()
    PaymentData.Start()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "InitPaySDK", { })
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local skus = PayMentMgr.GetSkuList()
        local pnts = ""
        if #skus > 0 then
            skus = SdkMgr.cjson.encode(skus)
            if ProductLine.UseJPSixWaves then
                pnts = AccountConfig.SwJPGBillingKey
            else
                pnts = AccountConfig.SwGBillingKey
            end
        else
            skus = ""
        end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "InitPaySDK", {skus,pnts}, "(Ljava/lang/String;Ljava/lang/String;)V");
    end
end

function PayMentMgr.Over()
     PaymentData.Over()
end

function PayMentMgr.Free()
    PaymentData.Free()
    PayStoreData.Free()
    PayMentMgr.localprices = {}
    PayMentMgr.paylist = {}
end

function PayMentMgr.MoboPay(cardtype,price,pid,pname)
    if ProductLine.useMobo == true then
        local msg = {
            role_id             = PlayerData.uniqueId.."",
            role_name           = PlayerData.name.."", 
            server_id           = PlayerData.serverId.."",
            product_price       = tonumber(price),
            card_type           = "0",
            product_name        = pname,
            productId           = pid,
            product_price_str   = MoboMgr.GetPrice(pid)
        }
        if card_type ~= nil then
            msg.card_type   = cardtype..""
        end
        PayMentMgr.PlatFormPay(msg)
    end
end

function PayMentMgr.MyCardPay(pid)
    if ProductLine.UseSwMyCard == true then
        local net_msg = {       
            pid                 = pid,                      --商品档位
            num                 = 1,                        --购买数量
            tradeType           = "1",                      --1.android APP 2.WEB
            sandBoxMode         = ConstantConfig.isDebug,   --是否沙盒
        }
        Network.Send_A("mycard@createOrder", net_msg, function ( evt_data )
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                --recv_data.data.orderId
                PayMentMgr.PlatFormPay({authcode = recv_data.data.authCode,sandbox = net_msg.sandBoxMode})
            else
                print("mycard createOrder error")
            end
        end)
    end
end

function PayMentMgr.MyCardOrderCheck(authcode)
    if ProductLine.UseSwMyCard == true then
        Network.Send_A("mycard@payOrder", {authcode=authcode}, function ( evt_data )
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                MessageInfo.ShowMsgError("sdk_pay_info")
                --authcode
                PayMentMgr.SendPurchaseEvt(authcode,recv_data.data.sku,recv_data.data.orderId)
            else
                MessageInfo.ShowMsgError(recvdata.data.msg)
                print("mycard createOrder error")
            end
        end)
    end
end

--检查本地订单(IOS处理本地漏单)
function PayMentMgr.CheckBadPayOrder()
    if ProductLine.UseJPSixWaves then
        return
    end
    if table.nums(PaymentData.cache) > 0 then
        local sortlist = {}
        --value 1.receipt  2.time
        for gmorderId,value in pairs(PaymentData.cache) do
            table.insert(sortlist,value[2])
        end
        table.sort(sortlist,function (time1,time2)
            return time1 < time2
        end)

        print("order:sortlist") 
        print(sortlist)
        
        for idx,time in pairs(sortlist) do
            for gmorderId,value in pairs(PaymentData.cache) do
                if value[2] == time then
                    print("order:badorder"..gmorderId)
                    PayMentMgr.CheckReceipt(gmorderId,value[1],"","",value[3])
                end
            end
        end
    end
end

function PayMentMgr.Pay(args)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            print("order pay receive")
            args.order_id = recv_data.data.orderId
            PayMentMgr.PlatFormPay(args)
            if ProductLine.efunRPIN == true or ProductLine.efunXM == true then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BuyPrepare, {price = args.amount,pid = args.product_id})
            end
            MessageInfo.ShowMsgError("sdk_pay_oder_info")
        else
            local texts = Utils.GenerateHtmlStr({recv_data.data.msg, "new_common", 35})
            PageMgr.OpenView("src.app.common.view.UIDialogBox", Common.Pack("title_chongzhi", texts, nil, "san_slg_common_ok", PageMgr.CloseView))
        end
    end
   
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
                    PayMentMgr.Pay(args)
                end
            end)
        else
            if nil ~= args then
                local net_msg = {}
                net_msg["pid"] = args.product_id
                net_msg["num"] = args.product_count
                print("PAY:createOrder:"..args.product_id)
                Network.Send_A("foreignArea@createOrder", net_msg, Recv)
            else
                MessageInfo.ShowMsgError("sdk_pay_error_args")
            end
        end
    end
end

function PayMentMgr.QueryLocalPrice()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "QueryLocalPrice", { })
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "QueryLocalPrice", nil, "()V")
    end
end

-- 创建订单
function PayMentMgr.PlatFormPay(args)
    local info = PaymentInfo.pack(args) 
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "pay", args)
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "hwpay", {SdkMgr.cjson.encode(args)}, "(Ljava/lang/String;)V")
    end
end

--支付校验
function PayMentMgr.CheckReceipt(gmorderId,receipt,signature,gporderId,transId)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        print("PAY:服务器响应:"..Tab2String(recv_data))
        local code_succ,code_fail = 0,-1
        if UserDefine.MsgRecvOK == recv_data.state then
            print("PAY:校验成功")
            PaymentData.RemoveOrder(recv_data.data.orderId)
            HwSdkMgr.OnCheckReciptCallBack(code_succ,recv_data.data.sid,recv_data.data.state)
            PayMentMgr.SendPurchaseEvt(receipt,recv_data.data.sku,recv_data.data.orderId)
            UserTraceMgr.SendAFPurchaseEvent(recv_data.data.sku,gmorderId)
        else
            print("PAY:校验失败")
            local state = recv_data.data.state
            -- MessageInfo.ShowMsgNormal(Utils.GetString("charge_check_fail"))
            HwSdkMgr.OnCheckReciptCallBack(code_fail,recv_data.data.sid,state) 
        end
    end

    local platform,appId = "",""
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        platform  = "IOS"
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        platform  = "ANDROID"
    end

    appId   = HwUtils.GetSixWavesAppId()
    transId = transId or ""
    WLog("CHECKPAY:",appId,gmorderId,platform,transId,receipt,signature)
    PaymentData.RecordOrder(gmorderId,receipt,transId)

    if WolfVerHigh("1.0.18") == true then
        Network.Send_B("tw@checkPayNew", {appId = appId, orderId  = gmorderId, payMethod = platform,receipt = receipt,signature = signature or "",transId = transId}, Recv)
    else
        Network.Send_B("tw@checkPay", {appId = appId, orderId  = gmorderId, payMethod = platform,receipt = receipt,signature = signature or ""}, Recv)
    end
end

--本地价格
function PayMentMgr.CheckLocalPrices(prices)
    if prices == nil then
        ChargeMgr.HandleStoreException()
        return
    end

    local localprices = {}
    local pointlist   = {}

    PayMentMgr.localprices = prices

    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        pointlist = PayMentMgr.AppStorePoints
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        pointlist = PayMentMgr.GetSkuList()
    end

    for sku1,price in pairs(prices) do
        for idx,sku2 in pairs(pointlist) do
            if sku1 == sku2 then
                localprices[PayMentMgr.MapCfg[idx]] = price
            end
        end
    end
    ChargeMgr.SetLocalPrices(localprices)
    PayStoreData.SetStorePricelist(localprices)
    print("TTT: set-cache-pricelist")
    print(localprices)
end

--统计购买
function PayMentMgr.SendPurchaseEvt(rp,sku,orderId)
    local data = nil
    if ChargeMgr.dataMgr ~= nil then
        data = ChargeMgr.dataMgr:GetChargeItemInfoBySku(sku)
    end
    if data == nil then
        data = PayMentMgr.GetPayInfoBySku(sku)
    end
    PayMentMgr.pays = PayMentMgr.pays or {}
    if data ~= nil then
         local args = {
            item     = sku,
            val      = data.countAmount,
            currency = data.countCurrency,
            adjust_val = data.amount,
            adjust_currency = "JPY",
            receipt  = rp
        }
        PayMentMgr.pays[orderId] = args
        print("trace:PayMentMgr"..Tab2String(args))
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BuyComplete,args)
        HwSdkMgr.AddUserSpent(data.countAmount)
        -- if ProductLine.UseSixWaves then
        --     HwSdkMgr.SendPurchaseEvent(orderId)
        -- end
    end
end

--接受发货
function PayMentMgr.ReceiptGoods(recvdata)
    if recvdata.success then
        print("rpin:ReceiptGoods1")
        MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("charge_suc"))
        ChargeMgr.CheckRefresh() 
            print("rpin:ReceiptGoods2")
        if ProductLine.efunRPIN == true or ProductLine.efunXM == true then
            print("rpin:ReceiptGoods3")
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.PaySuccess,{price = recvdata.amount,pid = recvdata.productId})
            if recvdata.isFirst and recvdata.isFirst == true then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.FirstPay,{})
            end
        end
          
    else              
        local texts = Utils.GenerateHtmlStr({"charge_fail", "new_common", 35})
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("title_chongzhi", texts, nil, "san_slg_common_ok", PageMgr.CloseView))
    end
end

-- 支付系统监听
function PayMentMgr.OnCheckReciptCallBack(result,gporderId,state)
    print("OnCheckReciptCallBack")
    print(state)
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "CheckReceiptCallBack", {rt = result,id = gporderId, ["state"] = state})   
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "CheckReceiptCallBack", {result,gporderId}, "(ILjava/lang/String;)V")
    end
end


function PayMentMgr.ChangeAccount()
    PaymentData.ClearCache()
end

function PayMentMgr.SetPayInfos(infos)
    PayMentMgr.paylist = infos
end

function PayMentMgr.GetPayInfoBySku(sku)
    if PayMentMgr.paylist == nil then 
        return nil 
    end
    for key,data in pairs(PayMentMgr.paylist) do
        if data.productId == sku then
            return data
        end
    end
    return nil
end