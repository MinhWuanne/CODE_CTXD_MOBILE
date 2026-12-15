ClientLocalData = ClientLocalData or {}

-- 本地文件名
ClientLocalData.data_file = "data.txt"
-- 是否是新帐号
ClientLocalData.new_account = false

ClientLocalData.UserInfo = 
{
    user_name       = "",   -- 用户名
    password        = "",   -- 密码
    web_logged_in   = "0",  -- 已通过Web账号密码登录
    debug           = "0",  -- 是否开启C++中特殊状态
    show_update     = "0",  -- 是否能显示非强制更新

    build_version   = "0.0.0.0",   -- 安装包时候的版本号
    current_version = "0.0.0.0",   -- 当前版本号

    alpha_updated   = "0",         -- 是否更新至灰度版本
    alpha_version   = "0.0.0.0",   -- 测试区服的版本号

    language         = "0",        -- 当前语言ID
    language_version = "0.0.0.0",  -- 当前语言ID的版本号

    download_zip    = "1",         -- 是否下载完基础包
}

---------------------------------------------------------------

-- 加载用户信息
local function _LoadUserInfo()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. ClientLocalData.data_file
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    --
    local f = loadstring(file_info)
    for key, value in pairs(f()) do
        ClientLocalData.UserInfo[key] = value
    end
end

-- 判断是否是首次安装该游戏
local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. ClientLocalData.data_file
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

-- 判断是否是重新安装该游戏
local function _IsReInstall()
    if _IsFirstInstall() then
        return true
    else
        _LoadUserInfo()
        if ClientLocalData.UserInfo.build_version ~= ConstantConfig.buildVersion then
            return true
        end
    end
    return false
end

---------------------------------------------------------------

function ClientLocalData.Init()
    local enable = true
    ClientLocalData.new_account = true
    --
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(args)
            if string.len(args) > 0 and args ~= "null" then
                ConstantConfig.buildChannel = args
            end
        end
        local lluaj = require "src.cocos.cocos2d.luaj"
        lluaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getManifestValue", { "build_channel", func }, "(Ljava/lang/String;I)V")
    end

    if ConstantConfig.buildChannel == "551"
    or ConstantConfig.buildChannel == "552" then
        ProductLine.UseBT = true
    end

    --
    if _IsFirstInstall() then
        -- 本地没有文件先创建一个文件出来
        ClientLocalData.UserInfo.build_version   = ConstantConfig.buildVersion
        ClientLocalData.UserInfo.current_version = ConstantConfig.buildVersion
        ClientLocalData.UserInfo.alpha_version   = ConstantConfig.buildVersion
        ClientLocalData.UserInfo.alpha_updated   = "0"
        ClientLocalData.UserInfo.user_name       = tostring(wolf.Random:GetInstance():Rand(10000000))
        ClientLocalData.UserInfo.password        = "123456"
        --
        if ConstantConfig.isMinPack == true then
            if ProductLine.UseMainland == false then
                ClientLocalData.UserInfo.download_zip = "0"
            else
                if     ConstantConfig.buildChannel == "701" then
                    -- 国内安卓40M投放
                    ClientLocalData.UserInfo.download_zip = "0"
                elseif ConstantConfig.buildChannel == "703" then
                    -- 国内苹果40M投放
                    ClientLocalData.UserInfo.download_zip = "0"
                elseif ConstantConfig.buildChannel == "602" then
                    -- 国内苹果40M投放
                    ClientLocalData.UserInfo.download_zip = "0"
                end
            end
        end
        --
        ClientLocalData.SaveUserInfo()
    elseif _IsReInstall() then
        -- 删除缓存目录内已解压出来的文件
        local path = wolf.Utility:GetUserSaveDirectory()
        cc.FileUtils:getInstance():removeDirectory(path .. "Alpha/")
        cc.FileUtils:getInstance():removeDirectory(path .. "Data/")
        cc.FileUtils:getInstance():removeDirectory(path .. "md5/")
        cc.FileUtils:getInstance():removeDirectory(path .. "src/")
        -- 删除热更新配置文件
        local file_name = wolf.Utility:GetUserSaveDirectory() .. "md5.txt"
        if cc.FileUtils:getInstance():isFileExist(file_name) then
            cc.FileUtils:getInstance():removeFile(file_name)
        end
        file_name = wolf.Utility:GetUserSaveDirectory() .. "updateversion.xml_remote"
        if cc.FileUtils:getInstance():isFileExist(file_name) then
            cc.FileUtils:getInstance():removeFile(file_name)
        end
        -- 重新保存配置信息
        ClientLocalData.UserInfo.build_version   = ConstantConfig.buildVersion
        ClientLocalData.UserInfo.current_version = ConstantConfig.buildVersion
        ClientLocalData.UserInfo.alpha_version   = ConstantConfig.buildVersion
        ClientLocalData.UserInfo.alpha_updated   = "0"
        --
        if ConstantConfig.isMinPack == true then
            if ProductLine.UseMainland == false then
                ClientLocalData.UserInfo.download_zip = "0"
            else
                if     ConstantConfig.buildChannel == "701" then
                    -- 国内安卓40M投放
                    ClientLocalData.UserInfo.download_zip = "0"
                elseif ConstantConfig.buildChannel == "703" then
                    -- 国内苹果40M投放
                    ClientLocalData.UserInfo.download_zip = "0"
                elseif ConstantConfig.buildChannel == "602" then
                    -- 国内苹果40M投放
                    ClientLocalData.UserInfo.download_zip = "0"
                end
            end
        end
        --
        ClientLocalData.SaveUserInfo()
        -- Continue booting cleanly on Axmol (wolf.Utility:RestartLua is a no-op)
        enable = true
    else
        ClientLocalData.new_account = false
        _LoadUserInfo()
    end

    if enable == true then
        return ClientLocalData.CheckSearchPath()
    else
        return false
    end
end

function ClientLocalData.Free()
    --
end

--比较版本号信息
function ClientLocalData.CompareVersion(current, target)
    local result = 0

    if current ~= target then
        local temCur = string.split(current, ".")
        local temTar = string.split(target, ".")
        for idx = 1, 4 do
            local left  = temCur[idx] or "0"
            left  = tonumber(left) or 0
            local right = temTar[idx] or "0"
            right = tonumber(right) or 0
            --
            if left ~= right then
                if left > right then
                    result = 1
                    break
                else
                    result = -1
                end
                break
            end
        end
    end

    return result
end

--检查灰度版本
function ClientLocalData.CheckSearchPath()
    local has_alpha = false
    --
    local pre_paths = cc.FileUtils:getInstance():getSearchPaths()
    local root_path = ""
    for idx = 1, #pre_paths do
        if     string.find(pre_paths[idx], "Alpha/") ~= nil then
            has_alpha = true
        else
            if pre_paths[idx] ~= wolf.Utility:GetUserSaveDirectory() then
                root_path = pre_paths[idx]
            end
        end
    end
    --
    if ClientLocalData.UserInfo.language ~= nil and HighWolfVer("1.0.13") then
        wolf.FontMgr:GetInstance():SetCurFont(tonumber(ClientLocalData.UserInfo.language))
        wolf.TranslateMgr:GetInstance():SetCurTranslate(tonumber(ClientLocalData.UserInfo.language))
        AudioMgr.SetCurPath(tonumber(ClientLocalData.UserInfo.language))
    end
    --
    local enable = true
    if ClientLocalData.UserInfo.alpha_updated == "1" then
        if has_alpha == false then
            local cur_paths = {}
            table.insert(cur_paths, wolf.Utility:GetUserSaveDirectory() .. "Alpha/")
            table.insert(cur_paths, root_path)
            table.insert(cur_paths, wolf.Utility:GetUserSaveDirectory())
            cc.FileUtils:getInstance():setSearchPaths(cur_paths)

            AppSystem.RestartLua()
            enable = false
        end
    else
        if has_alpha == true then
            local cur_paths = {}
            table.insert(cur_paths, wolf.Utility:GetUserSaveDirectory())
            table.insert(cur_paths, root_path)
            cc.FileUtils:getInstance():setSearchPaths(cur_paths)

            AppSystem.RestartLua()
            enable = false
        end
    end

    return enable
end

--获取前端版本号
function ClientLocalData.ClientVersion()
    if ClientLocalData.UserInfo.alpha_updated == "1" then
        return ClientLocalData.UserInfo.alpha_version
    else
        return ClientLocalData.UserInfo.current_version
    end
end

-- 保存用户信息
function ClientLocalData.SaveUserInfo()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. ClientLocalData.data_file
    local file_info = "local UserInfo = {\n"

    for key, value in pairs(ClientLocalData.UserInfo) do
        print(key)
        print(value)
        file_info = file_info .. key .. " = "
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end

    print("ClientLocalData.SaveUserInfo: ")
    print(file_info)

    file_info = file_info .. "} return UserInfo"

    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

-- 清除用户信息
function ClientLocalData.ClearUserInfo()
    ClientLocalData.UserInfo.user_name = tostring(wolf.Random:GetInstance():Rand(10000000))
    ClientLocalData.UserInfo.password  = "123456"
    ClientLocalData.SaveUserInfo()
    --
    ClientLocalData.new_account = true
end
