EfunXMSdkData = EfunXMSdkData or {}

EfunXMSdkData.localfile = "sdk.txt"

EfunXMSdkData.cache = 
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
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunXMSdkData.localfile
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    --
    AppUser.DoSafeFunc(function()
        local f = loadstring(file_info)
        for key, value in pairs(f()) do
            EfunXMSdkData.cache[key] = value
        end
    end)

    if AppUser.GetLuaError() ~= nil then
        print("EfunXMSdkData: 出错 GetLuaError -- ClearCache")
        EfunXMSdkData.ClearCache()
    end
end

local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunXMSdkData.localfile
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function EfunXMSdkData.Init()
    if _IsFirstInstall() == true then
        EfunXMSdkData.cache.token       = ""
        EfunXMSdkData.cache.uid         = ""
        EfunXMSdkData.cache.ingameurl   = ""
        EfunXMSdkData.SaveCache()
    else
        _LoadCache()
    end
    EfunXMSdkData.user_info = _AllocUserInfo()
end

function EfunXMSdkData.Free()
end

function EfunXMSdkData.SetUserInfo( info )
    EfunXMSdkData.user_info = _AllocUserInfo(info)
end

function EfunXMSdkData.SetCache(token,uid,url)
    EfunXMSdkData.cache.token       = token
    EfunXMSdkData.cache.uid         = uid
    EfunXMSdkData.cache.ingameurl   = url
    EfunXMSdkData.SaveCache()
end

function EfunXMSdkData.SaveCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. EfunXMSdkData.localfile
    local file_info = "local cache = {\n"

    for key, value in pairs(EfunXMSdkData.cache) do
        file_info = file_info .. key .. " = "
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end
    print(file_info)
    file_info = file_info .. "} return cache"
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

function EfunXMSdkData.ClearCache()
    print("EfunXMSdkData:ClearCache")
    EfunXMSdkData.cache.token       = ""
    EfunXMSdkData.cache.uid         = ""
    EfunXMSdkData.cache.ingameurl   = ""
    EfunXMSdkData.SaveCache()
    EfunXMSdkData.user_info = _AllocUserInfo()
end
