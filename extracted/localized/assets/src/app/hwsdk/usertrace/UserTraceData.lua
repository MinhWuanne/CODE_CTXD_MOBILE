UserTraceData = UserTraceData or {}

UserTraceData.localfile = "trace.txt"

UserTraceData.cache = 
{
    [1230] = "0",  --    首次進入「活動」
    [1240] = "0",  --    首次挑戰「逆轉三國」關卡
    [1250] = "0",  --    首次挑戰「皇城爭霸」關卡
    [1260] = "0",  --    首次挑戰「兵器塚」關卡
    [1100] = "0",  --    使用技能
}

local function _LoadCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. UserTraceData.localfile
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    --
    AppUser.DoSafeFunc(function()
        local f = loadstring(file_info)
        for key, value in pairs(f()) do
            UserTraceData.cache[key] = value
        end
    end)
    
    if AppUser.GetLuaError() ~= nil then
        print("trace: 出错 GetLuaError -- ClearCache")
        UserTraceData.ClearCache()
    end
end

local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. UserTraceData.localfile
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function UserTraceData.Init()
    if _IsFirstInstall() == true then
        for k,v in pairs(UserTraceData.cache) do
            UserTraceData.cache[k] = "0"
        end
        UserTraceData.SaveCache()
    else
        _LoadCache()
    end
end

function UserTraceData.Free()
end

function UserTraceData.SetGone(step)
    local user_sign = PlayerData.uniqueId.."_"
    step = user_sign .. step
    print("trace:step:"..step)
   if UserTraceData.cache[step] == "0" then
        UserTraceData.cache[step] = "1"
   end
   UserTraceData.SaveCache()
end

function UserTraceData.GetGone(step)
    local user_sign = PlayerData.uniqueId.."_"
    step = user_sign .. step
   if UserTraceData.cache[step] then
        return UserTraceData.cache[step]
   end
   return "0"
end


function UserTraceData.SaveCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. UserTraceData.localfile
    local file_info = "local cache = {\n"

    for key, value in pairs(UserTraceData.cache) do
        file_info = file_info .. "["..key .."] =" 
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end
    print(file_info)
    file_info = file_info .. "} return cache"
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
    print("trace:UserTraceData cache"..Tab2String(UserTraceData.cache)) 
end

function UserTraceData.ClearCache()
    print("UserTraceData:ClearCache")
    for k,v in pairs(UserTraceData.cache) do
        UserTraceData.cache[k] = "0"
    end
    UserTraceData.SaveCache()
end
