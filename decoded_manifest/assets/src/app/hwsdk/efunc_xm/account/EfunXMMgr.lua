require "src.app.hwsdk.efunc_xm.account.EfunXMSdkData"

EfunXMMgr = EfunXMMgr or {}
EfunXMMgr.REQ_URL = "https://account-api.6waves.com/v1/testapp2/entrance"

EfunXMMgr.funclist = {
    "showAdWall",
    "login",
    "loginout",
    "ShowPrivacyProtocol",
    "showBindingMoblePhoneView",
    "showOfficeSite",
    "efunShare",
    "efunTrace",
}

function EfunXMMgr.InitData()
    EfunXMMgr.access_token     = WebSdkData.cache.token
    EfunXMMgr.access_uid       = WebSdkData.cache.uid
    EfunXMMgr.access_ingameurl = WebSdkData.cache.ingameurl

    EfunXMMgr.parm             = ""
    EfunXMMgr.path             = ""
end

function EfunXMMgr.Init()
    WebSdkData.Init()
    EfunXMMgr.login_moudule = require "src.app.hwsdk.efunc_xm.account.EfunXMLogin".new()
    EfunXMMgr.InitData()
end

function EfunXMMgr.Start()

end

function EfunXMMgr.Over()

end

function EfunXMMgr.Free()
    WebSdkData.Free()
end

function EfunXMMgr.ShowPrivacyProtocol( cb )
    HwSdkMgr.CallFunc("checkShowPrivacyProtocol",nil,cb)
end

function EfunXMMgr.ShowLoginView( )
    local function _ShowOver( ... )
        if cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local function CloseBack()
                EfunXMMgr.login_moudule:Login()
            end
            SdkMgr.CallAddWall(true,CloseBack,true)
        else
            EfunXMMgr.login_moudule:Login()
        end
    end
    HwSdkMgr.ShowPermissionView(_ShowOver)
end

function EfunXMMgr.SetLoginInfo( info )
    print("SetLoginInfo")
    print(info)
    EfunXMSdkData.SetUserInfo(info)
    print("AAAAAAAAAAAAAAAAAAAAAAAAAAAA  "..HwUtils.deviceId)
    local info = '{"uid":"'..EfunXMSdkData.user_info.userid..'","session":"'..EfunXMSdkData.user_info.userid..'","thirdparty":"XM"}'
    SdkMgr.YmnCallBack('{"code":102,"msg":'..info..',"deviceId":"'..HwUtils.deviceId..'"}')
end

function EfunXMMgr.ChangeAccount( )
    HwSdkMgr.ClearWebViewCookie()
    EfunXMSdkData.ClearCache()
    local function BackToLoginScene( ... )
        SdkMgr.YmnCallBack('{"code":115,"msg":"{}","deviceId":"'..HwUtils.deviceId..'"}')
    end
    EfunXMMgr.login_moudule:LoginOut(BackToLoginScene)
    print("PENG:CallLoginOut")
    
end

function EfunXMMgr.IsCanInvoke(funcname)
    for k,func in pairs(EfunXMMgr.funclist) do
        if func == funcname then
            return true
        end
    end
    return false
end
