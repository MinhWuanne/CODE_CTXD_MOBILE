EfunRPINSdkData = EfunRPINSdkData or {}

EfunRPINSdkData.localfile = "sdk.txt"

EfunRPINSdkData.cache = 
{
    token           = "",   -- 会话
    uid             = "",   -- userid
    ingameurl       = "",   -- 账号管理url
}


local function _AllocUserInfo( fill_data )
    local user_info = {
        sign        = "",
        timestamp   = "",
        loginType   = "",
        userid      = ""
    }

    if fill_data then
        for k,v in pairs(user_info) do
            v = fill_data[k]
            if v then
                user_info[k] = v
            end
        end
    end

    return user_info
end

local function _LoadCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunRPINSdkData.localfile
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    --
    AppUser.DoSafeFunc(function()
        local f = loadstring(file_info)
        for key, value in pairs(f()) do
            EfunRPINSdkData.cache[key] = value
        end
    end)

    if AppUser.GetLuaError() ~= nil then
        print("EfunRPINSdkData: 出错 GetLuaError -- ClearCache")
        EfunRPINSdkData.ClearCache()
    end
end

local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunRPINSdkData.localfile
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function EfunRPINSdkData.Init()
    if _IsFirstInstall() == true then
        EfunRPINSdkData.cache.token       = ""
        EfunRPINSdkData.cache.uid         = ""
        EfunRPINSdkData.cache.ingameurl   = ""
        EfunRPINSdkData.SaveCache()
    else
        _LoadCache()
    end
    EfunRPINSdkData.user_info = _AllocUserInfo()
end

function EfunRPINSdkData.Free()
end

function EfunRPINSdkData.SetUserInfo( info )
    EfunRPINSdkData.user_info = _AllocUserInfo(info)
end

function EfunRPINSdkData.SetCache(token,uid,url)
    EfunRPINSdkData.cache.token       = token
    EfunRPINSdkData.cache.uid         = uid
    EfunRPINSdkData.cache.ingameurl   = url
    EfunRPINSdkData.SaveCache()
end

function EfunRPINSdkData.SaveCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunRPINSdkData.localfile
    local file_info = "local cache = {\n"

    for key, value in pairs(EfunRPINSdkData.cache) do
        file_info = file_info .. key .. " = "
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end
    print(file_info)
    file_info = file_info .. "} return cache"
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

function EfunRPINSdkData.ClearCache()
    print("EfunRPINSdkData:ClearCache")
    EfunRPINSdkData.cache.token       = ""
    EfunRPINSdkData.cache.uid         = ""
    EfunRPINSdkData.cache.ingameurl   = ""
    EfunRPINSdkData.SaveCache()
    EfunRPINSdkData.user_info = _AllocUserInfo()
end
