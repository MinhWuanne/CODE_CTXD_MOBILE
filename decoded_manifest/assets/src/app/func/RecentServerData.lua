RecentServerData = RecentServerData or {}

-- 本地文件名
RecentServerData.data_file = "rData.txt"

RecentServerData.ServerInfo = 
{
    isNew = false,      -- 是否新服
    serverTcpPort = 0,  -- 端口
    serverState = 0,    -- 状态
    serverId = 0,       -- ID
    serverName = "",    -- 名字
    serverHost = "",    -- IP
    record = 0,         -- 下次显示
}

function RecentServerData.Init()
    print("RecentServerData.Init - " .. tostring(RecentServerData.IsFirstInstall()))
    if not RecentServerData.IsFirstInstall() then
        RecentServerData.LoadServerInfo()
    end
end

function RecentServerData.Free()    
end

-- 判断是否是首次安装该游戏
function RecentServerData.IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. RecentServerData.data_file

    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function RecentServerData.InitServerInfo(sData)
    print("RecentServerData.InitServerInfo -- ")
    RecentServerData.ServerInfo.isNew = tostring(sData.isNew and 1 or 0)
    RecentServerData.ServerInfo.serverTcpPort = tostring(sData.serverTcpPort)
    RecentServerData.ServerInfo.serverState = tostring(sData.serverState)
    RecentServerData.ServerInfo.serverId = tostring(sData.serverId)
    RecentServerData.ServerInfo.serverName = tostring(sData.serverName)
    RecentServerData.ServerInfo.serverHost = tostring(sData.serverHost)
    RecentServerData.ServerInfo.record = tostring(0)
    RecentServerData.SaveServerInfo()
end

-- 加载用户信息
function RecentServerData.LoadServerInfo()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. RecentServerData.data_file
    local userInfo = cc.FileUtils:getInstance():getStringFromFile(file_name)
    
    local f = loadstring(userInfo)
    print(f)
    for key, value in pairs(f()) do
        if key == "isNew" then
            RecentServerData.ServerInfo[key] = (tonumber(value) == 1) and true or false
        elseif key == "serverHost" or key == "serverName" then
            RecentServerData.ServerInfo[key] = value
        else
            RecentServerData.ServerInfo[key] = tonumber(value)
        end
    end
end

-- 保存用户信息
function RecentServerData.SaveServerInfo()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. RecentServerData.data_file
    local file_info = "local ServerInfo = {\n"
    
    for key, value in pairs(RecentServerData.ServerInfo) do
        file_info = file_info .. key .. " = "
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end
        
    print("RecentServerData.SaveServerInfo()")
    print(file_info)

    file_info = file_info .. "} return ServerInfo"

    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

function RecentServerData.GetServerInfo()
    local info = {}
    info.isNew = RecentServerData.ServerInfo.isNew == 1 and true or false
    info.serverTcpPort = tonumber(RecentServerData.ServerInfo.serverTcpPort)
    info.serverState = tonumber(RecentServerData.ServerInfo.serverState)
    info.serverId = tonumber(RecentServerData.ServerInfo.serverId)
    info.serverName = RecentServerData.ServerInfo.serverName
    info.serverHost = RecentServerData.ServerInfo.serverHost
    print("------------- RecentServerData.GetServerInfo -------------")
    print(info)
    print("----------------------------------------------------------")
    return info
end