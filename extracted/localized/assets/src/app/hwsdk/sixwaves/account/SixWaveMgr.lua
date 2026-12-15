require "src.app.hwsdk.sixwaves.account.WebSdkData"

SixWaveMgr = SixWaveMgr or {}
SixWaveMgr.REQ_URL = "https://account-api.6waves.com/v1/testapp2/entrance"

function SixWaveMgr.InitData()
    SixWaveMgr.access_token     = WebSdkData.cache.token
    SixWaveMgr.access_uid       = WebSdkData.cache.uid
    SixWaveMgr.access_ingameurl = WebSdkData.cache.ingameurl

    SixWaveMgr.parm             = ""
    SixWaveMgr.path             = ""
end

function SixWaveMgr.Init()
    WebSdkData.Init()
    SixWaveMgr.InitData()
end

function SixWaveMgr.Start()
end

function SixWaveMgr.Over()
end

function SixWaveMgr.Free()
    WebSdkData.Free()
end

function SixWaveMgr.SetCacheInfo(token,uid,url)
    SixWaveMgr.access_token     = token
    SixWaveMgr.access_uid       = uid
    SixWaveMgr.access_ingameurl = url
    WebSdkData.SetCache(token,uid,url)
    print("PENG:SetCacheInfo："..token.."  "..uid.."  "..url.." ")
end

function SixWaveMgr.ChangeAccount()
    HwSdkMgr.ClearWebViewCookie()
    WebSdkData.ClearCache()
    SixWaveMgr.InitData()
    SixWaveMgr.ShowLoginView()
    print("PENG:CallLoginOut")
    SdkMgr.YmnCallBack('{"code":115,"msg":"{}","deviceId":"'.."SixWaves_"..SixWaveMgr.access_uid..'"}')
end

function SixWaveMgr.CallLoginOut()
    WebSdkData.ClearCache()
    SixWaveMgr.InitData()
    SixWaveMgr.ShowLoginView()
    print("PENG:CallLoginOut")
    SdkMgr.YmnCallBack('{"code":107,"msg":"{}","deviceId":"'.."SixWaves_"..SixWaveMgr.access_uid..'"}')
end

function SixWaveMgr.CallLoginOutSmp()
    SdkMgr.YmnCallBack('{"code":107,"msg":"{}","deviceId":"'.."SixWaves_"..SixWaveMgr.access_uid..'"}')
end

function SixWaveMgr.SyncCacheParm(url)
    print("peng:SyncCacheParm url  "..url)
    local str1 = string.split(url,"#")[2]
    local list = string.split(str1,"&")

    local token,uid,url = nil,nil,nil
    for k,v in pairs(list) do
        local array = string.split(v,"=")
        if array[1] == "access_token" then
            SixWaveMgr.access_token       = array[2]
        end
        if array[1] == "uid" then
            SixWaveMgr.access_uid         = array[2]
        end
        if array[1] == "ingameurl" then
            SixWaveMgr.access_ingameurl   = string.urldecode(array[2])
        end
    end
    WebSdkData.SetCache(SixWaveMgr.access_token,SixWaveMgr.access_uid,SixWaveMgr.access_ingameurl)
    print("PENG:SyncCacheParm"..SixWaveMgr.access_token.."  "..SixWaveMgr.access_uid.."  "..SixWaveMgr.access_ingameurl.." ")
end

function SixWaveMgr.CallBackResult()
    print("PENG:CallBackResult")
    local mark = ProductLine.UseSwMyCard == true and '","thirdparty":"ANDROID_MYCARD"}' or '","thirdparty":"SixWaves"}'
    local info = '{"uid":"'..SixWaveMgr.access_uid..'","session":"'..SixWaveMgr.access_token..mark
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        WLog("access_id:"..SixWaveMgr.access_uid)
        SdkMgr.YmnCallBack('{"code":102,"msg":'..info..',"deviceId":"'.."SixWaves_"..SixWaveMgr.access_uid..'"}')
    else
        SdkMgr.YmnCallBack('{"code":102,"msg":'..info..',"deviceId":"'.."SixWaves_"..SixWaveMgr.access_uid..'"}')
    end
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLoginSuccess)
end

function SixWaveMgr.ShowLoginView()
    print("PENG:ShowLoginView:"..SixWaveMgr.GetUrl())
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkInit)

    Waiting.Show()
    wolf.NetHttp:GetInstance():HttpGet(SixWaveMgr.GetUrl(),nil,0,function (recv_data)
        Waiting.Hide()

        print("PENG:SixWaveMgr.ShowLoginView Response:")
        local recvdata = Network.RecvEvt(recv_data)
        if recvdata == nil then
            MessageInfo.ShowMsgNormal(Utils.GetString("LoginGameFailure"))
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLoginFailure)
            return
        end
        print(recvdata)

        --1.新安装&过期的session或不合法的token
        if recvdata.result == "empty" and recvdata.action == "redirect" then
            print("PENG:Recv-1")
            PageMgr.OpenView("src.app.hwsdk.sixwaves.account.SixWaveLogin", Common.Pack(recvdata.target))
            return
        end 

        --2.验证过的登录
        if recvdata.result == "verified" then
            if recvdata.action == "none" then
                print("PENG:Recv-2-1")
                MessageInfo.ShowMsgNormal(Utils.GetString("SdkLoginSuccess"))
                SixWaveMgr.CallBackResult()
            else
                print("PENG:Recv-2-2")
                PageMgr.OpenView("src.app.hwsdk.sixwaves.account.SixWaveLogin", Common.Pack(recvdata.target))
            end
            return
        end 

        --3.游客登录
        if recvdata.result == "guest" then
            SixWaveMgr.access_token     = recvdata.access_token
            SixWaveMgr.access_uid       = recvdata.uid
            SixWaveMgr.access_ingameurl = recvdata.ingameurl
            print("PENG:Recv-3-1")
            if SixWaveMgr.access_token == nil then
                print("PENG:Recv-3-2")
                PageMgr.OpenView("src.app.hwsdk.sixwaves.account.SixWaveLogin", Common.Pack(recvdata.target))
            else
                MessageInfo.ShowMsgNormal(Utils.GetString("SdkLoginSuccess"))
                SixWaveMgr.CallBackResult()
            end
            return
        end 
        MessageInfo.ShowMsgNormal(Utils.GetString("LoginGameFailure"))
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLoginFailure)
    end,false)
end

function SixWaveMgr.GetUrl()
    local id = ""
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        HwUtils.GetVid()
        id = HwUtils.vid
        if id == nil or id == "nil" then
            id = HwUtils.udid
        end
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        HwUtils.GetVid()
        id = HwUtils.vid
        if id == nil or id == "nil" then
            id = HwUtils.udid
        end
    end
    
    local parm = {}
    --语言
    parm.lang         = "zh-tw"
    --设备UID
    parm.u            = id
    --设备名称
    parm.d            = HwUtils.deviceName
    --设备系统版本
    parm.o            = HwUtils.deviceOsVersion
    --应用版本
    parm.v            = ConstantConfig.buildVersion
    --token
    parm.t            = SixWaveMgr.access_token
    --url
    parm.url          = "https://account-api.6waves.com/v1/threekings/entrance?"
    --平台
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        parm.pf = "iphone"
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        parm.pf = "android"
    else
        parm.pf = "unknow"
    end
    
    return parm.url.."lang="..parm.lang.."&access_token="..parm.t.."&u="..parm.u.."&d=".. parm.d.."&o="..parm.o .."&pf="..parm.pf.."&v="..parm.v
end

function SixWaveMgr.ShowAccoutManage()
    if SixWaveMgr.access_ingameurl ~= "" then
        PageMgr.OpenView("src.app.hwsdk.sixwaves.account.SixWaveLogin", Common.Pack(SixWaveMgr.access_ingameurl))
    else
        MessageInfo.ShowMsgNormal(Utils.GetString("T_COMM_10002"))
    end
end

function SixWaveMgr.ShowXSellPopUp()
   PageMgr.OpenView("src.app.UI.UIXSellView")
end