EfunSdkData = EfunSdkData or {}

EfunSdkData.localfile = "sdk.txt"

EfunSdkData.cache = 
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
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunSdkData.localfile
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    --
    AppUser.DoSafeFunc(function()
        local f = loadstring(file_info)
        for key, value in pairs(f()) do
            EfunSdkData.cache[key] = value
        end
    end)

    if AppUser.GetLuaError() ~= nil then
        print("EfunSdkData: 出错 GetLuaError -- ClearCache")
        EfunSdkData.ClearCache()
    end
end

local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunSdkData.localfile
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function EfunSdkData.Init()
    if _IsFirstInstall() == true then
        EfunSdkData.cache.token       = ""
        EfunSdkData.cache.uid         = ""
        EfunSdkData.cache.ingameurl   = ""
        EfunSdkData.SaveCache()
    else
        _LoadCache()
    end
    EfunSdkData.user_info = _AllocUserInfo()
end

function EfunSdkData.Free()
end

function EfunSdkData.SetUserInfo( info )
    EfunSdkData.user_info = _AllocUserInfo(info)
end

function EfunSdkData.SetCache(token,uid,url)
    EfunSdkData.cache.token       = token
    EfunSdkData.cache.uid         = uid
    EfunSdkData.cache.ingameurl   = url
    EfunSdkData.SaveCache()
end

function EfunSdkData.SaveCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunSdkData.localfile
    local file_info = "local cache = {\n"

    for key, value in pairs(EfunSdkData.cache) do
        file_info = file_info .. key .. " = "
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end
    print(file_info)
    file_info = file_info .. "} return cache"
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

function EfunSdkData.ClearCache()
    print("EfunSdkData:ClearCache")
    EfunSdkData.cache.token       = ""
    EfunSdkData.cache.uid         = ""
    EfunSdkData.cache.ingameurl   = ""
    EfunSdkData.SaveCache()
    EfunSdkData.user_info = _AllocUserInfo()
end
