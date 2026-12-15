SevenMgr = tableEx("SevenMgr",SevenMgr)

function SevenMgr.Init(  )
	SevenMgr.operationQueue = {}
end

function SevenMgr.Free(  )
	SevenMgr.operationQueue = nil
	SevenMgr.view = nil
	SevenMgr.dataMgr = nil
end

function SevenMgr.Start( dynamic,is_new,hideTitle )
	Utils.SetLogTagEnable("Seven",true)
	SevenMgr.operationQueue = {}
	SevenMgr.dataMgr = require("src.app.seven.model.SevenData").new(dynamic,is_new)
	SevenMgr.view = require("src.app.seven.view.SevenView").new(dynamic,is_new)
	local title = "title_qirihuodong"
	if dynamic then
		title = "seven_sp_title"
		if is_new then
			title = "seven_sg"
		end
	end
	if hideTitle then
		title = " "
	end
	UITitle.SetTitle("SevenMgr","seven.layout",0,title)
	SevenMgr.dynamic = dynamic
	
	if dynamic then
		SevenMgr.LoadUIInfo()
	else
		SevenMgr.LoadViewInfo(0)
	end
	
end

function SevenMgr.Over( )
	SevenMgr.operationQueue = {}
	if SevenMgr.view then
		SevenMgr.view:Destory()
	end

	SevenMgr.view = nil
	SevenMgr.dataMgr = nil
end

function SevenMgr.LoadUIInfo(  )
	SevenMgr.operationQueue[#SevenMgr.operationQueue + 1] = SevenMgr.InitTopUI
	SevenMgr.dataMgr:LoadUIInfo()
end

function SevenMgr.InitTopUI(  )
	local datas = SevenMgr.dataMgr:GetUIInfo()
	if datas then
		SevenMgr.view:InitBtnsByInfos(datas.days,datas.activeValue,datas)
		SevenMgr.LoadViewInfo(0)
	end
end

function SevenMgr.LoadViewInfo( idx )
	local requestData = {name = "getInfo",day = idx}
    SevenMgr.dataMgr:SetRequestParams(requestData)

	SevenMgr.operationQueue[#SevenMgr.operationQueue + 1] = SevenMgr.UpdateDayView
	SevenMgr.dataMgr:LoadDayInfo()
end

function SevenMgr.UpdateDayView(  )
	local data = SevenMgr.dataMgr:GetDayInfo()

	if data then
		SevenMgr.view.tab_idx = nil
		SevenMgr.view:RefreshView(data)
	end

end

function SevenMgr.GetDayList( idx )
	local datas  = SevenMgr.dataMgr:GetDayList(idx)
	return datas
end

function SevenMgr.GetDayListInfoByIdx( idx_tab,idx )
	return SevenMgr.dataMgr:GetDayListInfoByIdx(idx_tab,idx)
end

function SevenMgr.CheckIsShowRed( day )
	local datas = SevenMgr.dataMgr:GetRedDatas()
	return datas[tostring(day)]
end

function SevenMgr.CheckIsShowSubRed( task_idx )
	return SevenMgr.dataMgr:GetSubRedData(task_idx)
end

function SevenMgr.CheckIsShowFinish( day )
	local datas = SevenMgr.dataMgr:GetFinishDatas()
	return datas[tostring(day)]
end

function SevenMgr.CheckIsShowSubFinish( task_idx )
	return SevenMgr.dataMgr:GetSubFinishData(task_idx)
end

function SevenMgr.TryToShowSummaryView( day )
	local requestData = {name = "getInfo",day = day}
    SevenMgr.dataMgr:SetRequestParams(requestData)

	SevenMgr.operationQueue[#SevenMgr.operationQueue + 1] = SevenMgr.ShowSummary
	SevenMgr.dataMgr:LoadHelpInfo()
end

function SevenMgr.ShowSummary(  )
	local data = SevenMgr.dataMgr:GetHelpInfo()
	if data then
		data = SevenMgr.dataMgr:Integrate(data)
		SevenMgr.view:ShowSummary(data)
	end
end

function SevenMgr.TryToShowHelpView(  )
	local requestData = {name = "getInfo",day = 7}
    SevenMgr.dataMgr:SetRequestParams(requestData)

	SevenMgr.operationQueue[#SevenMgr.operationQueue + 1] = SevenMgr.ShowHelp
	SevenMgr.dataMgr:LoadHelpInfo()
end

function SevenMgr.ShowHelp(  )
	local data = SevenMgr.dataMgr:GetHelpInfo()
	if data then
		SevenMgr.view:ShowHelp(data)
	end
end

function SevenMgr.TryToGetRewards ( taskId,selects,rewards )
	selects = table.concat(selects,",")
	Utils.DebugLog("Seven","TryToGetRewards",#selects)
	if string.len(selects) < 1 then
		selects = ""
	end


	SevenMgr.rewards = rewards
	
	-- Utils.DebugLog("Seven","TryToGetRewards")
	local requestData = {name = "getRewards",taskId = taskId, args = selects}
    SevenMgr.dataMgr:SetRequestParams(requestData)
    SevenMgr.operationQueue[#SevenMgr.operationQueue + 1] = SevenMgr.ShowRewards
	SevenMgr.dataMgr:TryToGetRewards()
end

function SevenMgr.ShowRewards( )
	local is_get = SevenMgr.dataMgr:IsGet()

	if is_get then
		local data = SevenMgr.dataMgr:GetDayInfo()
		SevenMgr.view:RefreshView(data)
		SevenMgr.view:ShowRewards(SevenMgr.rewards)
		SevenMgr.rewards = nil
	end

end

function SevenMgr.NetWorkDidFinish(  )
	local operate = SevenMgr.operationQueue[1]
	if operate then
		table.remove(SevenMgr.operationQueue,1)
        operate()
	end
end

