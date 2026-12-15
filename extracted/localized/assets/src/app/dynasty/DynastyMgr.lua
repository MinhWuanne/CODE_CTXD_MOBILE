DynastyMgr = tableEx("DynastyMgr", DynastyMgr)

function DynastyMgr.Init()
	DynastyMgr.queMgr = require "src.app.dynasty.data.DynastyNetWorkQue"
end

function DynastyMgr.Free()
	DynastyMgr.queMgr.Clear()
	DynastyMgr.queMgr = nil
end

function DynastyMgr.Alloc()
	if DynastyMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(DynastyMgr.layout)
	end
	DynastyMgr.layout  = nil
	DynastyMgr.ui_root = nil
	DynastyMgr.view = nil
end
--
function DynastyMgr.Start(h_id)
	print("DynastyMgr.Start")
	DynastyMgr.Alloc()
	DynastyMgr.dataMgr = require("src.app.dynasty.data.DynastyData").new()
	DynastyMgr.view    = require("src.app.dynasty.view.DynastyView").new()
	DynastyMgr.networkQueue,DynastyMgr.netId = DynastyMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("DynastyMgr","stargazing.layout",0,"nation_dynasty_stargazing")
	DynastyMgr.LoadViewInfo(h_id)
end

function DynastyMgr.Over()
	if DynastyMgr.view then
		DynastyMgr.view:Over()
	end
	DynastyMgr.Alloc()
	DynastyMgr.networkQueue = DynastyMgr.queMgr.ClearNetWorkQue()
    DynastyMgr.netId = -1
end

function DynastyMgr.LoadViewInfo( h_id )
	local cb = DynastyMgr.ShowView
	
	DynastyMgr.networkQueue[#DynastyMgr.networkQueue + 1] = cb
	DynastyMgr.dataMgr:LoadListDatas(DynastyMgr.netId)
end

function DynastyMgr.GetDataByIdx( idx )
	return DynastyMgr.dataMgr:GetDataByIdx(idx)
end

function DynastyMgr.ShowView( )
	local data = DynastyMgr.dataMgr:GetListDatas()
	if data then
		DynastyMgr.view:UpdateMainView(data)
		-- DynastyMgr.view:Start(data)
		-- UITitle.SetTitleText(data.title,TitleType.sp)
	end
end

function DynastyMgr.TryToGetTalentInfo( section )

	local requestDatas = {name = "getTalentInfo",["section"] = section}
	DynastyMgr.dataMgr:SetRequestParams(requestDatas)
	DynastyMgr.networkQueue[#DynastyMgr.networkQueue + 1] = DynastyMgr.ShowTalentInfoView
	DynastyMgr.dataMgr:RequestTalentInfo(DynastyMgr.netId)
end

-- function DynastyMgr.aaaa(  )
-- 	DynastyMgr.networkQueue[#DynastyMgr.networkQueue + 1] = DynastyMgr.ShowTaskView
-- 	DynastyMgr.dataMgr:RequestTaskInfo(DynastyMgr.netId)
-- end

function DynastyMgr.ShowTalentInfoView( )
	local data = DynastyMgr.dataMgr:GetTalentData()
	if data then
		DynastyMgr.view:OpenSelectView(data)
	end
end

function DynastyMgr.LoadSelecltViewInfo(  )
	DynastyMgr.networkQueue[#DynastyMgr.networkQueue + 1] = DynastyMgr.OpenSelectView
	DynastyMgr.dataMgr:RequestExchangeHeros(DynastyMgr.netId)
end

function DynastyMgr.OpenSelectView(  )
	local heros = DynastyMgr.dataMgr:GetExchangeHeros()
	if heros then
		DynastyMgr.view:OpenSelectView(heros)
	end
end

function DynastyMgr.RequestUseTalent(  tid )
	print("DynastyMgr.GetChestRewards")
	local requestDatas = {name = "useTalent",talentId = tid}
	DynastyMgr.dataMgr:SetRequestParams(requestDatas)
	DynastyMgr.networkQueue[#DynastyMgr.networkQueue + 1] = DynastyMgr.UesedTalent
	DynastyMgr.dataMgr:RequestUseTalent(DynastyMgr.netId)
end

function DynastyMgr.UesedTalent( )
	local suc = DynastyMgr.dataMgr:GetUseResults()
	if suc then
		PageMgr.CloseView()
		MessageInfo.ShowMsgError("nation_dynasty_stargazing_list_select_tip")
		DynastyMgr.LoadViewInfo()
	end
end

function DynastyMgr.TryToLoadRewardList( )
	DynastyMgr.networkQueue[#DynastyMgr.networkQueue + 1] = DynastyMgr.ShowRewardView
	DynastyMgr.dataMgr:RequestRewardList(DynastyMgr.netId)
end

function DynastyMgr.ShowRewardView(  )
	local list = DynastyMgr.dataMgr:GetRewardList()
	if list then
		if DynastyMgr.reward_view then
			DynastyMgr.reward_view:UpdateUI(list)
		else
			DynastyMgr.view:ShowRewardView(list)
		end
	end
end

function DynastyMgr.RequestReward( section, star )
	local requestDatas = {name = "reward",["section"] = section, ["star"] = star}
	DynastyMgr.dataMgr:SetRequestParams(requestDatas)
	DynastyMgr.networkQueue[#DynastyMgr.networkQueue + 1] = DynastyMgr.GetRewards
	DynastyMgr.dataMgr:RequestReward(DynastyMgr.netId)
end

function DynastyMgr.GetRewards(  )
	local data = DynastyMgr.dataMgr:GetReward()
	if data then
		Utils.ShowRewards(data,function ( ... )
			DynastyMgr.TryToLoadRewardList()
		end)
	end
end

function DynastyMgr.NetWorkDidEnd( net_id )
	if net_id ~= DynastyMgr.netId then
		return
	end
	if DynastyMgr.networkQueue[1] then
        local operate = DynastyMgr.networkQueue[1]
        table.remove(DynastyMgr.networkQueue,1)
        operate()
    end
end

function DynastyMgr.RecvPush( data )
	if not DynastyMgr.view then
		return
	end
	local h_id = data.heroId
	local pros = data.progress
	pros = string.split(pros,"/")
	local cur = tonumber(pros[1])
	if cur == 1 and DynastyMgr.view.tag == 2 and h_id == DynastyMgr.hero_def.champ_id then
		DynastyMgr.RefreshTaskInfo()
	end 
end
