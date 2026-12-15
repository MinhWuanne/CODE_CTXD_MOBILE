ZipPackageMgr = tableEx("ZipPackageMgr", ZipPackageMgr)

function ZipPackageMgr.Init()
    ZipPackageMgr.EnableDownload     = false  -- 是否开始下载
    ZipPackageMgr.DownloadURL        = ""     -- 下载链接
    -- 
    ZipPackageMgr.mInDownload        = false  -- 是否正在下载
    ZipPackageMgr.mInUnZipFile       = false  -- 是否正在解压
    ZipPackageMgr.mDownloadFiles     = nil    -- 下载文件列表
    ZipPackageMgr.mCurFileName       = nil    -- 当前正在下载的文件名
    ZipPackageMgr.mCurFilePath       = nil    -- 下载文件的存储路径
    ZipPackageMgr.mCurFileSize       = 0      -- 当前正在下载文件的大小
    ZipPackageMgr.mDownloadSize      = 0      -- 当前正在下载文件的已下载大小
    ZipPackageMgr.mDownloadTotalSize = 0      -- 需要下载文件的总大小
    ZipPackageMgr.mCurFileMD5        = nil    -- 当前下载文件的md5值
    --
    ZipPackageMgr.ViewListener       = nil   -- 更新进度回调
    --
    ZipPackageMgr.FilePath           = wolf.Utility:GetUserSaveDirectory()
    --
    if ConstantConfig.isMinPack == true then
        if ProductLine.UseSilenceDownload == false then
            if ConstantConfig.buildChannel == "511" or ConstantConfig.buildChannel == "411" then
                if (RecentServerData.ServerInfo.serverId ~= "590001" or RecentServerData.ServerInfo.serverId ~= "490001") and ClientLocalData.UserInfo["download_package"] ~= "1" then
                    MainUI.AddActivetyQue(6)
                end
            end
        end
    end
end

function ZipPackageMgr.Free()
    ZipPackageMgr.EnableDownload     = false
    ZipPackageMgr.DownloadURL        = ""   
    -- 
    ZipPackageMgr.mInDownload        = false
    ZipPackageMgr.mInUnZipFile       = false
    ZipPackageMgr.mDownloadFiles     = nil
    ZipPackageMgr.mCurFileName       = nil
    ZipPackageMgr.mCurFilePath       = nil
    ZipPackageMgr.mCurFileSize       = 0
    ZipPackageMgr.mDownloadSize      = 0
    ZipPackageMgr.mDownloadTotalSize = 0    
    --
    ZipPackageMgr.ViewListener       = nil  
    --
    ZipPackageMgr.FilePath           = nil
    --
    MainUI.RemoveActivety(6)
    AppUser.RemoveUpdate("ZipPackageMgr")
end

function ZipPackageMgr.Start(callback)
    ZipPackageMgr.ViewListener = callback

    -- 初始化下载地址
    local version_strs    = string.split(ConstantConfig.buildVersion, ".")
    local version_package = version_strs[1] .. "." .. version_strs[2] .. "." .. version_strs[3]

    if ConstantConfig.buildChannel == "511" then
        ZipPackageMgr.DownloadURL = "https://qqsgyn-download.vsplay.com/data" .. "/" .. ConstantConfig.buildChannel .. "/" .. version_package .. "/"
    elseif ConstantConfig.buildChannel == "411" then
        ZipPackageMgr.DownloadURL = "cdn-32.vgplay.vn" .. "/" .. ConstantConfig.buildChannel .. "/" .. version_package .. "/"
    end
    --
    ZipPackageMgr._DoGetZipInfo()
end

function ZipPackageMgr.Over()
    ZipPackageMgr.ViewListener = nil
end

function ZipPackageMgr.StartDownload()
    ZipPackageMgr.EnableDownload = true
    --
    AppUser.AddUpdate("ZipPackageMgr", ZipPackageMgr.Update)
end

function ZipPackageMgr.CheckShow()
    if ConstantConfig.isMinPack == true then
        if ProductLine.UseSilenceDownload == false then
            if ConstantConfig.buildChannel == "511" or ConstantConfig.buildChannel == "411" then
                if (RecentServerData.ServerInfo.serverId ~= "590001" or RecentServerData.ServerInfo.serverId ~= "490001") and ClientLocalData.UserInfo["download_package"] ~= "1" then
                    if ValueModify.GetValue(ValueModify.type.player_lv) >= 8 then
                        -- if RoleLocalData.GetValueForKey("ZipPackageView") ~= true then
                        if not PageMgr.IsViewOpened("ZipPackageView") then
                            PageMgr.OpenView("src.app.package.view.ZipPackageView", Common.Pack(nil), Common.Pack(nil), false)
                            -- RoleLocalData.SetValueForKey("ZipPackageView", true)
                        end
                        -- end
                        --
                        MainUI.AddActivetyQue(6)
                    end
                end
            end
        end
    end
end

function ZipPackageMgr.Update(_delta)   
    if ZipPackageMgr.EnableDownload then
        if  ZipPackageMgr.MgrStep == AssetMgr.Event.Event_Begin then
            -- do nothing
        elseif ZipPackageMgr.MgrStep == AssetMgr.Event.Event_Get_Download_Files then
            ZipPackageMgr._DoDownloadFiles()
        elseif ZipPackageMgr.MgrStep == AssetMgr.Event.Event_Wait_User_Choose then
            -- waitting.
        elseif ZipPackageMgr.MgrStep == AssetMgr.Event.Event_Download_Zip_Files then
            ZipPackageMgr._DoUnzipFiles()
            --
            if ZipPackageMgr.ViewListener ~= nil then
                ZipPackageMgr.ViewListener(ZipPackageMgr.mCurFileSize, ZipPackageMgr.mCurFileSize, "UNZIP")
            end
        elseif ZipPackageMgr.MgrStep == AssetMgr.Event.Event_Unzip_Files then
            -- do nothing
        elseif ZipPackageMgr.MgrStep == AssetMgr.Event.Event_Finish then
            if ClientLocalData.UserInfo["download_package"] ~= "1" then
                ClientLocalData.UserInfo["download_package"] = "1"
                --
                if ZipPackageMgr.ViewListener ~= nil then
                    ZipPackageMgr.ViewListener(ZipPackageMgr.mCurFileSize, ZipPackageMgr.mCurFileSize, "FINISH")
                end
                ClientLocalData.SaveUserInfo()
                --
                ZipPackageMgr.CallSyncServer()
                --
                MainUI.RemoveActivety(6)
                --
                ZipPackageMgr.Free()
            end
        else
            -- error!
        end
    else
        -- do nothing
    end
end

-- 获取zip包信息
function ZipPackageMgr._DoGetZipInfo()
    local function Recv(evt_data)
        ZipPackageMgr.mInDownload = false
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data and UserDefine.MsgRecvOK == recv_data.state then
            local update_info = recv_data.data
            -- 排序
            local function comp(t1, t2)
                return (ClientLocalData.CompareVersion(t1.version, t2.version) == -1)
            end
            table.sort(update_info.quietLoadInfoList, comp)
            -- 生成一个更新列表
            ZipPackageMgr.mDownloadFiles = {}
            ZipPackageMgr.mUnzipFiles = {}
            ZipPackageMgr.mCurFileSize = 0
            --

            for idx = 1, #update_info.quietLoadInfoList do
                local info = update_info.quietLoadInfoList[idx]
                if ClientLocalData.CompareVersion(info.version, ConstantConfig.buildVersion) == 0 then
                    -- 判断本地是否已下载
                    if AssetMgr._GetFileMD5(ZipPackageMgr.FilePath .. info.packageName) ~= info.md5 then
                        table.insert(ZipPackageMgr.mDownloadFiles, info)
                    end
                    table.insert(ZipPackageMgr.mUnzipFiles, info)
                    --
                    ZipPackageMgr.mCurFileSize = ZipPackageMgr.mCurFileSize + info.size
                    -- break
                end
            end
            --
            if #ZipPackageMgr.mDownloadFiles == 0 and #ZipPackageMgr.mUnzipFiles == 0 then
                ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Finish)
            else
                if ZipPackageMgr.ViewListener then
                    ZipPackageMgr.ViewListener(ZipPackageMgr.mDownloadSize, ZipPackageMgr.mCurFileSize, "DOWNLOAD")
                end
                ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Get_Download_Files)
            end
        end
    end
    --
    local net_msg = {}
    net_msg["productId"] = ConstantConfig.buildChannel
    net_msg["version"]   = ConstantConfig.buildVersion
    Network.Send_http(Network.CalcURL(LoginFileServer.host, LoginFileServer.port), "game@getQuietLoadInfo", net_msg, Recv)
end

-- 下載文件
function ZipPackageMgr._DoDownloadFiles()
    if ZipPackageMgr.mInDownload then
        -- 获取本地下载文件大小
        local size = 0
        local file = io.open(ZipPackageMgr.mCurFilePath ..".temp", "rb")
        if file then
            size = assert(file:seek("end"))
            file:close()
        end

        if size >= ZipPackageMgr.mDownloadSize then
            if size > ZipPackageMgr.mCurFileSize then size = ZipPackageMgr.mCurFileSize end
            ZipPackageMgr.mDownloadSize = size

            if ZipPackageMgr.ViewListener ~= nil then
                ZipPackageMgr.ViewListener(size, ZipPackageMgr.mCurFileSize, "DOWNLOAD")
            end
        end
    else
        local download_file = nil

        -- 获得需要下载的文件
        for key, value in pairs(ZipPackageMgr.mDownloadFiles) do
            if AssetMgr._GetFileMD5(ZipPackageMgr.FilePath .. value.packageName) ~= value.md5 then
                download_file = value
                break
            end
        end

        if download_file ~= nil then
            ZipPackageMgr.mInDownload   = true
            ZipPackageMgr.mCurFileName  = download_file.version
            ZipPackageMgr.mCurFilePath  = ZipPackageMgr.FilePath .. download_file.packageName
            ZipPackageMgr.mCurFileSize  = tonumber(download_file.size)
            ZipPackageMgr.mCurFileMD5   = download_file.md5
            ZipPackageMgr.mDownloadSize = 0

            local function _Checked(md5)
                if md5 == ZipPackageMgr.mCurFileMD5 then
                    table.removebyvalue(ZipPackageMgr.mDownloadFiles, download_file, true)
                end
                ZipPackageMgr.mInDownload = false
            end

            local function _DownloadComplete(code)
                if code == 0 then
                    if AssetMgr.CheckDownLoaderFunc("ThreadGetMd5OfFile") then
                        AssetMgr._GetFileMD5OnNewThread(ZipPackageMgr.mCurFilePath, _Checked)
                    else
                        _Checked(AssetMgr._GetFileMD5(ZipPackageMgr.mCurFilePath))
                    end
                elseif code == -1 then
                    -- 网络异常
                    ZipPackageMgr.mInDownload = false
                elseif code == -2 then
                    -- 文件存储与读写错误
                    ZipPackageMgr.mInDownload = false
                end
            end

            local remote_file_path = ZipPackageMgr.DownloadURL .. download_file.packageName
            if ZipPackageMgr.mCurFileSize > (20 * 1024 * 1024) and ProductLine.useMobo ~= true then
                wolf.Downloader:ThreadReadUrlToFile(remote_file_path, ZipPackageMgr.mCurFilePath, _DownloadComplete, true)
            else
                wolf.Downloader:ThreadReadUrlToFile(remote_file_path, ZipPackageMgr.mCurFilePath, _DownloadComplete)
            end
        else
            -- 下载完成
            if ZipPackageMgr.ViewListener ~= nil then
                ZipPackageMgr.ViewListener(ZipPackageMgr.mCurFileSize, ZipPackageMgr.mCurFileSize, "UNZIP")
            end
            --
            ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Download_Zip_Files)
        end
    end
end

function ZipPackageMgr._DoUnzipFiles()
    -- 校验各ZIP文件
    for key, value in pairs(ZipPackageMgr.mUnzipFiles) do
        if AssetMgr._GetFileMD5(ZipPackageMgr.FilePath .. value.packageName) ~= value.md5 then
            ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
            return
        end
    end

    -- 解压
    for key, value in pairs(ZipPackageMgr.mUnzipFiles) do
        local file = ZipPackageMgr.FilePath .. value.packageName
        local temFileList = wolf.Downloader:UnzipFileToAndOverWrite(file, ZipPackageMgr.FilePath)
        if 0 ~= #temFileList then
            -- 解压成功
            cc.FileUtils:getInstance():removeFile(file)
        else
            -- 解压失败
            ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
            return
        end
    end

    ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Finish)
end

function ZipPackageMgr._DoUnzipFilesNewThread()
    for key, value in pairs(ZipPackageMgr.mUnzipFiles) do
        if AssetMgr._GetFileMD5(ZipPackageMgr.FilePath .. value.packageName) ~= value.md5 then
            ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
            return
        end
    end
    -- 解压
    for key, value in ipairs(ZipPackageMgr.mUnzipFiles) do
        if not ZipPackageMgr.mInUnZipFile then
            local file = ZipPackageMgr.FilePath .. value.packageName
            local temFileList = wolf.Downloader:UnzipFileToAndOverWrite(file, ZipPackageMgr.FilePath)

            if 0 ~= #temFileList then
                -- 解压成功
                cc.FileUtils:getInstance():removeFile(file)
                ZipPackageMgr.mInUnZipFile = false
                if key >= #ZipPackageMgr.mUnzipFiles then
                    ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Finish)
                end
            else
                -- 解压失败
                ZipPackageMgr._NoticeMgrStep(AssetMgr.Event.Event_Begin)
                return
            end
            --
            ZipPackageMgr.mInUnZipFile = true
        end
    end
end

function ZipPackageMgr._NoticeMgrStep(code)
    ZipPackageMgr.MgrStep = code
end

-- 下载完成，同步服务器，领取奖励
function ZipPackageMgr.CallSyncServer()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            MessageInfo.ShowMsgNormal(Utils.GetString("download_package_complete"))
        end
    end

    local net_msg = {}
    Network.Send_A("player@GetPackageReward", net_msg, Recv)
end

function ZipPackageMgr.CheckDownloadStatus()
    return ZipPackageMgr.mInDownload
end