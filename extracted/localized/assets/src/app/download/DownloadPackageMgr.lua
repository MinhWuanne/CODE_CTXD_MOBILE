DownloadPackageMgr = tableEx("DownloadPackageMgr", DownloadPackageMgr)

function DownloadPackageMgr.Init()
	DownloadPackageMgr.EnableDownload    = false
	DownloadPackageMgr.DownloadURL       = ""

	DownloadPackageMgr.mDownloadFiles    = nil
	DownloadPackageMgr.DownloadData      = nil
	DownloadPackageMgr.ViewListener      = nil
	DownloadPackageMgr.DownloadSize      = 0
	DownloadPackageMgr.DownloadSizeTotal = 0
end

function DownloadPackageMgr.Free()
	DownloadPackageMgr.EnableDownload    = nil
	DownloadPackageMgr.DownloadURL       = nil

	DownloadPackageMgr.mDownloadFiles    = nil
	DownloadPackageMgr.DownloadData      = nil
	DownloadPackageMgr.ViewListener      = nil
	DownloadPackageMgr.DownloadSize      = nil
	DownloadPackageMgr.DownloadSizeTotal = nil
end

function DownloadPackageMgr.CheckShow()
	if ConstantConfig.isMinPack == true then
		if ProductLine.UseSilenceDownload == true then
			if ClientLocalData.UserInfo["download_package"] ~= "1" then
				if ValueModify.GetValue(ValueModify.type.player_lv) >= 8 and Network.GetNetState() == 2 then
					PageMgr.OpenView("src.app.download.view.DownloadPackageView", Common.Pack(nil), Common.Pack(nil), false)
					--
					MainUI.AddActivetyQue(6)
				end
			else
				-- do nothing.
			end
		else
			if ProductLine.UseNation == "Vietnam" then
			-- if ProductLine.UseNation == "Vietnam" or ProductLine.UseNation == "Indonesia" then
				if (RecentServerData.ServerInfo.serverId ~= "490001" or RecentServerData.ServerInfo.serverId ~= "590001") and ClientLocalData.UserInfo["download_package"] ~= "1" then
					if ValueModify.GetValue(ValueModify.type.player_lv) >= 8 then
						if RoleLocalData.GetValueForKey("DownloadPackageView") ~= true then
							PageMgr.OpenView("src.app.download.view.DownloadPackageView", Common.Pack(nil), Common.Pack(nil), false)
							RoleLocalData.SetValueForKey("DownloadPackageView", true)
						end
						--
						MainUI.AddActivetyQue(6)
					end
				end
			end
		end
	elseif ConstantConfig.packageType == 2 then
		if ClientLocalData.UserInfo["download_package"] ~= "1" then
			if ValueModify.GetValue(ValueModify.type.player_lv) >= 45 then
				-- 表示玩家未下载完全不资源
				ClientLocalData.UserInfo.download_zip = "0"
				ClientLocalData.SaveUserInfo()
				-- 重启游戏
				MessageBox.ShowMsg("download_package_for_high_level", "san_slg_common_ok", function()
					--
					AppSystem.RestartLua()
				end)
			end
		else
			-- do nothing.
		end
	end
end

function DownloadPackageMgr.CallSyncServer(is_silence)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			if is_silence == true then
				TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboLv8Finish,false,"")
			end
			MessageInfo.ShowMsgError(Utils.GetString("download_package_complete"))
		end
	end

	local net_msg = {}
	Network.Send_A("player@GetPackageReward", net_msg, Recv)
end

function DownloadPackageMgr.Update(_delta)
	if DownloadPackageMgr.EnableDownload then
		if DownloadPackageMgr.DownloadData == nil then
			local data = nil

			if #DownloadPackageMgr.mDownloadFiles > 0 then
				data = DownloadPackageMgr.mDownloadFiles[1]
			end

			if data ~= nil then
				DownloadPackageMgr.DownloadData = data
				wolf.Downloader:ThreadReadUrlToFile(DownloadPackageMgr.DownloadURL .. data.name, wolf.Utility:GetUserSaveDirectory() .. data.name, function(code) DownloadPackageMgr._Complete(code) end)
			else
				if ClientLocalData.UserInfo["download_package"] ~= "1" then
					ClientLocalData.UserInfo["download_package"] = "1"
					ClientLocalData.SaveUserInfo()
					--
					DownloadPackageMgr.CallSyncServer(false)
					--
					MainUI.RemoveActivety(6)
				end

				if DownloadPackageMgr.ViewListener ~= nil then
					DownloadPackageMgr.ViewListener(DownloadPackageMgr.DownloadSizeTotal, DownloadPackageMgr.DownloadSizeTotal)
				end
			end
		else
			-- 获取本地下载文件大小
			local size = 0
			local file = io.open(DownloadPackageMgr.DownloadData.name ..".temp", "rb")
			if file then
				size = assert(file:seek("end"))
				file:close()
			end

			if DownloadPackageMgr.ViewListener ~= nil then
				DownloadPackageMgr.ViewListener(DownloadPackageMgr.DownloadSize + size, DownloadPackageMgr.DownloadSizeTotal)
			end
		end
	end
end

function DownloadPackageMgr._Complete(code)
	if code == 0 then
		if DownloadPackageMgr.DownloadData ~= nil then
			DownloadPackageMgr.DownloadSize = DownloadPackageMgr.DownloadSize + DownloadPackageMgr.DownloadData.size

			--
			if #DownloadPackageMgr.mDownloadFiles > 0 then
				table.remove(DownloadPackageMgr.mDownloadFiles, 1)
			end
			DownloadPackageMgr.DownloadData = nil
		end
	else
		-- 重新下载
		DownloadPackageMgr.DownloadData = nil
	end
end

function DownloadPackageMgr.StartDownload(call_back)
	if ConstantConfig.isMinPack == true then
		local xmlParser = require("src.wolf.utility.xmlParser").new()
		-- 读取配置文件
		local file_path = cc.FileUtils:getInstance():fullPathForFilename("md5/md5.xml")
		local xml_root = xmlParser:loadFile(file_path)
		-- 初始化下载地址
		local version_strs    = string.split(ConstantConfig.buildVersion, ".")
		local version_package = version_strs[1] .. "." .. version_strs[2] .. "." .. version_strs[3]
		DownloadPackageMgr.DownloadURL = LoginFileServer.UpdateVersionInfo.url .. "/" .. ConstantConfig.buildChannel .. "/" .. version_package .. "/"

		-- 获取需要下载的文件列表
		DownloadPackageMgr.mDownloadFiles    = {}
		DownloadPackageMgr.DownloadData      = nil
		DownloadPackageMgr.ViewListener      = call_back
		DownloadPackageMgr.DownloadSize      = 0
		DownloadPackageMgr.DownloadSizeTotal = 0

		local file_count = xml_root.files:numChildren()
		local file_name  = ""
		local file_size  = 0
		local xml_file   = nil 
		for idx = 1, file_count do
			xml_file = xml_root.files.file[idx]

			if xml_file["@textureType"] == "2" then
				file_name = xml_file["@filePath"]
				file_size = tonumber(xml_file["@size"])

				if cc.FileUtils:getInstance():isFileExist(file_name) == false then
					local data     = {}
					data.name      = file_name
					data.size      = file_size
					table.insert(DownloadPackageMgr.mDownloadFiles, data)
				else
					DownloadPackageMgr.DownloadSize = DownloadPackageMgr.DownloadSize + file_size
				end
				DownloadPackageMgr.DownloadSizeTotal = DownloadPackageMgr.DownloadSizeTotal + file_size

				if nil ~= string.find(file_name, ".png") then
					file_name = string.gsub(file_name, ".png", "_alpha.png")
					if cc.FileUtils:getInstance():isFileExist(file_name) == false then
						local data     = {}
						data.name      = file_name
						data.size      = file_size
						table.insert(DownloadPackageMgr.mDownloadFiles, data)
					else
						DownloadPackageMgr.DownloadSize = DownloadPackageMgr.DownloadSize + file_size
					end
					DownloadPackageMgr.DownloadSizeTotal = DownloadPackageMgr.DownloadSizeTotal + file_size
				end
			end
		end

		--
		if #DownloadPackageMgr.mDownloadFiles == 0 and ClientLocalData.UserInfo["download_package"] ~= "1" then
			ClientLocalData.UserInfo["download_package"] = "1"
			ClientLocalData.SaveUserInfo()
			--
			DownloadPackageMgr.CallSyncServer(true)
			--
			MainUI.RemoveActivety(6)
		end

		--
		DownloadMgr.Free()
		DownloadPackageMgr.EnableDownload = true
	end
end

function DownloadPackageMgr.CancelDownload()
	DownloadPackageMgr.EnableDownload    = false

	DownloadPackageMgr.DownloadData      = nil
	DownloadPackageMgr.DownloadSize      = nil
	DownloadPackageMgr.DownloadSizeTotal = nil

	--
	DownloadMgr.Init()
end