DownloadMgr = DownloadMgr or {}

DownloadMgr.XML_PATH = "md5/md5.xml"

function DownloadMgr.Init()
--    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
--        local download_url = "http://10.241.107.50:8000/min/src/"
--        --local download_url = "http://10.241.107.50:8000/min/etc/"
--        wolf.DownloadMgr:GetInstance():Init(download_url)
--        --
--        wolf.DownloadMgr:GetInstance():SetSpeed(1000)
--        wolf.DownloadMgr:GetInstance():SetWait(100)
--        --
--        return
--    end

	local file_path = cc.FileUtils:getInstance():fullPathForFilename(DownloadMgr.XML_PATH)

	if (ConstantConfig.isMinPack == false or ProductLine.UseSilenceDownload == false) and RoleLocalData.GetValueForKey("ZipPackageView") ~= true then
		-- pc测试路径
		--wolf.DownloadMgr:GetInstance():Init("http://10.241.107.50:8000/")
	else
		local xmlParser = require("src.wolf.utility.xmlParser").new()
		-- 读取配置文件
		local xml_root = xmlParser:loadFile(file_path)

		-- 初始化下载地址
		local version_strs    = string.split(ConstantConfig.buildVersion, ".")
		local version_package = version_strs[1] .. "." .. version_strs[2] .. "." .. version_strs[3]
		local download_url = LoginFileServer.UpdateVersionInfo.url .. "/" .. ConstantConfig.buildChannel .. "/" .. version_package .. "/"
		wolf.DownloadMgr:GetInstance():Init(download_url)

		-- 设置下载限速及间隔时间
		wolf.DownloadMgr:GetInstance():SetSpeed(200) --200kb/s
		wolf.DownloadMgr:GetInstance():SetWait(2000)

		-- 获取需要下载的文件列表
		local download_files = {}
		local function insertDownloadFiles(file_name)
			local value = {}
			-- 越大优先级越高
			if     string.find(file_name, "Data/Sound/SFX/") then
				value.order = 1
			elseif string.find(file_name, "Data/Art/DragonBones/battle/skill/") then
				value.order = 2
			elseif string.find(file_name, "Data/Art/Frame/") then
				value.order = 3
			elseif string.find(file_name, "Data/Game/Map/") then
				value.order = 4
			elseif string.find(file_name, "Data/Art/UI_new/") then
				value.order = 6
			else
				value.order = 5
			end
			value.path = file_name
			table.insert(download_files, value)
		end

		local file_count = xml_root.files:numChildren()
		for idx = 1, file_count do
			local xml_file = xml_root.files.file[idx]

			if xml_file["@textureType"] == "2" then
				local file_name = xml_file["@filePath"]
				if cc.FileUtils:getInstance():isFileExist(file_name) == false then
					insertDownloadFiles(file_name)
				end

				if nil ~= string.find(file_name, ".png") then
					file_name = string.gsub(file_name, ".png", "_alpha.png")
					if cc.FileUtils:getInstance():isFileExist(file_name) == false then
						insertDownloadFiles(file_name)
					end
				end
			end
		end

		-- 排序
		local function comp(t1, t2)
			return t1.order > t2.order
		end
		table.sort(download_files, comp)

		-- 添加至后台下载列表
		local file_count = xml_root.files:numChildren()
		for k,value in pairs(download_files) do
			wolf.DownloadMgr:GetInstance():AddFileNormalLua(value.path)
		end

		-- 标识下载完成
		if RoleLocalData.GetValueForKey("ZipPackageView") ~= true then
			if #download_files == 0 then
				if ClientLocalData.UserInfo["download_package"] ~= "1" then
					ClientLocalData.UserInfo["download_package"] = "1"
					ClientLocalData.SaveUserInfo()
				end
			else
				if ClientLocalData.UserInfo["download_package"] == "1" then
					ClientLocalData.UserInfo["download_package"] = "0"
					ClientLocalData.SaveUserInfo()
				end
			end
		else
			-- do nothing.
		end
	end
end

function DownloadMgr.Free()
	DownloadMgr.Over()

	wolf.DownloadMgr:GetInstance():Destory()
end

function DownloadMgr.Start()
	DownloadMgr.DownloadList = {}
	DownloadMgr.DownloadData = nil
	DownloadMgr.EnablePicDownload = true

	AppUser.AddUpdate("DownloadMgr", DownloadMgr.Update)
end

function DownloadMgr.Over()
	AppUser.RemoveUpdate("DownloadMgr")

	DownloadMgr.DownloadList = {}
	DownloadMgr.DownloadData = nil
	DownloadMgr.EnablePicDownload = false
end

function DownloadMgr.Update(_delta)
	if DownloadMgr.EnablePicDownload then
		if DownloadMgr.DownloadData == nil then
			local data = nil

			for k, value in pairs(DownloadMgr.DownloadList) do
				if #value > 0 then
					data = value[1]
					break
				end
			end

			if data ~= nil then
				DownloadMgr.DownloadData = data
				wolf.Downloader:ThreadReadUrlToFile(data.url, data.name, function() DownloadMgr._CompleteDownloadPic() end)
			end
		end
	end
end

-- 尝试下载URL头像，若有直接刷新
-- type   string 类型，不能重复
-- url    玩家pic
-- icon   与UIicon.SetItem传入的UI一致
-- index  保证当前页面唯一，BOX和Page
function DownloadMgr.AddDownloadPic(type, url, icon, index)
	if url ~= nil and string.find(url, "http") ~= nil then
		--
		if nil ~= string.find(url, "wx.qlogo.cn") then
			-- 微信
			url = string.sub(url, 1, -5) .. string.gsub(string.sub(url, -4, -1), "/0", "/96")
		else
			-- QQ
			url = string.sub(url, 1, -5) .. string.gsub(string.sub(url, -4, -1), "/50", "/100")
		end
		-- 文件名 = URL的MD5值
		local md5 = wolf.Downloader:GetMd5OfString(url)
		local file_name = wolf.Utility:GetUserSaveDirectory() .. md5 .. ".png"

		if cc.FileUtils:getInstance():isFileExist(file_name) == true then
			-- 操作UI
			UIicon.RefreshItemPic(icon, file_name)
		else
			if DownloadMgr.DownloadList[type] == nil then
				DownloadMgr.DownloadList[type] = {}
			end

			for k, value in pairs(DownloadMgr.DownloadList[type]) do
				if value.id == md5 then
					local idx = 0

					for kk, vv in pairs(value.indexs) do
						if index == vv.index then
							idx = kk
							break
						end
					end

					if idx == 0 then
						local info = {}
						info.index = index
						info.icon  = icon
						table.insert(value.indexs, info)
					else
						value.indexs[idx].icon = icon
					end

					return
				end
			end

			local data     = {}
			data.id        = md5
			data.url       = url
			data.name      = file_name
			data.type      = type
			data.indexs    = {}
				local info = {}
				info.index = index
				info.icon  = icon
			data.indexs[1] = info
			if ConstantConfig.isDebug then
				data.dump = debug.traceback()
			end
			table.insert(DownloadMgr.DownloadList[type], data)
		end
	end
end

-- 移除固定的index对应的回调处理
function DownloadMgr.DeleteDownloadPic(type, index)
	if DownloadMgr.DownloadList[type] == nil then
		DownloadMgr.DownloadList[type] = {}
	end

	for k, value in pairs(DownloadMgr.DownloadList[type]) do
		local idx = 0

		for kk, vv in pairs(value.indexs) do
			if index == vv.index then
				idx = kk
				break
			end
		end

		if idx ~= 0 then
			table.remove(value.indexs, idx)
		end
	end
end

-- 关闭页面时，移除该类型的全部回调处理
function DownloadMgr.DeleteAllDownload(type)
	DownloadMgr.DownloadList[type] = {}

	if DownloadMgr.DownloadData ~= nil and DownloadMgr.DownloadData.type == type then
		DownloadMgr.DownloadData = nil
	end
end

function DownloadMgr._CompleteDownloadPic()
	local data = DownloadMgr.DownloadData

	if DownloadMgr.DownloadData ~= nil then
		if DownloadMgr.DownloadList[DownloadMgr.DownloadData.type] ~= nil then
			table.remove(DownloadMgr.DownloadList[DownloadMgr.DownloadData.type], 1)
		end
		DownloadMgr.DownloadData = nil
	end

	if DownloadMgr.EnablePicDownload then
		if data ~= nil then
			for k, value in pairs(data.indexs) do
				AppUser.DoSafeFunc(function ( ... )
					-- 操作UI
					UIicon.RefreshItemPic(value.icon, data.name)
				end)
				if AppUser.GetLuaError() ~= nil and data.dump ~= nil then
					print(data.dump)
				end
			end
		end
	end
end
