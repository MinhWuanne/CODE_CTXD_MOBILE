require "src.app.hwsdk.sixwavesJP.account.WebSdkData"

SixWaveJPMgr = SixWaveJPMgr or {}
SixWaveJPMgr.REQ_URL = "https://account-api.6waves.com/v1/testapp2/entrance"

function SixWaveJPMgr.InitData()
    SixWaveJPMgr.access_token     = WebSdkData.cache.token
    SixWaveJPMgr.access_uid       = WebSdkData.cache.uid
    SixWaveJPMgr.access_ingameurl = WebSdkData.cache.ingameurl

    SixWaveJPMgr.parm             = ""
    SixWaveJPMgr.path             = ""
end

function SixWaveJPMgr.Init()
    WebSdkData.Init()
    SixWaveJPMgr.InitData()
end

function SixWaveJPMgr.Start()
end

function SixWaveJPMgr.Over()
end

function SixWaveJPMgr.Free()
    WebSdkData.Free()
end

function SixWaveJPMgr.SetCacheInfo(token,uid,url)
    SixWaveJPMgr.access_token     = token
    SixWaveJPMgr.access_uid       = uid
    SixWaveJPMgr.access_ingameurl = url
    WebSdkData.SetCache(token,uid,url)
    print("PENG:SetCacheInfo："..token.."  "..uid.."  "..url.." ")
end

function SixWaveJPMgr.ChangeAccount()
    HwSdkMgr.ClearWebViewCookie()
    WebSdkData.ClearCache()
    SixWaveJPMgr.InitData()
    SixWaveJPMgr.ShowLoginView()
    print("PENG:CallLoginOut")
    SdkMgr.YmnCallBack('{"code":115,"msg":"{}","deviceId":"'..HwUtils.deviceId..'"}')
end

function SixWaveJPMgr.CallLoginOut()
    WebSdkData.ClearCache()
    SixWaveJPMgr.InitData()
    SixWaveJPMgr.ShowLoginView()
    print("PENG:CallLoginOut")
    SdkMgr.YmnCallBack('{"code":107,"msg":"{}","deviceId":"'..HwUtils.deviceId..'"}')
end

function SixWaveJPMgr.CallLoginOutSmp()
    SdkMgr.YmnCallBack('{"code":107,"msg":"{}","deviceId":"'..HwUtils.deviceId..'"}')
end

function SixWaveJPMgr.SyncCacheParm(url)
    print("peng:SyncCacheParm url  "..url)
    local str1 = string.split(url,"#")[2]
    local list = string.split(str1,"&")

    local token,uid,url = nil,nil,nil
    for k,v in pairs(list) do
        local array = string.split(v,"=")
        if array[1] == "access_token" then
            SixWaveJPMgr.access_token       = array[2]
        end
        if array[1] == "uid" then
            SixWaveJPMgr.access_uid         = array[2]
        end
        if array[1] == "ingameurl" then
            SixWaveJPMgr.access_ingameurl   = string.urldecode(array[2])
        end
    end
    WebSdkData.SetCache(SixWaveJPMgr.access_token,SixWaveJPMgr.access_uid,SixWaveJPMgr.access_ingameurl)
    print("PENG:SyncCacheParm"..SixWaveJPMgr.access_token.."  "..SixWaveJPMgr.access_uid.."  "..SixWaveJPMgr.access_ingameurl.." ")
end

function SixWaveJPMgr.CallBackResult()
    print("PENG:CallBackResult")
    local mark = ProductLine.UseSwMyCard == true and '","thirdparty":"ANDROID_MYCARD"}' or '","thirdparty":"JP"}'
    local info = '{"uid":"'..SixWaveJPMgr.access_uid..'","session":"'..SixWaveJPMgr.access_token..mark
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        WLog("access_id:"..SixWaveJPMgr.access_uid)
        SdkMgr.YmnCallBack('{"code":102,"msg":'..info..',"deviceId":"'..HwUtils.deviceId..'"}')
    else
        SdkMgr.YmnCallBack('{"code":102,"msg":'..info..',"deviceId":"'..HwUtils.deviceId..'"}')
    end
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLoginSuccess)
end

function SixWaveJPMgr.ShowLoginView()
    print("PENG:ShowLoginView:"..SixWaveJPMgr.GetUrl())
    local isAccecpt = RoleLocalData.GetValueForKey("isAccecpt")
    if not isAccecpt then
        PageMgr.OpenView("src.app.hwsdk.sixwavesJP.service.JPTermsServiceView")
        return
    end

    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkInit)

    Waiting.Show()
    wolf.NetHttp:GetInstance():HttpGet(SixWaveJPMgr.GetUrl(),nil,0,function (recv_data)
        Waiting.Hide()

        print("PENG:SixWaveJPMgr.ShowLoginView Response:")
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
            PageMgr.OpenView("src.app.hwsdk.sixwavesJP.account.SixWaveJPLogin", Common.Pack(recvdata.target))
            return
        end 

        --2.验证过的登录
        if recvdata.result == "verified" then
            if recvdata.action == "none" then
                print("PENG:Recv-2-1")
                MessageInfo.ShowMsgNormal(Utils.GetString("SdkLoginSuccess"))
                SixWaveJPMgr.CallBackResult()
            else
                print("PENG:Recv-2-2")
                PageMgr.OpenView("src.app.hwsdk.sixwavesJP.account.SixWaveJPLogin", Common.Pack(recvdata.target))
            end
            return
        end 

        --3.游客登录
        if recvdata.result == "guest" then
            SixWaveJPMgr.access_token     = recvdata.access_token
            SixWaveJPMgr.access_uid       = recvdata.uid
            SixWaveJPMgr.access_ingameurl = recvdata.ingameurl
            print("PENG:Recv-3-1")
            if SixWaveJPMgr.access_token == nil then
                print("PENG:Recv-3-2")
                PageMgr.OpenView("src.app.hwsdk.sixwavesJP.account.SixWaveJPLogin", Common.Pack(recvdata.target))
            else
                MessageInfo.ShowMsgNormal(Utils.GetString("SdkLoginSuccess"))
                SixWaveJPMgr.CallBackResult()
            end
            return
        end 
        MessageInfo.ShowMsgNormal(Utils.GetString("LoginGameFailure"))
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkLoginFailure)
    end,false)
end

function SixWaveJPMgr.BackToUrl( )
    SixWaveJPMgr.view:BackUrl()
end

function SixWaveJPMgr.GetUrl()
    local id = ""
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        HwUtils.GetVid()
        id = HwUtils.vid
        if id == nil or id == "nil" then
            id = HwUtils.udid
        end
        id = id
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        HwUtils.GetVid()
        id = HwUtils.vid
        if id == nil or id == "nil" then
            id = HwUtils.udid
        end
    end
    
    local parm = {}
    --语言
    parm.lang         = "ja-jp"
    --设备UID
    parm.u            = id
    --设备名称
    parm.d            = HwUtils.deviceName
    --设备系统版本
    parm.o            = HwUtils.deviceOsVersion
    --应用版本
    parm.v            = ConstantConfig.buildVersion
    --token
    parm.t            = SixWaveJPMgr.access_token
    --url
    parm.url          = "https://account-api.6waves.com/v1/threekingsjp/entrance?"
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

function SixWaveJPMgr.ShowAccoutManage()
    if SixWaveJPMgr.access_ingameurl ~= "" then
        PageMgr.OpenView("src.app.hwsdk.sixwavesJP.account.SixWaveJPLogin", Common.Pack(SixWaveJPMgr.access_ingameurl))
    else
        MessageInfo.ShowMsgNormal(Utils.GetString("T_COMM_10002"))
    end
end

function SixWaveJPMgr.ShowXSellPopUp()
   PageMgr.OpenView("src.app.UI.UIXSellView")
end