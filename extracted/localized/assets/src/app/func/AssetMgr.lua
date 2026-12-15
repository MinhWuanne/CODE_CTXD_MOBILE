-- 更新的管理, 采用方案:和服务器对比拉取文件列表,然后生成差异文件列表, 根据差异文件列表下载文件并实时报告进度
AssetMgr = {}

AssetMgr.IS_FORCE                       = false  -- 是否强制执行
AssetMgr.IN_PROGRESS                    = false  -- 是否在更新流程中
AssetMgr.RECONNECT_TIMES                = 0      -- 网络不好重新连接的次数
AssetMgr.RECONNECT_TIMES_LIMIT          = 3      -- 网络不好重新连接上限
AssetMgr.DOWNLOAD_PERCENT               = 0      -- 当前下载进度（25%，50%，75%，100%）

AssetMgr.TYPE                           = 0      -- 更新类型(0，热更；1，基础包更新；2，语言包更新)
AssetMgr.IS_ALPHA                       = 0      -- 是否是灰度更新

-- 处理进程
AssetMgr.Event =
{
    Event_Begin                     = 0,
    --Event_Check_Md5                 = 1,
    --Event_Download_Version_XML      = 2,
    Event_Get_Download_Files        = 3,
    Event_Wait_User_Choose          = 4,
    Event_Download_Zip_Files        = 5,
    Event_Unzip_Files               = 6,
    Event_Finish                    = 7,
}

-- 进度条显示的信息
AssetMgr.Des =
{
    Des_Event_Begin                  = 100,
    --Des_Event_Check_Md5              = 101,
    --Des_Event_Download_Version_XML   = 102,
    Des_Event_Get_Download_Files     = 103,
    Des_Event_Wait_User_Choose       = 104,
    Des_Event_Download_Zip_Files     = 105,
    Des_Event_Unzip_Files            = 106,
    Des_Event_Finish                 = 107,

    Des_Update_Download_Size         = 121,
    Des_Update_Download_Progress     = 122,
    Des_Update_Unzip_Progress        = 123,
    Des_Update_Version               = 124,
}

-- 错误类型
AssetMgr.Error =
{
    Error_Version_Too_Old           = 0,    -- 版本过旧，需要整包更新
    Error_Network                   = 1,    -- 网络错误
    --Error_Local_File_Less           = 2,    -- 本地文件缺失
    --Error_Local_File_Broken         = 3,    -- 本地文件损坏
    Error_Unzip_File                = 4,    -- 解压文件失败
    Error_No_Wifi                   = 5,    -- 非Wifi连接，下载确认
    Error_SDK_Init_Fail             = 6,    -- 基础SDK初始化失败
    --Error_MD5_File_Broken           = 7,    -- MD5文件错误
    Error_Version_Was_Old           = 8,    -- 版本比较旧，可以更新整包
    Error_Notice_Download           = 9,    -- 获取更新后，提示玩家下载
}

function AssetMgr.Init()
    
end

function AssetMgr.Start(scene)
    --
    AssetMgr.Ctor()
    AssetMgr._SetScene(scene)

    if false == ConstantConfig.openHotUpdate then
        AssetMgr.EnterFinish()
    else
        if AssetMgr.mScene ~= nil then
            AssetMgr.mScene:EnableUpdate(true)
        end
        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
        AssetMgr.IN_PROGRESS = true
    end
end

function AssetMgr.Free()
    -- do nothing.
end

function AssetMgr.Ctor()
    AssetMgr._Print("AssetMgr.Ctor()")
    AssetMgr.MgrStep         = AssetMgr.Event.Event_Begin
    AssetMgr.mScene          = nil
    AssetMgr.mUpdateFileList = {}
    AssetMgr.mForceDownload  = false
    AssetMgr.mWaitReconnect  = false
    AssetMgr.mInDownload     = false

    -- 需要下载的文件
    AssetMgr.mDownloadFiles = {}
    AssetMgr.mCurrentSize   = 0
    AssetMgr.mTotalSize     = 0
    AssetMgr.mCurFilePath   = ""
    AssetMgr.mCurFileName   = ""
    AssetMgr.mCurFileSize   = 0
    AssetMgr.mDownloadSize  = 0
    -- 需要解压的文件
    AssetMgr.mUnzipFiles    = {}

    --
    require "src.app.common.config.GameConfig"
end

function AssetMgr.Over()
    AssetMgr._Print("AssetMgr.Over()")
    AssetMgr.MgrStep         = nil
    AssetMgr.mScene          = nil
    AssetMgr.mUpdateFileList = nil
    AssetMgr.mForceDownload  = false
    AssetMgr.mWaitReconnect  = false
    AssetMgr.mInDownload     = nil
    AssetMgr.DOWNLOAD_PERCENT = 0

    --
    AssetMgr.mDownloadFiles = nil
    AssetMgr.mCurrentSize   = nil
    AssetMgr.mTotalSize     = nil
    AssetMgr.mCurFilePath   = nil
    AssetMgr.mCurFileName   = nil
    AssetMgr.mCurFileSize   = nil
    AssetMgr.mDownloadSize  = nil
    --
    AssetMgr.mUnzipFiles    = nil
end

function AssetMgr.Update(_delta)
    if AssetMgr.mWaitReconnect then
        -- do nothing.
    else
        if     AssetMgr.MgrStep == AssetMgr.Event.Event_Begin then
            if     ClientLocalData.UserInfo.download_zip == "0" then
                -- 下载基础包
                AssetMgr.TYPE     = 1
                AssetMgr.IS_ALPHA = 0
                AssetMgr.FilePath = wolf.Utility:GetUserSaveDirectory()
                --
                AssetMgr._DoGetZipInfo()
            elseif ClientLocalData.UserInfo.download_zip == "0" and false then
                -- 下载语言包
                AssetMgr.TYPE         = 2
                if ClientLocalData.UserInfo.alpha_updated == "1" then
                    AssetMgr.IS_ALPHA = 1
                    AssetMgr.FilePath = wolf.Utility:GetUserSaveDirectory() .. "Alpha/"
                else
                    AssetMgr.IS_ALPHA = 0
                    AssetMgr.FilePath = wolf.Utility:GetUserSaveDirectory()
                end
                --
                AssetMgr._DoGetLanguageInfo()
            else
                -- 下载更新包
                AssetMgr.TYPE         = 0
                if ClientLocalData.UserInfo.alpha_updated == "1" then
                    AssetMgr.IS_ALPHA = 1
                    AssetMgr.FilePath = wolf.Utility:GetUserSaveDirectory() .. "Alpha/"
                else
                    AssetMgr.IS_ALPHA = 0
                    AssetMgr.FilePath = wolf.Utility:GetUserSaveDirectory()
                end
                --
                AssetMgr._DoGetUpdateVersionInfo()
            end
        elseif AssetMgr.MgrStep == AssetMgr.Event.Event_Get_Download_Files then
            
            if AssetMgr.CheckDownLoaderFunc("ThreadGetMd5OfFile") then
                AssetMgr._DoDownloadFilesNewThread()
            else
                AssetMgr._DoDownloadFiles()
            end
        elseif AssetMgr.MgrStep == AssetMgr.Event.Event_Wait_User_Choose then
            -- waitting.
        elseif AssetMgr.MgrStep == AssetMgr.Event.Event_Download_Zip_Files then
            if AssetMgr.CheckDownLoaderFunc("ThreadGetMd5OfFile") then
                AssetMgr._DoUnzipFilesNewThread()
            else
                AssetMgr._DoUnzipFiles()
            end
        elseif AssetMgr.MgrStep == AssetMgr.Event.Event_Unzip_Files then
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.UnzipFilesFinish)
            AssetMgr._DoFinishUpdate()
        elseif AssetMgr.MgrStep == AssetMgr.Event.Event_Finish then
            if     AssetMgr.TYPE == 1 then
                -- 下载基础包
                if ClientLocalData.UserInfo.download_zip == "0" then
                    AssetMgr._Print("Something was wrong!")
                    ClientLocalData.UserInfo.download_zip = "1"
                    ClientLocalData.SaveUserInfo()
                end
                --
                AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
            elseif AssetMgr.TYPE == 2 then
                -- 下载语言包
                if ClientLocalData.UserInfo.download_zip == "0" then
                    ClientLocalData.UserInfo.download_zip = "1"
                    ClientLocalData.SaveUserInfo()
                end
                --
                AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
            else
                -- 下载更新包
                AssetMgr.EnterFinish()
            end
        else
            -- error!
        end
    end
end

function AssetMgr.EnterFinish()
    if AssetMgr.mScene ~= nil then
        AssetMgr.mScene:EnableUpdate(false)
        AssetMgr.mScene:HotUpdateFinish()
    end
    AssetMgr.IN_PROGRESS = false

    -- 兼容老版的解压
    if LoginFileServer.UpdateVersionInfo ~= nil then
        for idx = 1, #LoginFileServer.UpdateVersionInfo.versionInfoList do
            local info = LoginFileServer.UpdateVersionInfo.versionInfoList[idx]
            if info.isAlpha == AssetMgr.IS_ALPHA then
                local old_zip = string.gsub(AssetMgr.FilePath .. info.packageName, ".zip", "_old.zip")
                if cc.FileUtils:getInstance():isFileExist(old_zip) == true then
                    if HighWolfVer("1.0.21") == false then

                        if AssetMgr.CheckDownLoaderFunc("ThreadGetMd5OfFile") then
                            local function UnZipCompleted( oldFileList )
                                if #oldFileList ~= 0 and AssetMgr.mScene ~= nil then
                                    AssetMgr.mScene:HotUpdateResource(oldFileList[1])
                                end
                                -- 删除zip文件
                                cc.FileUtils:getInstance():removeFile(old_zip)
                            end
                            -- 解压文件
                            wolf.Downloader:ThreadUnzipFileToAndOverWrite(old_zip, AssetMgr.FilePath,UnZipCompleted)
                        else
                            -- 解压文件
                            local oldFileList = wolf.Downloader:UnzipFileToAndOverWrite(old_zip, AssetMgr.FilePath)
                            if #oldFileList ~= 0 and AssetMgr.mScene ~= nil then
                                AssetMgr.mScene:HotUpdateResource(oldFileList[1])
                            end
                            -- 删除zip文件
                            cc.FileUtils:getInstance():removeFile(old_zip)
                        end
                    end
                end
            end
        end
    end
end

function AssetMgr.ChooseReconnect()
    AssetMgr.mWaitReconnect = false
end

function AssetMgr.ChooseDownload()
    AssetMgr.mForceDownload = true

    -- 埋点
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BeginUpdate)
    AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Get_Download_Files)
end

function AssetMgr._SetScene(scene)
    AssetMgr.mScene = scene
end

function AssetMgr._NoticeMgrStep(code)
    if code == AssetMgr.Event.Event_Finish and AssetMgr.MgrStep == AssetMgr.Event.Event_Begin then
        AssetMgr._NoticeDescription(109)
    else
        AssetMgr._NoticeDescription(code + 100)
    end

    AssetMgr.MgrStep = code
end

function AssetMgr._ShowWaiting(show)
    if AssetMgr.mScene ~= nil then
        AssetMgr.mScene:onUpdateWaiting(show)
    end
end

function AssetMgr._NoticeError(code, arg1, arg2)
    if AssetMgr.mScene ~= nil then
        AssetMgr.mScene:onShowNoticeBox(code, arg1, arg2)
    end
end

function AssetMgr._NoticeDescription(code, arg1, arg2, arg3)
    if AssetMgr.mScene ~= nil then
        AssetMgr.mScene:onUpdateDescription(code, arg1, arg2, arg3)
    end
end

-- 获取版本更新信息
function AssetMgr._DoGetUpdateVersionInfo()
    local function Recv(evt_data)
        AssetMgr.mInDownload = false
        AssetMgr._ShowWaiting(false)
        --
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data and UserDefine.MsgRecvOK == recv_data.state then
            local update_info = recv_data.data
            -- 排序
            local function comp(t1, t2)
                return (ClientLocalData.CompareVersion(t1.version, t2.version) == -1)
            end
            table.sort(update_info.versionInfoList, comp)
            AssetMgr._Print(update_info)
            -- 保存协议内容
            LoginFileServer.UpdateVersionInfo = update_info
            --
            if #string.split(update_info.minVersion, ".") == 4 and ClientLocalData.CompareVersion(update_info.minVersion, ClientLocalData.UserInfo.current_version) == 1 then
                -- 需要整包更新
                AssetMgr._NoticeError(AssetMgr.Error.Error_Version_Too_Old, update_info.updateUrl)
                if AssetMgr.mScene ~= nil then
                    AssetMgr.mScene:EnableUpdate(false)
                end
                AssetMgr.IN_PROGRESS = false
            elseif #string.split(update_info.updateVersion, ".") == 4 and ClientLocalData.CompareVersion(update_info.updateVersion, ConstantConfig.buildVersion) == 1 
                and ClientLocalData.UserInfo.show_update ~= "1" then
                -- 提示更新整包
                AssetMgr.mWaitReconnect = true
                AssetMgr._NoticeError(AssetMgr.Error.Error_Version_Was_Old, update_info.updateUrl)
            else
                -- 生成一个热更新列表
                AssetMgr.mDownloadFiles = {}
                AssetMgr.mUnzipFiles = {}

                for idx = 1, #update_info.versionInfoList do
                    local info = update_info.versionInfoList[idx]
                    if info.isAlpha == AssetMgr.IS_ALPHA then
                        if info.isAlpha == 1 then
                            if ClientLocalData.CompareVersion(info.version, ClientLocalData.UserInfo.alpha_version) == 1 then
                                -- 判断本地是否已下载
                                if AssetMgr._GetFileMD5(AssetMgr.FilePath .. info.packageName) ~= info.md5 then
                                    table.insert(AssetMgr.mDownloadFiles, info)
                                end

                                table.insert(AssetMgr.mUnzipFiles, info)
                            end
                        else
                            if ClientLocalData.CompareVersion(info.version, ClientLocalData.UserInfo.current_version) == 1 then
                                -- 判断本地是否已下载
                                if AssetMgr._GetFileMD5(AssetMgr.FilePath .. info.packageName) ~= info.md5 then
                                    table.insert(AssetMgr.mDownloadFiles, info)
                                end

                                table.insert(AssetMgr.mUnzipFiles, info)
                            end
                        end
                    end
                end
                AssetMgr._Print(string.format("AssetMgr: need download file is %d", #AssetMgr.mDownloadFiles))
                AssetMgr._Print(string.format("AssetMgr: need unzip file is %d", #AssetMgr.mUnzipFiles))
                
                if #AssetMgr.mDownloadFiles == 0 and #AssetMgr.mUnzipFiles == 0 then
                    -- 没有需要更新的内容
                    AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Finish)
                    -- 埋点
                    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.NoNeedUpdate)
                else
                    local totalSize = 0
                    for i=1, #AssetMgr.mDownloadFiles do
                        totalSize = totalSize + tonumber(AssetMgr.mDownloadFiles[i].size)
                    end
                    AssetMgr.mCurrentSize = 0
                    AssetMgr.mCurFileSize = 0
                    AssetMgr.mTotalSize = totalSize

                    if     ProductLine.efunRPIN == true then
                        -- 提示下载内容
                        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Wait_User_Choose)
                        AssetMgr._NoticeError(AssetMgr.Error.Error_Notice_Download, totalSize, update_info.versionInfoList[#update_info.versionInfoList].version)
                    elseif totalSize > (5000 * 1024) and Network.GetNetState() == 2 and AssetMgr.mForceDownload == false then
                        -- 判断网络状况，去下载游戏
                        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Wait_User_Choose)
                        AssetMgr._NoticeError(AssetMgr.Error.Error_No_Wifi, totalSize)
                    else
                        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Get_Download_Files)
                        -- 埋点
                        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BeginUpdate)
                    end
                end
            end
        else
            if AssetMgr.RECONNECT_TIMES < AssetMgr.RECONNECT_TIMES_LIMIT then
                AssetMgr.RECONNECT_TIMES = AssetMgr.RECONNECT_TIMES + 1
            else
                AssetMgr.RECONNECT_TIMES = 0
                AssetMgr._ShowWaiting(false)
                AssetMgr._NoticeError(AssetMgr.Error.Error_Network)
                AssetMgr.mWaitReconnect = true
            end
        end
    end

    if AssetMgr.mInDownload == true then
        -- do nothing.
    else
        AssetMgr.mInDownload = true
        AssetMgr._ShowWaiting(true)

        local net_msg = {}
        net_msg["productId"] = ConstantConfig.buildChannel
        net_msg["productLineId"] = LoginFileServer.product_id
        net_msg["tagId"] = SdkMgr.GetWhiteCode()
        net_msg["channelId"] = SdkMgr.CallGetChannelId()
        net_msg["wolfVer"] = wolf.Utility:WolfVer()
        Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "game@getVersionInfo", net_msg, Recv)
        -- 埋点
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.CheckUpdate)
    end
end

-- 获取Zip包信息
function AssetMgr._DoGetZipInfo()
    local function Recv(evt_data)
        AssetMgr.mInDownload = false
        AssetMgr._ShowWaiting(false)
        --
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data and UserDefine.MsgRecvOK == recv_data.state then
            local update_info = recv_data.data
            -- 排序
            local function comp(t1, t2)
                return (ClientLocalData.CompareVersion(t1.version, t2.version) == -1)
            end
            table.sort(update_info.textureCdnInfoList, comp)
            AssetMgr._Print(update_info)
            -- 保存协议内容
            LoginFileServer.UpdateVersionInfo = update_info
            --
            if #string.split(update_info.minVersion, ".") == 4 and ClientLocalData.CompareVersion(update_info.minVersion, ClientLocalData.UserInfo.current_version) == 1 then
                -- 需要整包更新
                AssetMgr._NoticeError(AssetMgr.Error.Error_Version_Too_Old, update_info.updateUrl)
                if AssetMgr.mScene ~= nil then
                    AssetMgr.mScene:EnableUpdate(false)
                end
                AssetMgr.IN_PROGRESS = false
            elseif #string.split(update_info.updateVersion, ".") == 4 and ClientLocalData.CompareVersion(update_info.updateVersion, ConstantConfig.buildVersion) == 1 
                and ClientLocalData.UserInfo.show_update ~= "1" then
                -- 提示更新整包
                AssetMgr.mWaitReconnect = true
                AssetMgr._NoticeError(AssetMgr.Error.Error_Version_Was_Old, update_info.updateUrl)
            else
                -- 生成一个更新列表
                AssetMgr.mDownloadFiles = {}
                AssetMgr.mUnzipFiles = {}

                for idx = 1, #update_info.textureCdnInfoList do
                    local info = update_info.textureCdnInfoList[idx]
                    if ClientLocalData.CompareVersion(info.version, ConstantConfig.buildVersion) == 0 then
                        -- 判断本地是否已下载
                        if AssetMgr._GetFileMD5(AssetMgr.FilePath .. info.packageName) ~= info.md5 then
                            table.insert(AssetMgr.mDownloadFiles, info)
                        end

                        table.insert(AssetMgr.mUnzipFiles, info)
                        break
                    end
                end
                AssetMgr._Print(string.format("AssetMgr: need download file is %d", #AssetMgr.mDownloadFiles))
                AssetMgr._Print(string.format("AssetMgr: need unzip file is %d", #AssetMgr.mUnzipFiles))
                
                if #AssetMgr.mDownloadFiles == 0 and #AssetMgr.mUnzipFiles == 0 then
                    -- 没有需要更新的内容
                    ClientLocalData.UserInfo.download_zip = "1"
                    ClientLocalData.SaveUserInfo()
                    --
                    AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Finish)
                else
                    local totalSize = 0
                    for i=1, #AssetMgr.mDownloadFiles do
                        totalSize = totalSize + tonumber(AssetMgr.mDownloadFiles[i].size)
                    end
                    AssetMgr.mCurrentSize = 0
                    AssetMgr.mCurFileSize = 0
                    AssetMgr.mTotalSize = totalSize

                    -- 判断网络状况，去下载游戏
                    if totalSize > (10000 * 1024) and Network.GetNetState() == 2 and AssetMgr.mForceDownload == false then
                        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Wait_User_Choose)
                        AssetMgr._NoticeError(AssetMgr.Error.Error_No_Wifi, totalSize)
                    else
                        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Get_Download_Files)
                        -- 埋点
                        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BeginUpdate)
                    end
                end
            end
        else
            if AssetMgr.RECONNECT_TIMES < AssetMgr.RECONNECT_TIMES_LIMIT then
                AssetMgr.RECONNECT_TIMES = AssetMgr.RECONNECT_TIMES + 1
            else
                AssetMgr.RECONNECT_TIMES = 0
                AssetMgr._ShowWaiting(false)
                AssetMgr._NoticeError(AssetMgr.Error.Error_Network)
                AssetMgr.mWaitReconnect = true
            end
        end
    end

    if AssetMgr.mInDownload == true then
        -- do nothing.
    else
        AssetMgr.mInDownload = true
        AssetMgr._ShowWaiting(true)

        local net_msg = {}
        net_msg["productId"] = ConstantConfig.buildChannel
        net_msg["version"]   = ConstantConfig.buildVersion
        net_msg["channelId"] = SdkMgr.CallGetChannelId()
        net_msg["wolfVer"] = wolf.Utility:WolfVer()
        Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "game@getTextureCdnInfo", net_msg, Recv)
        -- 埋点
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.CheckUpdate)
    end
end

-- 获取语言包信息
function AssetMgr._DoGetLanguageInfo()
    local function Recv(evt_data)
        AssetMgr.mInDownload = false
        AssetMgr._ShowWaiting(false)
        --
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data and UserDefine.MsgRecvOK == recv_data.state then
            local update_info = recv_data.data
            -- 排序
            local function comp(t1, t2)
                return (ClientLocalData.CompareVersion(t1.version, t2.version) == -1)
            end
            table.sort(update_info.languageCdnInfoList, comp)
            AssetMgr._Print(update_info)
            -- 保存协议内容
            LoginFileServer.UpdateVersionInfo = update_info
            --
            if #string.split(update_info.minVersion, ".") == 4 and ClientLocalData.CompareVersion(update_info.minVersion, ClientLocalData.UserInfo.current_version) == 1 then
                -- 需要整包更新
                AssetMgr._NoticeError(AssetMgr.Error.Error_Version_Too_Old)
                if AssetMgr.mScene ~= nil then
                    AssetMgr.mScene:EnableUpdate(false)
                end
                AssetMgr.IN_PROGRESS = false
            elseif #string.split(update_info.updateVersion, ".") == 4 and ClientLocalData.CompareVersion(update_info.updateVersion, ConstantConfig.buildVersion) == 1 
                and ClientLocalData.UserInfo.show_update ~= "1" then
                -- 提示更新整包
                AssetMgr.mWaitReconnect = true
                AssetMgr._NoticeError(AssetMgr.Error.Error_Version_Was_Old, update_info.updateUrl)
            else
                -- 生成一个热更新列表
                AssetMgr.mDownloadFiles = {}
                AssetMgr.mUnzipFiles = {}

                for idx = 1, #update_info.languageCdnInfoList do
                    local info = update_info.languageCdnInfoList[idx]
                    if info.isAlpha == AssetMgr.IS_ALPHA then
                        if info.isAlpha == 1 then
                            if ClientLocalData.CompareVersion(info.version, ClientLocalData.UserInfo.alpha_version) == 1 then
                                -- 判断本地是否已下载
                                if AssetMgr._GetFileMD5(AssetMgr.FilePath .. info.packageName) ~= info.md5 then
                                    table.insert(AssetMgr.mDownloadFiles, info)
                                end

                                table.insert(AssetMgr.mUnzipFiles, info)
                            end
                        else
                            if ClientLocalData.CompareVersion(info.version, ClientLocalData.UserInfo.current_version) == 1 then
                                -- 判断本地是否已下载
                                if AssetMgr._GetFileMD5(AssetMgr.FilePath .. info.packageName) ~= info.md5 then
                                    table.insert(AssetMgr.mDownloadFiles, info)
                                end

                                table.insert(AssetMgr.mUnzipFiles, info)
                            end
                        end
                    end
                end
                AssetMgr._Print(string.format("AssetMgr: need download file is %d", #AssetMgr.mDownloadFiles))
                AssetMgr._Print(string.format("AssetMgr: need unzip file is %d", #AssetMgr.mUnzipFiles))

                if #AssetMgr.mDownloadFiles == 0 and #AssetMgr.mUnzipFiles == 0 then
                    -- 没有需要更新的内容
                    AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Finish)
                    -- 埋点
                    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.NoNeedUpdate)
                else
                    local totalSize = 0
                    for i=1, #AssetMgr.mDownloadFiles do
                        totalSize = totalSize + tonumber(AssetMgr.mDownloadFiles[i].size)
                    end
                    AssetMgr.mCurrentSize = 0
                    AssetMgr.mCurFileSize = 0
                    AssetMgr.mTotalSize = totalSize

                    -- 判断网络状况，去下载游戏
                    if totalSize > (10000 * 1024) and Network.GetNetState() == 2 and AssetMgr.mForceDownload == false then
                        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Wait_User_Choose)
                        AssetMgr._NoticeError(AssetMgr.Error.Error_No_Wifi, totalSize)
                    else
                        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Get_Download_Files)
                        -- 埋点
                        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BeginUpdate)
                    end
                end
            end
        else
            if AssetMgr.RECONNECT_TIMES < AssetMgr.RECONNECT_TIMES_LIMIT then
                AssetMgr.RECONNECT_TIMES = AssetMgr.RECONNECT_TIMES + 1
            else
                AssetMgr.RECONNECT_TIMES = 0
                AssetMgr._ShowWaiting(false)
                AssetMgr._NoticeError(AssetMgr.Error.Error_Network)
                AssetMgr.mWaitReconnect = true
            end
        end
    end

    if AssetMgr.mInDownload == true then
        -- do nothing.
    else
        AssetMgr.mInDownload = true
        AssetMgr._ShowWaiting(true)

        local net_msg = {}
        net_msg["productId"] = ConstantConfig.buildChannel
        net_msg["version"]   = ConstantConfig.buildVersion
        net_msg["region"]    = ClientLocalData.UserInfo.language
        net_msg["channelId"] = SdkMgr.CallGetChannelId()
        net_msg["wolfVer"] = wolf.Utility:WolfVer()
        Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "game@getLanguageCdnInfo", net_msg, Recv)
        -- 埋点
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.CheckUpdate)
    end
end

-- 下载文件(同步)
function AssetMgr._DoDownloadFiles()
    if AssetMgr.mInDownload then
        -- 获取本地下载文件大小
        local size = 0
        local file = io.open(AssetMgr.mCurFilePath..".temp", "rb")
        if file then
            size = assert(file:seek("end"))
            file:close()
        end

        AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Download_Progress, size, AssetMgr.mCurFileSize, AssetMgr.mCurFileName)
    else
        local download_file = nil

        -- 获得需要下载的文件
        for key, value in pairs(AssetMgr.mDownloadFiles) do
            if AssetMgr._GetFileMD5(AssetMgr.FilePath .. value.packageName) ~= value.md5 then
                download_file = value
                break
            end
        end

        if download_file ~= nil then
            AssetMgr.mInDownload = true

            AssetMgr.mCurFileName = download_file.packageName
            AssetMgr.mCurFilePath = AssetMgr.FilePath .. download_file.packageName
            AssetMgr.mCurFileSize = tonumber(download_file.size)

            -- 执行下载更新文件
            local function _DownloadComplete(code)
                AssetMgr.mInDownload = false
                if     code == -1 then
                    TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboDownError,false,"net-work-error")
                    -- 网络异常
                elseif code == -2 then
                    -- 文件存储与读写错误
                    TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboDownError,false,"file-read-write-error")
                end
            end

            local remote_file_path = LoginFileServer.UpdateVersionInfo.url .. "/" .. ConstantConfig.buildChannel .. "/" .. download_file.packageName
            AssetMgr._Print(string.format("AssetMgr._DoDownloadFiles() ,download file: %s to %s", remote_file_path, AssetMgr.mCurFilePath))
            if AssetMgr.mCurFileSize > (20 * 1024 * 1024) and ProductLine.useMobo ~= true then
                wolf.Downloader:ThreadReadUrlToFile(remote_file_path, AssetMgr.mCurFilePath, _DownloadComplete, true)
            else
                wolf.Downloader:ThreadReadUrlToFile(remote_file_path, AssetMgr.mCurFilePath, _DownloadComplete)
            end

            AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Download_Size, AssetMgr.mTotalSize,AssetMgr.mCurFileSize)
            AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Download_Progress, 0, AssetMgr.mCurFileSize)
        else
            -- 下载完成
            AssetMgr._Print("AssetMgr._DoDownloadFiles() ,download complete!")
            AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Download_Progress, AssetMgr.mCurFileSize, AssetMgr.mCurFileSize)

            AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Download_Zip_Files)
        end
    end
end

-- 下载文件(异步)
function AssetMgr._DoDownloadFilesNewThread()
    if AssetMgr.mInDownload then
        -- 获取本地下载文件大小
        local size = 0
        local file = io.open(AssetMgr.mCurFilePath..".temp", "rb")
        if file then
            size = assert(file:seek("end"))
            file:close()
        end

        if size >= AssetMgr.mDownloadSize then
            if size > AssetMgr.mCurFileSize then size = AssetMgr.mCurFileSize end
            AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Download_Progress, AssetMgr.mCurrentSize + size, AssetMgr.mTotalSize, AssetMgr.mCurFileName)
            AssetMgr.mDownloadSize = size
            local percent = math.floor((AssetMgr.mCurrentSize + size)/AssetMgr.mTotalSize*100)
            if 25 == percent and AssetMgr.DOWNLOAD_PERCENT < 25  then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.HotUpdatePercent25)
                AssetMgr.DOWNLOAD_PERCENT = 25
            end
            if 50 == percent and AssetMgr.DOWNLOAD_PERCENT < 50 then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.HotUpdatePercent50)
                AssetMgr.DOWNLOAD_PERCENT = 50
            end
            if 75 == percent and AssetMgr.DOWNLOAD_PERCENT < 75 then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.HotUpdatePercent75)
                AssetMgr.DOWNLOAD_PERCENT = 75
            end
            if 100 < percent and AssetMgr.DOWNLOAD_PERCENT == 75 then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.HotUpdatePercentErr)
                AssetMgr.DOWNLOAD_PERCENT = 101
            end

            if 100 == percent then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.HotUpdatePercent100)
            end
        end
    else
        local download_file = nil

        -- 获得需要下载的文件
        for key, value in pairs(AssetMgr.mDownloadFiles) do
            if not value.loaded and AssetMgr._GetFileMD5(AssetMgr.FilePath .. value.packageName) ~= value.md5 then
                download_file = value
                break
            end
        end

        if download_file ~= nil then
            AssetMgr.mInDownload = true
            download_file.loaded = true
            AssetMgr.mCurFileName = download_file.version
            AssetMgr.mCurFilePath = AssetMgr.FilePath .. download_file.packageName
            AssetMgr.mCurFileSize = tonumber(download_file.size)
            AssetMgr.mCurFileMD5  = download_file.md5
            AssetMgr.mDownloadSize = 0

            local function _Checked( md5 )
                if md5 == AssetMgr.mCurFileMD5 then
                    AssetMgr.mCurrentSize = AssetMgr.mCurrentSize + AssetMgr.mCurFileSize
                    table.removebyvalue(AssetMgr.mDownloadFiles, download_file, true)
                end
                AssetMgr.mInDownload = false
            end

            -- 执行下载更新文件
            local function _DownloadComplete(code)
                --
                if code == 0 then
                    AssetMgr._GetFileMD5OnNewThread( AssetMgr.mCurFilePath,_Checked )
                elseif     code == -1 then
                    TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboDownError,false,"net-work-error")
                    AssetMgr.mInDownload = false
                    -- 网络异常
                elseif code == -2 then
                    -- 文件存储与读写错误
                    TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboDownError,false,"file-read-write-error")
                    AssetMgr.mInDownload = false
                end
            end

            local remote_file_path = LoginFileServer.UpdateVersionInfo.url .. "/" .. ConstantConfig.buildChannel .. "/" .. download_file.packageName
            AssetMgr._Print(string.format("AssetMgr._DoDownloadFiles() ,download file: %s to %s", remote_file_path, AssetMgr.mCurFilePath))
            if AssetMgr.mCurFileSize > (20 * 1024 * 1024) and ProductLine.useMobo ~= true then
                wolf.Downloader:ThreadReadUrlToFile(remote_file_path, AssetMgr.mCurFilePath, _DownloadComplete, true)
            else
                wolf.Downloader:ThreadReadUrlToFile(remote_file_path, AssetMgr.mCurFilePath, _DownloadComplete)
            end

            AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Download_Size, AssetMgr.mTotalSize, AssetMgr.mCurrentSize)
            AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Download_Progress, AssetMgr.mCurrentSize, AssetMgr.mTotalSize, AssetMgr.mCurFileName)
        else
            -- 下载完成
            AssetMgr._Print("AssetMgr._DoDownloadFiles() ,download complete!")
            AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Download_Progress, AssetMgr.mCurrentSize + AssetMgr.mCurFileSize, AssetMgr.mTotalSize, AssetMgr.mCurFileName)

            AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Download_Zip_Files)
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.UnzipFilesStart)
        end
    end
end

function AssetMgr._DoNextUnZipFiles( )
    -- print("AssetMgr._DoNextUnZipFiles")
    if not AssetMgr.compareIdx or AssetMgr.compareIdx < 1 then
        -- 解压失败
        AssetMgr._NoticeError(AssetMgr.Error.Error_Unzip_File)
        AssetMgr.isDoingUnZip = false
        return
    end

    if AssetMgr.compareIdx > #AssetMgr.mUnzipFilesKeys then
        AssetMgr.compareIdx = nil
        AssetMgr.mUnzipFilesKeys = {}
        --解压完成
        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Unzip_Files)
        AssetMgr.isDoingUnZip = false
        return
    end


    local key = AssetMgr.mUnzipFilesKeys[AssetMgr.compareIdx]
    AssetMgr._UnzipNewAndOldFiles(key,true)
end

function AssetMgr._UnzipNewAndOldFiles( key,isnew )
    -- print("AssetMgr._UnzipNewAndOldFiles")
    -- print(key)
    -- print(tostring(isnew))
    local value = AssetMgr.mUnzipFiles[key]
    local file = AssetMgr.FilePath .. value.packageName
    if isnew then
        local function UnZipCompleted( fileList )
            -- print("UnZipCompleted")
            -- print(fileList)
            AssetMgr._UnZipOnFileOk(key,isnew,fileList)
        end
        wolf.Downloader:ThreadUnzipFileToAndOverWrite(file, AssetMgr.FilePath,UnZipCompleted)
    else
        -- 兼容老版的解压
        local old_zip = string.gsub(file, ".zip", "_old.zip")
        local isFileExist = cc.FileUtils:getInstance():isFileExist(old_zip)
        local function UnZipCompleted( fileList )
            -- print("UnZipCompleted")
            -- print(fileList)
            AssetMgr._UnZipOnFileOk(key,false,fileList)
            if isFileExist then
                -- 删除zip文件
                cc.FileUtils:getInstance():removeFile(old_zip)
            end
        end

        if isFileExist == true then
            if HighWolfVer("1.0.21") == false then
                wolf.Downloader:ThreadUnzipFileToAndOverWrite(old_zip, AssetMgr.FilePath,UnZipCompleted)
            else
                UnZipCompleted({})
            end
        else
            UnZipCompleted({})
        end

    end
end

function AssetMgr._UnZipOnFileOk( key,isnew,fileList )
    if isnew then 
        AssetMgr.compareFiles[1] = fileList
        AssetMgr._UnzipNewAndOldFiles(key,false)
    else
        if HighWolfVer("1.0.21") == false then 
            if 0 == #fileList then
                -- 解压失败 或者 空文件
                AssetMgr._Print("old zip file is empty!")
            end
        end
        AssetMgr.compareFiles[2] = fileList
        AssetMgr._Compare(AssetMgr.compareFiles[1],AssetMgr.compareFiles[2])
    end

end

function AssetMgr._Compare( newFiles,oldFiles )
    -- print("_Compare------")
    if 0 ~= #newFiles then
        print(newFiles)
        local key = AssetMgr.mUnzipFilesKeys[AssetMgr.compareIdx]
        local value = AssetMgr.mUnzipFiles[key]
        local file = AssetMgr.FilePath .. value.packageName
        AssetMgr._Print("Unzip file (" .. file.. ") to "..#newFiles.." files!")
        -- 解压成功
        AssetMgr._ConcatTable(AssetMgr.mUpdateFileList, newFiles)

        -- 更新版本号
        if     AssetMgr.TYPE == 1 then
            -- 下载基础包
            ClientLocalData.UserInfo.download_zip = "1"
            ClientLocalData.SaveUserInfo()
        elseif AssetMgr.TYPE == 2 then
            -- 下载语言包
            ClientLocalData.UserInfo.language_version = value.version
            ClientLocalData.SaveUserInfo()
        else
            -- 下载更新包
            if AssetMgr.IS_ALPHA == 1 then
                ClientLocalData.UserInfo.alpha_version = value.version
            else
                ClientLocalData.UserInfo.current_version = value.version
            end
            ClientLocalData.SaveUserInfo()
            AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Version)
        end

        -- 删除zip文件
        cc.FileUtils:getInstance():removeFile(file)
        AssetMgr.compareIdx = AssetMgr.compareIdx + 1
    else
        
        AssetMgr.compareIdx = -1
        return
    end
    AssetMgr._DoNextUnZipFiles()
end


function AssetMgr._BegainCheckUnZipMd5( idx )
    if not idx or idx == 0 then
        return
    end

    --校验异常
    if idx < 0 then
        AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
        AssetMgr.isDoingUnZip = false
        return
    end

    --校验完成,开始解压
    if idx > #AssetMgr.mUnzipFilesKeys then
        AssetMgr.compareIdx = 1
        AssetMgr._DoNextUnZipFiles()
        return
    end

    local key = AssetMgr.mUnzipFilesKeys[idx]
    local value = AssetMgr.mUnzipFiles[key]
    local file_name = AssetMgr.FilePath .. value.packageName
    AssetMgr._DoCheckUnZipMd5( file_name,idx )
end

function AssetMgr._DoCheckUnZipMd5( file_name,idx )

    local function Md5Completed( md5 )
        print("Md5Completed")
        print(md5)
        AssetMgr._Checked(md5,idx)
    end

    AssetMgr._GetFileMD5OnNewThread(file_name,Md5Completed)
end

function AssetMgr._Checked( md5,idx )
    local key = AssetMgr.mUnzipFilesKeys[idx]
    local value = AssetMgr.mUnzipFiles[key]
    if md5 ~= value.md5 then
        idx = -1
    else
        idx = idx + 1
    end
    AssetMgr._BegainCheckUnZipMd5( idx )
end

-- 解压文件(同步)
function AssetMgr._DoUnzipFiles()
    AssetMgr._Print("AssetMgr._DoUnzipFiles()")

    -- 校验各ZIP文件
    for key, value in pairs(AssetMgr.mUnzipFiles) do
        if AssetMgr._GetFileMD5(AssetMgr.FilePath .. value.packageName) ~= value.md5 then
            AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
            return
        end
    end

    -- 解压
    for key, value in pairs(AssetMgr.mUnzipFiles) do
        local file = AssetMgr.FilePath .. value.packageName
        local temFileList = wolf.Downloader:UnzipFileToAndOverWrite(file, AssetMgr.FilePath)

        -- 兼容老版的解压
        local old_zip = string.gsub(file, ".zip", "_old.zip")
        if cc.FileUtils:getInstance():isFileExist(old_zip) == true then
            if HighWolfVer("1.0.21") == false then
                local oldFileList = wolf.Downloader:UnzipFileToAndOverWrite(old_zip, AssetMgr.FilePath)
                if 0 == #oldFileList then
                    -- 解压失败 或者 空文件
                    AssetMgr._Print("old zip file is empty!")
                end
            end
            -- 删除zip文件
            cc.FileUtils:getInstance():removeFile(old_zip)
        end

        if 0 ~= #temFileList then
            AssetMgr._Print("Unzip file (" .. file.. ") to "..#temFileList.." files!")
            -- 解压成功
            AssetMgr._ConcatTable(AssetMgr.mUpdateFileList, temFileList)

            -- 更新版本号
            if     AssetMgr.TYPE == 1 then
                -- 下载基础包
                ClientLocalData.UserInfo.download_zip = "1"
                ClientLocalData.SaveUserInfo()
            elseif AssetMgr.TYPE == 2 then
                -- 下载语言包
                ClientLocalData.UserInfo.language_version = value.version
                ClientLocalData.SaveUserInfo()
            else
                -- 下载更新包
                if AssetMgr.IS_ALPHA == 1 then
                    ClientLocalData.UserInfo.alpha_version = value.version
                else
                    ClientLocalData.UserInfo.current_version = value.version
                end
                ClientLocalData.SaveUserInfo()
                AssetMgr._NoticeDescription(AssetMgr.Des.Des_Update_Version)
            end

            -- 删除zip文件
            cc.FileUtils:getInstance():removeFile(file)
        else
            -- 解压失败
            AssetMgr._NoticeError(AssetMgr.Error.Error_Unzip_File)
            return
        end
    end

    AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Unzip_Files)
end


-- 解压文件(异步)
function AssetMgr._DoUnzipFilesNewThread()
    if AssetMgr.isDoingUnZip then
        return
    end
    AssetMgr._Print("AssetMgr._DoUnzipFiles()")
    AssetMgr.isDoingUnZip = true
    -- -- 校验各ZIP文件
    -- for key, value in pairs(AssetMgr.mUnzipFiles) do
    --     if AssetMgr._GetFileMD5(AssetMgr.FilePath .. value.packageName) ~= value.md5 then
    --         AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
    --         return
    --     end
    -- end
    
    AssetMgr.mUnzipFilesKeys = {}
    AssetMgr.compareFiles = {}
    local index = 1
    for k,v in pairs(AssetMgr.mUnzipFiles) do
        AssetMgr.mUnzipFilesKeys[index] = k
        index = index + 1
    end
    AssetMgr._BegainCheckUnZipMd5(1)
end


-- 处理更新完成
function AssetMgr._DoFinishUpdate()
    AssetMgr._Print("AssetMgr._DoFinishUpdate()")

    -- 记录需要热更新的lua模块
    local tempFileList = {}
    -- 去重
    for index, fileName in ipairs(AssetMgr.mUpdateFileList) do
        tempFileList[fileName] = true
    end
    AssetMgr.mUpdateFileList = {}
    for index, value in pairs(tempFileList) do
        table.insert(AssetMgr.mUpdateFileList, index)
    end
    AssetMgr._Print("all need update file is " .. #AssetMgr.mUpdateFileList)

    for index, file in ipairs(AssetMgr.mUpdateFileList) do
        if nil ~= string.find(file, ".lua") then
            if AssetMgr.mScene ~= nil then
                AssetMgr.mScene:HotUpdateModule(file)
            end
        else
            if AssetMgr.mScene ~= nil then
                AssetMgr.mScene:HotUpdateResource(file)
            end
        end
    end

    AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Finish)
    -- 埋点
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.HotUpdateComplete)
end

-- 工具函数，连接俩个数组 把数组t2的值放到t1的后边
function AssetMgr._ConcatTable(t1, t2)
    for index, v in ipairs(t2) do
        table.insert(t1, v)
    end
end

-- 工具函数，获取本地文件的MD5值
function AssetMgr._GetFileMD5(path)
    local md5 = ""

    if cc.FileUtils:getInstance():isFileExist(path) then
        md5 = wolf.Downloader:GetMd5OfFile(path)
    end

    return md5
end

function AssetMgr._GetFileMD5OnNewThread( path,cb )
    if cc.FileUtils:getInstance():isFileExist(path) then
        wolf.Downloader:ThreadGetMd5OfFile(path,cb)
    else
        cb()
    end
end

-- 根据是否是debug来打印log
function AssetMgr._Print(text)
    --if ConstantConfig.isDebug then
        print(text)
    --end
end

function AssetMgr.CheckDownLoaderFunc( func_name )
    return wolf.Downloader[func_name] ~= nil
end

