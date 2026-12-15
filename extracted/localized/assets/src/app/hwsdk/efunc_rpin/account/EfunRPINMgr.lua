require "src.app.hwsdk.efunc_rpin.account.EfunRPINSdkData"

EfunRPINMgr = EfunRPINMgr or {}
EfunRPINMgr.REQ_URL = "https://account-api.6waves.com/v1/testapp2/entrance"

EfunRPINMgr.funclist = {
    "showAdWall",
    "login",
    "loginout",
    "ShowPrivacyProtocol",
    "showBindingMoblePhoneView",
    "showOfficeSite",
    "efunShare",
    "efunTrace",
}

function EfunRPINMgr.InitData()
    EfunRPINMgr.access_token     = WebSdkData.cache.token
    EfunRPINMgr.access_uid       = WebSdkData.cache.uid
    EfunRPINMgr.access_ingameurl = WebSdkData.cache.ingameurl

    EfunRPINMgr.parm             = ""
    EfunRPINMgr.path             = ""
end

function EfunRPINMgr.Init()
    WebSdkData.Init()
    EfunRPINMgr.login_moudule = require "src.app.hwsdk.efunc_rpin.account.EfunRPINLogin".new()
    EfunRPINMgr.InitData()
end

function EfunRPINMgr.Start()

end

function EfunRPINMgr.Over()

end

function EfunRPINMgr.Free()
    WebSdkData.Free()
end

function EfunRPINMgr.ShowPrivacyProtocol( cb )
    HwSdkMgr.CallFunc("checkShowPrivacyProtocol",nil,cb)
end

function EfunRPINMgr.ShowLoginView( )
    local function _ShowOver( ... )
        if cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local function CloseBack()
                EfunRPINMgr.login_moudule:Login()
            end
            SdkMgr.CallAddWall(true,CloseBack,true)
        else
            EfunRPINMgr.login_moudule:Login()
        end
    end
    HwSdkMgr.ShowPermissionView(_ShowOver)
end

function EfunRPINMgr.SetLoginInfo( info )
    print("SetLoginInfo")
    print(info)
    EfunRPINSdkData.SetUserInfo(info)
    print("AAAAAAAAAAAAAAAAAAAAAAAAAAAA  "..HwUtils.deviceId)
    local info = '{"uid":"'..EfunRPINSdkData.user_info.userid..'","session":"'..EfunRPINSdkData.user_info.userid..'","thirdparty":"IDN"}'
    SdkMgr.YmnCallBack('{"code":102,"msg":'..info..',"deviceId":"'..HwUtils.deviceId..'"}')
end

function EfunRPINMgr.ChangeAccount( )
    HwSdkMgr.ClearWebViewCookie()
    EfunRPINSdkData.ClearCache()
    local function BackToLoginScene( ... )
        SdkMgr.YmnCallBack('{"code":115,"msg":"{}","deviceId":"'..HwUtils.deviceId..'"}')
    end
    EfunRPINMgr.login_moudule:LoginOut(BackToLoginScene)    
end

function EfunRPINMgr.IsCanInvoke(funcname)
    for k,func in pairs(EfunRPINMgr.funclist) do
        if func == funcname then
            return true
        end
    end
    return false
end
