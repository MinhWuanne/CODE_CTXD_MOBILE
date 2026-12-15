OBBPackageMgr = {}

local OBB_STATE = {
	STATE_NONE = 0,
	STATE_IDLE = 1,
    STATE_FETCHING_URL = 2,
    STATE_CONNECTING = 3,
    STATE_DOWNLOADING = 4,
    STATE_COMPLETED = 5,

    STATE_PAUSED_NETWORK_UNAVAILABLE = 6,
    STATE_PAUSED_BY_REQUEST = 7,

    STATE_PAUSED_WIFI_DISABLED_NEED_CELLULAR_PERMISSION = 8,
    STATE_PAUSED_NEED_CELLULAR_PERMISSION = 9,

    STATE_PAUSED_WIFI_DISABLED = 10,
    STATE_PAUSED_NEED_WIFI = 11,

    STATE_PAUSED_ROAMING = 12,

    STATE_PAUSED_NETWORK_SETUP_FAILURE = 13,

    STATE_PAUSED_SDCARD_UNAVAILABLE = 14,

    STATE_FAILED_UNLICENSED = 15,
    STATE_FAILED_FETCHING_URL = 16,
    STATE_FAILED_SDCARD_FULL = 17,
    STATE_FAILED_CANCELED = 18,

    STATE_FAILED = 19,
    STATE_COPY_TO_WRITEPATH = 20,
    STATE_TOTAL_COMPLETE = 21

}

function OBBPackageMgr.Init()
	OBBPackageMgr.EnableDownload    = false
	OBBPackageMgr.DownloadURL       = ""
	OBBPackageMgr.state = OBB_STATE.STATE_NONE
	OBBPackageMgr.CallInitOBB()
	OBBPackageMgr.checked = false
end

function OBBPackageMgr.Free()
	OBBPackageMgr.EnableDownload    = nil
	if OBBPackageMgr.view then
		OBBPackageMgr.view:Over()
	end
	OBBPackageMgr.view = nil
	OBBPackageMgr.state = OBB_STATE.STATE_NONE
	OBBPackageMgr.checked = false
end

function OBBPackageMgr.CallInitOBB()

    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        -- do nothing.
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func1 = function(args) OBBPackageMgr.OBBStateChanged(args) end
        local func2 = function(args) OBBPackageMgr.OBBResUnzipPro(args) end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "initOBB", { func1,func2,wolf.Utility:GetUserSaveDirectory() }, "(IILjava/lang/String;)V")
    end
end

function OBBPackageMgr.AddObbResInfo( info )
	
	if cc.PLATFORM_OS_WINDOWS == TargetPlatform then

    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "addObbResInfo", { info.androidVersion,info.size }, "(ILjava/lang/String;)V")
    end
end

function OBBPackageMgr.OBBStateChanged( code )
	print("OBBStateChanged : ", code)
	OBBPackageMgr.state = code

	if not OBBPackageMgr.view then
		return
	end

	local tip = ""
	local state = true
	if OBB_STATE.STATE_IDLE == code then

	elseif OBB_STATE.STATE_CONNECTING == code or OBB_STATE.STATE_FETCHING_URL == code then
		tip = "android_obb_connect_tip"
	elseif OBB_STATE.STATE_DOWNLOADING == code then
		tip = "android_obb_downloading_tip"
	elseif OBB_STATE.STATE_COMPLETED == code then
		tip = "android_obb_download_complete_tip"
	elseif OBB_STATE.STATE_PAUSED_NETWORK_UNAVAILABLE == code then
		tip = "android_obb_download_network_unavailable_tip"
		state = false
	elseif OBB_STATE.STATE_PAUSED_BY_REQUEST == code then
		tip = "android_obb_download_pause_request_tip"
		state = false
	elseif OBB_STATE.STATE_PAUSED_WIFI_DISABLED_NEED_CELLULAR_PERMISSION == code then
		tip = "android_obb_download_wifi_disabled_need_cellular_permission_tip"
		state = false
	elseif OBB_STATE.STATE_PAUSED_NEED_CELLULAR_PERMISSION == code then
		tip = "android_obb_download_need_cellular_permission_tip"
		state = false
	elseif OBB_STATE.STATE_PAUSED_WIFI_DISABLED == code then
		tip = "android_obb_download_wifi_disabled_tip"
		state = false
	elseif OBB_STATE.STATE_PAUSED_NEED_WIFI == code then
		tip = "android_obb_download_need_wifi_tip"
		state = false
	elseif OBB_STATE.STATE_PAUSED_ROAMING == code then
		tip = "android_obb_download_roaming_tip"
		state = false
	elseif OBB_STATE.STATE_PAUSED_NETWORK_SETUP_FAILURE == code then
		tip = "android_obb_download_network_setup_failure_tip"
		state = false
	elseif OBB_STATE.STATE_PAUSED_SDCARD_UNAVAILABLE == code then
		tip = "android_obb_download_sdcard_unavailable_tip"
		state = false
	elseif OBB_STATE.STATE_FAILED_UNLICENSED == code then
		tip = "android_obb_download_failed_unlicensed_tip"
		state = false
	elseif OBB_STATE.STATE_FAILED_FETCHING_URL == code then
		tip = "android_obb_download_failed_fetching_url_tip"
		state = false
	elseif OBB_STATE.STATE_FAILED_SDCARD_FULL == code then
		tip = "android_obb_download_failed_sdcard_full_tip"
		state = false
	elseif OBB_STATE.STATE_FAILED_CANCELED == code then
		tip = "android_obb_download_failed_canceled_tip"
		state = false
	elseif OBB_STATE.STATE_FAILED == code then
		tip = "android_obb_download_failed_tip"
		state = false
	elseif STATE_COPY_TO_WRITEPATH == code then

	elseif OBB_STATE.STATE_TOTAL_COMPLETE == code then
		OBBPackageMgr.view:Over()
		ClientLocalData.UserInfo.download_zip = "1"
		ClientLocalData.UserInfo["download_package"] = "1"
        ClientLocalData.SaveUserInfo()
        AssetMgr.mScene:HotUpdateResource("OBB")
		--通知资源下载mgr下载解压完成
		AssetMgr._NoticeMgrStep(AssetMgr.Event.Event_Finish)
		return
	end

	if OBBPackageMgr.view then
		OBBPackageMgr.view:UpdateView( tip,state )
	end

end

function OBBPackageMgr.OBBResUnzipPro( pro_str )
	if OBBPackageMgr.view then
		OBBPackageMgr.view:_UpdateProgress(pro_str)
	end
end

function OBBPackageMgr.CheckShow()
	OBBPackageMgr.checked = true
	if ProductLine.UseObb == true then
		local result = OBBPackageMgr.CallCheckFile()
		if result then
			--需要重新下载Obb包，需要还原版本，否则热更包会有问题
			ClientLocalData.UserInfo.current_version = ConstantConfig.buildVersion
			ClientLocalData.SaveUserInfo()
			OBBPackageMgr.view = OBBPackageMgr.view or require("src.app.obb.view.OBBPackageView").new()
			OBBPackageMgr.view:Start()
		elseif OBBPackageMgr.view then
			OBBPackageMgr.view:Over()
			OBBPackageMgr.view = nil
		end
		return result
	end
	return false
end

function OBBPackageMgr.CallCheckFile(  )
	local exsit = true
	if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function ( args )
        	exsit = true
        end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "CheckObb", { func }, "(I)V")
        exsit = true
    end
    return exsit
end

function OBBPackageMgr.CallSyncServer(is_silence)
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

function OBBPackageMgr._UnZip(  )	
	local obb_file = nil
	if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function ( args )
        	obb_file = args
        end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getObbFileName", { func }, "(I)V")
    end
	wolf.Downloader:ThreadUnzipFileToAndOverWrite(obb_file, AssetMgr.FilePath,OBBPackageMgr._Complete)
end

function OBBPackageMgr._Complete()
	OBBPackageMgr.OBBStateChanged( 21 )
end

function OBBPackageMgr.StartDownload(call_back)
	print("StartDownload")
	if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) exsit = arg end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "continueObb", nil)
    end
end

function OBBPackageMgr.PauseDownLoad(  )
	print("PauseDownLoad")
	if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) exsit = arg end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "pauseObb", nil)
    end
end

function OBBPackageMgr.CancelDownload()

end