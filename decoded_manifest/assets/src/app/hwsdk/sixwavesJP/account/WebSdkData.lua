WebSdkData = WebSdkData or {}

WebSdkData.localfile = "sdk.txt"

WebSdkData.cache = 
{
    token           = "",   -- 会话
    uid             = "",   -- userid
    ingameurl       = "",   -- 账号管理url
}

local function _LoadCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. WebSdkData.localfile
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    --
    AppUser.DoSafeFunc(function()
        local f = loadstring(file_info)
        for key, value in pairs(f()) do
            WebSdkData.cache[key] = value
        end
    end)

    if AppUser.GetLuaError() ~= nil then
        print("WebSdkData: 出错 GetLuaError -- ClearCache")
        WebSdkData.ClearCache()
    end
end

local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. WebSdkData.localfile
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function WebSdkData.Init()
    if _IsFirstInstall() == true then
        WebSdkData.cache.token       = ""
        WebSdkData.cache.uid         = ""
        WebSdkData.cache.ingameurl   = ""
        WebSdkData.SaveCache()
    else
        _LoadCache()
    end
end

function WebSdkData.Free()
end

function WebSdkData.SetCache(token,uid,url)
    WebSdkData.cache.token       = token
    WebSdkData.cache.uid         = uid
    WebSdkData.cache.ingameurl   = url
    WebSdkData.SaveCache()
end

function WebSdkData.SaveCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. WebSdkData.localfile
    local file_info = "local cache = {\n"

    for key, value in pairs(WebSdkData.cache) do
        file_info = file_info .. key .. " = "
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end
    print(file_info)
    file_info = file_info .. "} return cache"
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

function WebSdkData.ClearCache()
    print("WebSdkData:ClearCache")
    WebSdkData.cache.token       = ""
    WebSdkData.cache.uid         = ""
    WebSdkData.cache.ingameurl   = ""
    WebSdkData.SaveCache()
end
