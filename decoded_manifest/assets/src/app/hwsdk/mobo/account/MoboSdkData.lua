MoboSdkData = MoboSdkData or {}

MoboSdkData.localfile = "sdk.txt"

MoboSdkData.cache = 
{
    token           = "",   -- 会话
    uid             = "",   -- userid
    ingameurl       = "",   -- 账号管理url
}

MoboSdkData.VGPPriceList = {
    ["gold.ctxd.17000"] = "170 Vxu",
    ["gold.ctxd.42500"] = "425 Vxu",
    ["gold.ctxd.85000"] = "850 Vxu",
    ["gold.ctxd.170000"] = "1700 Vxu",
    ["gold.ctxd.425000"] = "4250 Vxu",
    ["gold.ctxd.850000"] = "8500 Vxu",
    ["gold.ctxd.1700000"] = "17000 Vxu",
    ["gold.ctxd.4250000"] = "42500 Vxu",
    ["gold.ctxd.8500000"] = "85000 Vxu",
    ["card.ctxd.85000"] = "850 Vxu",
    ["card.ctxd.170000"] = "1700 Vxu"
}

local function _AllocUserInfo( fill_data )
    local user_info = {
        token       = "",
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
    local file_name = wolf.Utility:GetUserSaveDirectory() .. MoboSdkData.localfile
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    --
    AppUser.DoSafeFunc(function()
        local f = loadstring(file_info)
        for key, value in pairs(f()) do
            MoboSdkData.cache[key] = value
        end
    end)

    if AppUser.GetLuaError() ~= nil then
        print("MoboSdkData: 出错 GetLuaError -- ClearCache")
        MoboSdkData.ClearCache()
    end
end

local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. MoboSdkData.localfile
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function MoboSdkData.Init()
    if _IsFirstInstall() == true then
        MoboSdkData.cache.token       = ""
        MoboSdkData.cache.uid         = ""
        MoboSdkData.cache.ingameurl   = ""
        MoboSdkData.SaveCache()
    else
        _LoadCache()
    end
    MoboSdkData.user_info = _AllocUserInfo()
end

function MoboSdkData.Free()
end

function MoboSdkData.SetUserInfo( info )
    MoboSdkData.user_info = _AllocUserInfo(info)
end

function MoboSdkData.SetCache(token,uid,url)
    MoboSdkData.cache.token       = token
    MoboSdkData.cache.uid         = uid
    MoboSdkData.cache.ingameurl   = url
    MoboSdkData.SaveCache()
end

function MoboSdkData.SaveCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. MoboSdkData.localfile
    local file_info = "local cache = {\n"

    for key, value in pairs(MoboSdkData.cache) do
        file_info = file_info .. key .. " = "
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end
    print(file_info)
    file_info = file_info .. "} return cache"
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

function MoboSdkData.ClearCache()
    print("MoboSdkData:ClearCache")
    MoboSdkData.cache.token       = ""
    MoboSdkData.cache.uid         = ""
    MoboSdkData.cache.ingameurl   = ""
    MoboSdkData.SaveCache()
    MoboSdkData.user_info = _AllocUserInfo()
end

function MoboSdkData.GetPrice( id )
    return MoboSdkData.VGPPriceList[id]
end
