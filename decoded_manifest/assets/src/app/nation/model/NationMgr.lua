NationMgr = tableEx("NationMgr",NationMgr)

function NationMgr.Init()
	Utils.SetLogTagEnable("NationMgr",true)
	NationMgr.operationQueue = {}
	NationMgr.dataMgr = require("src.app.nation.model.NationData").new()
	NationMgr.counsellorEnable = false
end

function NationMgr.Free( )
	NationMgr.operationQueue = nil

    if NationMgr.view then
    	NationMgr.view:Destory()
    end
    if NationMgr.dataMgr then
    	NationMgr.dataMgr = nil
    end
    NationMgr.view = nil
end

function NationMgr.Start( )
	NationMgr.operationQueue = {}
	NationMgr.view = require("src.app.nation.view.NationMainView").new()
	local titile = "title_guojia"
	if PlayerData.dynastySection > 0 then
		titile = "nation_dynasty_name"
	end
	UITitle.SetTitle("NationMgr","nation.layout",1,titile)
	NationMgr.LoadViewInfo( )
end

function NationMgr.Over( )
	NationMgr.operationQueue = {}
    if NationMgr.view then
    	NationMgr.view:Destory()
    end
    NationMgr.view = nil
end

--获取界面信息
function NationMgr.LoadViewInfo( )
	local requestData = {name = "getNationView"}
	NationMgr.dataMgr:SetRequestParams(requestData)
	NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.TryToShowView
	NationMgr.dataMgr:LoadViewInfos()
end

function NationMgr.TryToShowView( )
	local infos = NationMgr.dataMgr:GetViewInfos()
	print("TryToShowView")
	print(infos)
	if infos then
		NationMgr.view:ShowViewByData(infos,not NationMgr.isUp)
		NationMgr.isUp = false
	end
end

--发布公告
function NationMgr.TryToPublishAnnouncement( announcementStr )
	local requestData = {name = "saveNotice",notice = announcementStr}
	NationMgr.dataMgr:SetRequestParams(requestData)
	NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.PublishSuccess
	NationMgr.dataMgr:LoadNoticeInfo()
end

function NationMgr.PublishSuccess( )
	local notice = NationMgr.dataMgr:GetNotice()
	if notice then
		NationMgr.view:setAnnouncement(notice)
	end

end

--修改王朝名称
function NationMgr.TryToChangeDynastyName( name )
	local requestData = {name = "changeDynastyName",forceName = name}
	NationMgr.dataMgr:SetRequestParams(requestData)
	NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.ChangedDynastyName
	NationMgr.dataMgr:LoadDynastyName()
end

function NationMgr.ChangedDynastyName(  )
	local name = NationMgr.dataMgr:GetDynastyName()
	if name then
		NationMgr.view:SetDynastyName(name)
	end
end

--国家升级
function NationMgr.TryToUpgradeNationLevel( )
	local requestData = {name = "upgrade"}
	NationMgr.dataMgr:SetRequestParams(requestData)
	NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.UpgradingNationLevel
	NationMgr.dataMgr:LoadUpgrade()
end

function NationMgr.UpgradingNationLevel(  )
	if NationMgr.dataMgr:IsUpgrade() and NationMgr.view then
		NationMgr.view:ShowUpgradeTip()
		NationMgr.LoadViewInfo()
	end
end

--国家buff
function NationMgr.TryToShowBuffView( )
	NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.LoadBuffInfo
	NationMgr.dataMgr:LoadBuffInfo()
end

function NationMgr.LoadBuffInfo(  )
	local data = NationMgr.dataMgr:GetBuffInfo()
	if data then
		NationMgr.ShowBuffView( data )
	end
end

function NationMgr.ShowBuffView( data )
	PageMgr.OpenView("src.app.nation.view.NationBuffView", {data})
end

function NationMgr.TryToSaveQQ( qqStr )
	local requestData = {name = "saveQQ",qq = qqStr}
	NationMgr.dataMgr:SetRequestParams(requestData)
	NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.SaveQQSuccess
	NationMgr.dataMgr:SaveQQInfo()
end

function NationMgr.SaveQQSuccess(  )
	local qq = NationMgr.dataMgr:GetQQ()
	if qq then
		NationMgr.view:SetQQStr(qq)
	end
end

function NationMgr.TryToSaveWX( wxStr )
	local requestData = {name = "saveWeixin",weixin = wxStr}
	NationMgr.dataMgr:SetRequestParams(requestData)
	NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.SaveWXSuccess
	NationMgr.dataMgr:SaveWeiXinInfo()
end

function NationMgr.SaveWXSuccess(  )
	local wx = NationMgr.dataMgr:GetWeiXin()
	if wx then
		NationMgr.view:SetWXStr(wx)
	end
end


function NationMgr.NetWorkDidOver( )
	local operate = NationMgr.operationQueue[1]
	print("NationMgr.NetWorkDidOver")
	if operate then
		operate()
		table.remove(NationMgr.operationQueue,1)
	end
end

--跳转
function NationMgr.EnterNationStore(  )
	-- local args = {StoreMgr.GetAllStoreType().nationStore}
 --    PageMgr.OpenMgr("StoreMgr", Common.Pack(args))
 	-- local storeName = wolf.TranslateMgr:GetInstance():GetText("store_nation_title")
 	-- MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_limit"),storeName))
	-- UIViewMgr.Start(StoreMgr, StoreMgr.GetAllStoreType().nationStore)

	PageMgr.OpenMgr("WOrderMgr")
end

function NationMgr.EnterOfficer(  )
	EmperorCityMgr.ShowRank()
end

function NationMgr.EnterTask( )
	local infos = NationMgr.dataMgr:GetViewInfos()
	-- if not infos.taskId then
	-- 	MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_task_limit_tip"))
	-- 	return
	-- end
	-- WNTaskMgr.Start()
	PageMgr.OpenMgr("NationTaskMgr")
end

function NationMgr.LoadNationPrivilege(  )
	NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.TryToShowPrivilegeView
	NationMgr.dataMgr:LoadNationPrivilege()
end

function NationMgr.TryToShowPrivilegeView( )
	local infos = NationMgr.dataMgr:GetNationPreviewDatas()
	if infos then
		NationMgr.view:ShowNationPreviewView()
	end

end

function NationMgr.GetNationIntros(  )
	return NationMgr.dataMgr:GetNationPreviewDatas()
end

local union = nil

function NationMgr.GetUnion(  )
	print("NationMgr.GetUnion")
	print(union)
	return union
end

function NationMgr.ShowUnionTip(onlyShowUnion)
	union = WUnionMgr.GetUnitList() or union
	if not union or PlayerData.player_lv < 20 then 
		return
	end
	
	if type(onlyShowUnion) == "nil" then
		onlyShowUnion =  true
	end

	PageMgr.OpenView("src.app.nation.view.NationUnionView", {union})
	-- NationMgr.view:ShowUnionView(union, onlyShowUnion, nil)
end

function NationMgr.TryToShowNationUpgradeView( lv )
	if not PlayerData.player_lv then
		Utils.Delay(function ( ... )
			NationMgr.TryToShowNationUpgradeView(lv)
		end,1.5)
		return
	end

	if PlayerData.player_lv <= 25 then
		return
	end

	if NationMgr.isShowUpView then
		return
	end
	NationMgr.isShowUpView = true
	Utils.Delay(function ( ... )
		NationMgr.up_lv = lv
		NationMgr.operationQueue[#NationMgr.operationQueue + 1] = NationMgr.ShowNationUpgradeView
		NationMgr.dataMgr:LoadNationPrivilege()
	end,0.5)
end

function NationMgr.ShowDynastyStargazing( )
	PageMgr.OpenMgr("DynastyMgr")
end

function NationMgr.ShowPVE( )
	PageMgr.OpenMgr("NationCampMgr")
end

function NationMgr.EnterCorps(  )
	PageMgr.OpenMgr("CorpsMgr")
end

function NationMgr.SetCounsellorEnable( )
	if PlayerData.counsellorMode == 1 then
		NationMgr.counsellorEnable = true
	else
		NationMgr.counsellorEnable = false
	end
end

function NationMgr.ChangeCounsellorEnable(  )
	local enable = NationMgr.counsellorEnable

	if MainUI.IsType("CrossMgr") or MainUI.IsType("CFTMgr")  or MainUI.IsType("QMXMgr") then
		NationMgr.counsellorEnable = false
		enable = false
		MainUI.SetCounsellorVisible( visible )
		if not PlayerData.isCounsellor then
			return
		end
	end

	local function ChangeSuc(  )
		NationMgr.counsellorEnable = not enable
    	MainUI.SetCounsellorStatue()
	end

	local TimeOut = function ( ... )
		
	end

	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			ChangeSuc()
		else

		end

	end

	local modeSwitch = nil
	if NationMgr.counsellorEnable then
		modeSwitch = 0
	else
		modeSwitch = 1
	end

	-- checkRequestParams(requestInfos.getList)
	local net_parms = {["modeSwitch"] = modeSwitch}
	local ret = Network.Send_A_2("nation@counsellorModeSwitch",net_parms,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function NationMgr.IsCounsellorEnable(  )
	return NationMgr.counsellorEnable
end

function NationMgr.ShowNationUpgradeView()
	local infos = NationMgr.dataMgr:GetNationPreviewDatas()
	NationMgr.isUp = false

	if infos then
		local data = infos[NationMgr.up_lv]
	    PageMgr.OpenView("src.app.nation.view.NationUpgradeView", {data,function ( ... )
	    	NationMgr.isShowUpView = false
	    end})
		if NationMgr.view then
			NationMgr.isUp = true
			NationMgr.LoadViewInfo()
		end
	else
		NationMgr.isShowUpView = false
	end
end