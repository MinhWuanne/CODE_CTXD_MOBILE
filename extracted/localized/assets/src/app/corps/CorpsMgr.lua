CorpsMgr = tableEx("CorpsMgr", CorpsMgr)

function CorpsMgr.Init()
	CorpsMgr.queMgr = require "src.app.corps.data.CorpsNetWorkQue"
end

function CorpsMgr.Free()
	CorpsMgr.queMgr.Clear()
	CorpsMgr.queMgr = nil
end

function CorpsMgr.Alloc()
	if CorpsMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(CorpsMgr.layout)
	end
	CorpsMgr.layout  = nil
	CorpsMgr.ui_root = nil
	CorpsMgr.view = nil
end

function CorpsMgr.Start(h_id)
	print("CorpsMgr.Start")
	print(h_id)
	CorpsMgr.Alloc()
	CorpsMgr.dataMgr = require("src.app.corps.data.CorpsData").new()
	CorpsMgr.view    = require("src.app.corps.view.CorpsView").new()
	CorpsMgr.networkQueue,CorpsMgr.netId = CorpsMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("CorpsMgr","corps.layout",0,"corps")
	CorpsMgr.LoadViewInfo(h_id)
end

function CorpsMgr.Over()
	if CorpsMgr.view then
		CorpsMgr.view:Over()
	end
	CorpsMgr.view = nil
	CorpsMgr.Alloc()
	CorpsMgr.networkQueue = CorpsMgr.queMgr.ClearNetWorkQue()
    CorpsMgr.netId = -1
end

function CorpsMgr.LoadViewInfo(  )
	local cb = CorpsMgr.ShowView
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = cb
	CorpsMgr.dataMgr:LoadListDatas(CorpsMgr.netId)
end

function CorpsMgr.GetDataByIdx( idx )
	return CorpsMgr.dataMgr:GetLegionDataByIdx(idx)
end

function CorpsMgr.ShowView( )
	local data = CorpsMgr.dataMgr:GetListDatas()
	if data then
		CorpsMgr.view:UpdateView(data)
	end
end

function CorpsMgr.TryToChangeState( state )
	if state then
		state = 1
	else
		state = 0
	end
	local requestDatas = {name = "setHostState",hostState = state}
	CorpsMgr.dataMgr:SetRequestParams(requestDatas)
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.ChangeState
	CorpsMgr.dataMgr:RequestChangeState(CorpsMgr.netId)
end

function CorpsMgr.ChangeState(  )
	local result = CorpsMgr.dataMgr:GetIsChangeSucc()
	if result then
		--CorpsMgr.view:SetSelect(CorpsMgr.dataMgr:GetState())
		CorpsMgr.ShowView()
		MainUI.SetJoinCorpsState(CorpsMgr.dataMgr:GetState())
	end
end

function CorpsMgr.TryToChangeMinLevel( level )
	local requestDatas = {name = "setLimitLevel",minLevel = tonumber(level)}
	CorpsMgr.dataMgr:SetRequestParams(requestDatas)
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.ChangeMinLevel
	CorpsMgr.dataMgr:RequestChangeMinLevel(CorpsMgr.netId)
end

function CorpsMgr.ChangeMinLevel(  )
	local lv = CorpsMgr.dataMgr:GetMinLv()
	if lv > 0 then
		CorpsMgr.view:SetMinLevel(tostring(lv))
	end
end

function CorpsMgr.TryToJoinCorps(  )
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.JoinCorps
	CorpsMgr.dataMgr:RequestJoin(CorpsMgr.netId)
end

function CorpsMgr.JoinCorps(  )
	local result = CorpsMgr.dataMgr:IsJoin()
	if result then
		CorpsMgr.LoadViewInfo()
	end
end

function CorpsMgr.TryToQuitCorps(  )
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.QuitCorps
	CorpsMgr.dataMgr:RequestQuit(CorpsMgr.netId)
end

function CorpsMgr.QuitCorps(  )
	local result = CorpsMgr.dataMgr:IsQuit()
	if result then
		CorpsMgr.LoadViewInfo()
	end
end

function CorpsMgr.TryToOpenCorpsOfficerView(  )
	if not CorpsMgr.networkQueue then
		CorpsMgr.dataMgr = require("src.app.corps.data.CorpsData").new()
		CorpsMgr.networkQueue,CorpsMgr.netId = CorpsMgr.queMgr.GetNetWorkQue()
	end
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.OpenCorpsOfficerView
	CorpsMgr.dataMgr:RequestLeadInfo(CorpsMgr.netId)
end

function CorpsMgr.OpenCorpsOfficerView(  )
	local data = CorpsMgr.dataMgr:GetLeadInfo()
	if data then
		if not CorpsMgr.view then
			PageMgr.OpenView("src.app.corps.view.CorpsOfficerView", Common.Pack(data),Common.Pack(CorpsMgr))
		else
			Utils.Delay(function ( ... )
				if not CorpsMgr.view then
					return
				end
				CorpsMgr.view:UpdateView(data)
			end,1)
		end
	else
		CorpsMgr.Over()
	end
end

function CorpsMgr.TryToApplyCorps(  )
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.ApplyCorps
	CorpsMgr.dataMgr:RequestApply(CorpsMgr.netId)
end

function CorpsMgr.ApplyCorps(  )
	local result = CorpsMgr.dataMgr:IsApplySuc()
	if result then
		CorpsMgr.view:UpdateView(CorpsMgr.dataMgr:GetLeadInfo())
	end
end

function CorpsMgr.TryToGetMemberList( )
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.GetMemberList
	CorpsMgr.dataMgr:RequestMemberList(CorpsMgr.netId)
end

function CorpsMgr.GetMemberList( )
	local list = CorpsMgr.dataMgr:GetMemberList()
	if list then
		CorpsMgr.view:ShowPopView(list)
	end
end

function CorpsMgr.TryToOffField( legionType )
	local requestDatas = {name = "dissappointLeader",["legionType"] = legionType}
	CorpsMgr.dataMgr:SetRequestParams(requestDatas)
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.OffField
	CorpsMgr.dataMgr:RequestOffField(CorpsMgr.netId)
end

function CorpsMgr.OffField(  )
	local result = CorpsMgr.dataMgr:IsOffSuc()
	if result then
		MessageInfo.ShowMsgError("corps_lead_off_field_tip")
		Utils.Delay(function ( ... )
				if not CorpsMgr.view then
					return
				end
				CorpsMgr.view:UpdateView(CorpsMgr.dataMgr:GetLeadInfo())
			end,1)
	end
end

function CorpsMgr.RequestSetCorpsLead( legionType, playerUid )
	local requestDatas = {name = "appointLeader",["legionType"] = legionType,["playerUid"] = playerUid}
	CorpsMgr.dataMgr:SetRequestParams(requestDatas)
	CorpsMgr.networkQueue[#CorpsMgr.networkQueue + 1] = CorpsMgr.SetCorpsLead
	CorpsMgr.dataMgr:RequestSetCorps(CorpsMgr.netId)
end

function CorpsMgr.SetCorpsLead( )
	local result = CorpsMgr.dataMgr:IsSetSuc()
	if result then
		MessageInfo.ShowMsgError("corps_lead_pop_confirm_tip")
		CorpsMgr.TryToOpenCorpsOfficerView()
	end
end

function CorpsMgr.NetWorkDidEnd( net_id )
	if net_id ~= CorpsMgr.netId then
		return
	end
	if CorpsMgr.networkQueue[1] then
        local operate = CorpsMgr.networkQueue[1]
        table.remove(CorpsMgr.networkQueue,1)
        operate()
    end
end

function CorpsMgr.RecvPush( data )
	if not CorpsMgr.view then
		return
	end
	local h_id = data.heroId
	local pros = data.progress
	pros = string.split(pros,"/")
	local cur = tonumber(pros[1])
	if cur == 1 and CorpsMgr.view.tag == 2 and h_id == CorpsMgr.hero_def.champ_id then
		CorpsMgr.RefreshTaskInfo()
	end 
end
