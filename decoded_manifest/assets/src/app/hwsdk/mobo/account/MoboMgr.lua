require "src.app.hwsdk.mobo.account.MoboSdkData"

MoboMgr = MoboMgr or {}
MoboMgr.REQ_URL = "https://account-api.6waves.com/v1/testapp2/entrance"

MoboMgr.funclist = {
    "showAdWall",
    "login",
    "loginout",
    "ShowPrivacyProtocol",
    "showBindingMoblePhoneView",
    "showOfficeSite",
    "efunShare",
    "efunTrace",
}

function MoboMgr.InitData()
    MoboMgr.access_token     = WebSdkData.cache.token
    MoboMgr.access_uid       = WebSdkData.cache.uid
    MoboMgr.access_ingameurl = WebSdkData.cache.ingameurl

    MoboMgr.parm             = ""
    MoboMgr.path             = ""
end

function MoboMgr.Init()
    WebSdkData.Init()
    MoboMgr.login_moudule = require "src.app.hwsdk.mobo.account.MoboLogin".new()
    MoboMgr.InitData()
end

function MoboMgr.Start()

end
--
function MoboMgr.Over()

end

function MoboMgr.Free()
    WebSdkData.Free()
end

function MoboMgr.ShowPrivacyProtocol( cb )
    HwSdkMgr.CallFunc("checkShowPrivacyProtocol",nil,cb)
end

function MoboMgr.ShowLoginView( )
    MoboMgr.login_moudule:Login()
end

function MoboMgr.SetLoginInfo( info )
    MoboMgr.force_loginout = true
    MoboSdkData.SetUserInfo(info)
    print("AAAAAAAAAAAAAAAAAAAAAAAAAAAA  "..HwUtils.deviceId)
    local info = '{"uid":"'..MoboSdkData.user_info.userid..'","session":"'..MoboSdkData.user_info.userid..'","platformToken":"'..MoboSdkData.user_info.token..'","thirdparty":"NVN"}'
    SdkMgr.YmnCallBack('{"code":102,"msg":'..info..',"deviceId":"'..HwUtils.CallGetMoFangDeveiceID()..'"}')
end

function MoboMgr.ChangeAccount(need_logout)
    HwSdkMgr.ClearWebViewCookie()
    MoboSdkData.ClearCache()
    print("PENG:CallLoginOut")
    if not need_logout then
        SdkMgr.YmnCallBack('{"code":115,"msg":"{}","deviceId":"'..HwUtils.CallGetMoFangDeveiceID()..'"}')
    else
        MoboMgr.login_moudule:LoginOut()
    end
end

function MoboMgr.IsCanInvoke(funcname)
    for k,func in pairs(MoboMgr.funclist) do
        if func == funcname then
            return true
        end
    end
    return false
end

function MoboMgr.GetPrice( id )
    return MoboSdkData.GetPrice(id)
end
