require "src.app.hwsdk.efunc.account.EfunSdkData"

EfunMgr = EfunMgr or {}
EfunMgr.REQ_URL = "https://account-api.6waves.com/v1/testapp2/entrance"

EfunMgr.funclist = {
    "showAdWall",
    "login",
    "loginout",
    "ShowPrivacyProtocol",
    "showBindingMoblePhoneView",
    "showOfficeSite",
    "efunShare",
    "efunTrace",
}

function EfunMgr.InitData()
    EfunMgr.access_token     = WebSdkData.cache.token
    EfunMgr.access_uid       = WebSdkData.cache.uid
    EfunMgr.access_ingameurl = WebSdkData.cache.ingameurl

    EfunMgr.parm             = ""
    EfunMgr.path             = ""
end

function EfunMgr.Init()
    WebSdkData.Init()
    EfunMgr.login_moudule = require "src.app.hwsdk.efunc.account.EfunLogin".new()
    EfunMgr.InitData()
end

function EfunMgr.Start()

end

function EfunMgr.Over()

end

function EfunMgr.Free()
    WebSdkData.Free()
end

function EfunMgr.ShowPrivacyProtocol( cb )
    HwSdkMgr.CallFunc("checkShowPrivacyProtocol",nil,cb)
end

function EfunMgr.ShowLoginView( )
    local function _ShowOver( ... )
        if cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local function CloseBack()
                EfunMgr.login_moudule:Login()
            end
            SdkMgr.CallAddWall(true,CloseBack)
        else
            EfunMgr.login_moudule:Login()
        end
    end
    HwSdkMgr.ShowPermissionView(_ShowOver)
end

function EfunMgr.SetLoginInfo( info )
    print("SetLoginInfo")
    print(info)
    EfunSdkData.SetUserInfo(info)
    EfunMgr.login_moudule:SetLoginState(true)
    print("AAAAAAAAAAAAAAAAAAAAAAAAAAAA  "..HwUtils.deviceId)
    local info = '{"uid":"'..EfunSdkData.user_info.userid..'","session":"'..EfunSdkData.user_info.userid..'","thirdparty":"efun"}'
    SdkMgr.YmnCallBack('{"code":102,"msg":'..info..',"deviceId":"'..HwUtils.CallGetMoFangDeveiceID()..'"}')
end

function EfunMgr.ChangeAccount( )
    HwSdkMgr.ClearWebViewCookie()
    EfunSdkData.ClearCache()
    EfunMgr.login_moudule:LoginOut()
    EfunMgr.login_moudule:SetLoginState(false)
    print("PENG:CallLoginOut")
    SdkMgr.YmnCallBack('{"code":115,"msg":"{}","deviceId":"'..HwUtils.CallGetMoFangDeveiceID()..'"}')
end

function EfunMgr.IsCanInvoke(funcname)
    for k,func in pairs(EfunMgr.funclist) do
        if func == funcname then
            return true
        end
    end
    return false
end
