ConfrontationEnterMgr = tableEx("ConfrontationEnterMgr", ConfrontationEnterMgr)

function ConfrontationEnterMgr.Init()
	ConfrontationEnterMgr.queMgr = require "src.app.confrontationEnter.data.ConfrontationNetWorkQue"
end

function ConfrontationEnterMgr.Free()
	ConfrontationEnterMgr.queMgr.Clear()
	ConfrontationEnterMgr.queMgr = nil
end

function ConfrontationEnterMgr.Alloc()
	ConfrontationEnterMgr.dataMgr 	= nil
	ConfrontationEnterMgr.view 		= nil
	ConfrontationEnterMgr.ctrls	  	= {}
	ConfrontationEnterMgr.ctrl 		= nil
end

function ConfrontationEnterMgr.Start(idx)
	idx = idx or 1
	ConfrontationEnterMgr.Alloc()
	ConfrontationEnterMgr.dataMgr = require("src.app.confrontationEnter.data.ConfrontationData").new()
	ConfrontationEnterMgr.view    = require("src.app.confrontationEnter.view.ConfrontationView").new()
	local file_name = {"ConfrontationInviteCtr","ConfrontationInfoCtrl","ConfrontationBattleCtr","ConfrontationRankCtr"}
	for i=1,#file_name do
		ConfrontationEnterMgr.ctrls[i] = require("src.app.confrontationEnter.ctrl."..file_name[i]).new(ConfrontationEnterMgr.view:GetPanel(i - 1))
	end
	ConfrontationEnterMgr.networkQueue,ConfrontationEnterMgr.netId = ConfrontationEnterMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("ConfrontationEnterMgr","confrontation.layout",0,"cross_nation_confrontation")
	ConfrontationEnterMgr.dataMgr:AddJumpLogic()
	ConfrontationEnterMgr.view:InitTab(idx)
end

function ConfrontationEnterMgr.Over()
	if ConfrontationEnterMgr.ctrls then
		for i=1,#ConfrontationEnterMgr.ctrls do
			ConfrontationEnterMgr.ctrls[i]:Over()
		end
	end
	if ConfrontationEnterMgr.view then
		ConfrontationEnterMgr.view:Over()
	end
	if ConfrontationEnterMgr.dataMgr then
		ConfrontationEnterMgr.dataMgr:Over()
	end
	ConfrontationEnterMgr.Alloc()
	ConfrontationEnterMgr.networkQueue = ConfrontationEnterMgr.queMgr.ClearNetWorkQue()
    ConfrontationEnterMgr.netId = -1
end

function ConfrontationEnterMgr.LoadConfrontationInfo( idx )
	local cb = function ( ... )
		ConfrontationEnterMgr.ShowView(idx)
	end
	ConfrontationEnterMgr.networkQueue[#ConfrontationEnterMgr.networkQueue + 1] = cb
	ConfrontationEnterMgr.dataMgr:LoadInfo(ConfrontationEnterMgr.netId)
end

function ConfrontationEnterMgr.ChangeCtrl( idx )
	if ConfrontationEnterMgr.ctrl then
		ConfrontationEnterMgr.ctrl:Over()
	end

	ConfrontationEnterMgr.ctrl = ConfrontationEnterMgr.ctrls[idx]
	ConfrontationEnterMgr.ctrl:Start()
	ConfrontationEnterMgr.view:Start()
end

function ConfrontationEnterMgr.GetConfrontationInfoState(  )
	local data = ConfrontationEnterMgr.GetInfos()
	return data.state
end

function ConfrontationEnterMgr.ShowView( idx )
	local data = ConfrontationEnterMgr.dataMgr:GetInfos()
	if data then
		local temp = ConfrontationEnterMgr.dataMgr:GetJumpLogic()
		if temp and temp ~= idx then
			ConfrontationEnterMgr.view:InitTab(temp)
			return
		end
		ConfrontationEnterMgr.ChangeCtrl(idx)
	end
end

-----------------------invite-----------------------
function ConfrontationEnterMgr.LoadInviteInfo( cb )
	local callBack = function ( ... )
		local data = ConfrontationEnterMgr.dataMgr:GetSubscribeInfos()
		cb(data)
	end
	ConfrontationEnterMgr.networkQueue[#ConfrontationEnterMgr.networkQueue + 1] = callBack
	ConfrontationEnterMgr.dataMgr:LoadSubscribeInfo(ConfrontationEnterMgr.netId)
end

function ConfrontationEnterMgr.TryToSubscribe( cb )
	local callBack = function ( ... )
		local data = ConfrontationEnterMgr.dataMgr:GetSubscribeInfos()
		local sub  = ConfrontationEnterMgr.dataMgr:SubscribeSubEnergy()
		cb(data,sub)
	end
	ConfrontationEnterMgr.networkQueue[#ConfrontationEnterMgr.networkQueue + 1] = callBack
	ConfrontationEnterMgr.dataMgr:RequestSubscribe(ConfrontationEnterMgr.netId)
end

-----------------------match-----------------------
function ConfrontationEnterMgr.LoadMatchInfo( cb )
	local data = ConfrontationEnterMgr.dataMgr:GetMatchInfo()
	cb(data)
end
-----------------------battle-----------------------
function ConfrontationEnterMgr.LoadBattleInfo( cb )
	local data = ConfrontationEnterMgr.dataMgr:GetBattleInfo()
	cb(data)
end


-----------------------rank-----------------------

function ConfrontationEnterMgr.LoadRankInfo( cb )
	local callBack = function ( ... )
		local data = ConfrontationEnterMgr.dataMgr:GetRankInfos()
		cb(data)
	end
	ConfrontationEnterMgr.networkQueue[#ConfrontationEnterMgr.networkQueue + 1] = callBack
	ConfrontationEnterMgr.dataMgr:LoadRankInfo(ConfrontationEnterMgr.netId)
end

function ConfrontationEnterMgr.NetWorkDidEnd( net_id )
	if net_id ~= ConfrontationEnterMgr.netId then
		return
	end
	if ConfrontationEnterMgr.networkQueue[1] then
        local operate = ConfrontationEnterMgr.networkQueue[1]
        table.remove(ConfrontationEnterMgr.networkQueue,1)
        operate()
    end
end

function ConfrontationEnterMgr.EnterConfrontationScene( cross_id )
	PageMgr.EnterScene("CFTScene",{cross_id})
end

function ConfrontationEnterMgr.RecvPush( data )
	if not ConfrontationEnterMgr.view then
		return
	end
	local h_id = data.heroId
	local pros = data.progress
	pros = string.split(pros,"/")
	local cur = tonumber(pros[1])
	if cur == 1 and ConfrontationEnterMgr.view.tag == 2 and h_id == ConfrontationEnterMgr.hero_def.champ_id then
		ConfrontationEnterMgr.RefreshTaskInfo()
	end 
end
