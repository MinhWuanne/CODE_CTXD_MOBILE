GodGeneralsMgr = tableEx("GodGeneralsMgr", GodGeneralsMgr)

function GodGeneralsMgr.Init()
	GodGeneralsMgr.queMgr = require "src.app.god_generals.data.GodGeneralsNetWorkQue"
end

function GodGeneralsMgr.Free()
	GodGeneralsMgr.queMgr.Clear()
	GodGeneralsMgr.queMgr = nil
end

function GodGeneralsMgr.Alloc()
	if GodGeneralsMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(GodGeneralsMgr.layout)
	end
	GodGeneralsMgr.layout  = nil
	GodGeneralsMgr.ui_root = nil
	GodGeneralsMgr.view = nil
end
--
function GodGeneralsMgr.Start(h_id)
	print("GodGeneralsMgr.Start")
	print(h_id)
	GodGeneralsMgr.Alloc()
	GodGeneralsMgr.dataMgr = require("src.app.god_generals.data.GodGeneralsData").new()
	GodGeneralsMgr.view    = require("src.app.god_generals.view.GodGeneralsView").new()
	GodGeneralsMgr.networkQueue,GodGeneralsMgr.netId = GodGeneralsMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("GodGeneralsMgr","god_generals.layout",1,"god_generals")
	GodGeneralsMgr.LoadViewInfo(h_id)
end

function GodGeneralsMgr.Over()
	if GodGeneralsMgr.view then
		GodGeneralsMgr.view:Over()
	end
	GodGeneralsMgr.Alloc()
	GodGeneralsMgr.networkQueue = GodGeneralsMgr.queMgr.ClearNetWorkQue()
    GodGeneralsMgr.netId = -1
end

function GodGeneralsMgr.LoadViewInfo( h_id )
	local cb = GodGeneralsMgr.ShowView
	
	if h_id then
		cb = function  ( ... )
			GodGeneralsMgr.ShowView()
			local data = GodGeneralsMgr.dataMgr:GetListDatas()
			if data then
				local hero_def = nil
				for i=1,#data.hero_infos do
					hero_def = data.hero_infos[i]
					local champ_id = hero_def.champ_id
					if champ_id == h_id then
						break
					end
				end
				GodGeneralsMgr.TryToGetTask( h_id,hero_def )
			end
		end
	end
	GodGeneralsMgr.networkQueue[#GodGeneralsMgr.networkQueue + 1] = cb
	GodGeneralsMgr.dataMgr:LoadListDatas(GodGeneralsMgr.netId)
end

function GodGeneralsMgr.GetDataByIdx( idx )
	return GodGeneralsMgr.dataMgr:GetDataByIdx(idx)
end

function GodGeneralsMgr.ShowView( )
	local data = GodGeneralsMgr.dataMgr:GetListDatas()
	if data then
		GodGeneralsMgr.view:UpdateEnterView(data)
		-- GodGeneralsMgr.view:Start(data)
		-- UITitle.SetTitleText(data.title,TitleType.sp)
	end
end

function GodGeneralsMgr.TryToGetTask( h_id,hero_def )
	local datas = GodGeneralsMgr.dataMgr:GetListDatas()
	local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	local num = datas.playerLvLimit.canHaveNum
	
	if datas.playerLvLimit.playerLv > lv and num <= 1 then
		MessageInfo.ShowMsgError("god_generals_exchange_error_tip9")
		return
	end

	local requestDatas = {name = "getTaskInfo",heroId = h_id}
	GodGeneralsMgr.hero_def = hero_def
	GodGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	GodGeneralsMgr.networkQueue[#GodGeneralsMgr.networkQueue + 1] = GodGeneralsMgr.ShowTaskView
	GodGeneralsMgr.dataMgr:RequestTaskInfo(GodGeneralsMgr.netId)
end

function GodGeneralsMgr.RefreshTaskInfo(  )
	GodGeneralsMgr.networkQueue[#GodGeneralsMgr.networkQueue + 1] = GodGeneralsMgr.ShowTaskView
	GodGeneralsMgr.dataMgr:RequestTaskInfo(GodGeneralsMgr.netId)
end

function GodGeneralsMgr.ShowTaskView( )
	local tasks = GodGeneralsMgr.dataMgr:GetTaskInfo()
	if tasks then
		GodGeneralsMgr.view:UpdateTaskView(tasks,GodGeneralsMgr.hero_def)
	else
		GodGeneralsMgr.hero_def = nil
	end
end

function GodGeneralsMgr.StartDoTask( h_id )
	local requestDatas = {name = "doHeroTask",heroId = h_id}
	GodGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	GodGeneralsMgr.networkQueue[#GodGeneralsMgr.networkQueue + 1] = GodGeneralsMgr.DoTask
	GodGeneralsMgr.dataMgr:RequestStartTask(GodGeneralsMgr.netId)
end

function GodGeneralsMgr.DoTask(  )
	local start = GodGeneralsMgr.dataMgr:IsStart()
	if start then
		local begain = nil
		local layout = wolf.UnitUIMgr:GetUINode(GodGeneralsMgr.view.ui, "Layout")
		begain = require("src.app.nationTaskUI.view.NationTaskBegin").new(layout)
		begain:Start(nil, nil, "god_generals_task_tip3", function ( ... )
			begain:Over()
			GodGeneralsMgr.view:PlayGuide()
		end)
		GodGeneralsMgr.RefreshTaskInfo()
	end
end

function GodGeneralsMgr.LoadSelecltViewInfo(  )
	GodGeneralsMgr.networkQueue[#GodGeneralsMgr.networkQueue + 1] = GodGeneralsMgr.OpenSelectView
	GodGeneralsMgr.dataMgr:RequestExchangeHeros(GodGeneralsMgr.netId)
end

function GodGeneralsMgr.OpenSelectView(  )
	local heros = GodGeneralsMgr.dataMgr:GetExchangeHeros()
	if heros then
		GodGeneralsMgr.view:OpenSelectView(heros)
	end
end

function GodGeneralsMgr.RequestExChangeRedGenerals( c_id,t_id )
	print("GodGeneralsMgr.GetChestRewards")
	local requestDatas = {name = "getRedGenerals",oldHeroId = c_id,newHeroId = t_id}
	GodGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	GodGeneralsMgr.networkQueue[#GodGeneralsMgr.networkQueue + 1] = GodGeneralsMgr.GetRewards
	GodGeneralsMgr.dataMgr:RequestGetRedGenerals(GodGeneralsMgr.netId)
end

function GodGeneralsMgr.GetRewards(  )
	local data = GodGeneralsMgr.dataMgr:GetReward()
	if data then
		-- local view_datas = GodGeneralsMgr.dataMgr:GetListDatas()
		-- GodGeneralsMgr.view:Start(view_datas)
		Utils.ShowRewards(data,function ( ... )
			GodGeneralsMgr.LoadViewInfo()
		end)
		-- print("GetRewards")
	end
end

function GodGeneralsMgr.NetWorkDidEnd( net_id )
	if net_id ~= GodGeneralsMgr.netId then
		return
	end
	if GodGeneralsMgr.networkQueue[1] then
        local operate = GodGeneralsMgr.networkQueue[1]
        table.remove(GodGeneralsMgr.networkQueue,1)
        operate()
    end
end

function GodGeneralsMgr.RecvPush( data )
	if not GodGeneralsMgr.view then
		return
	end
	local h_id = data.heroId
	local pros = data.progress
	pros = string.split(pros,"/")
	local cur = tonumber(pros[1])
	if cur == 1 and GodGeneralsMgr.view.tag == 2 and h_id == GodGeneralsMgr.hero_def.champ_id then
		GodGeneralsMgr.RefreshTaskInfo()
	end 
end
