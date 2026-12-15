RedGeneralsMgr = tableEx("RedGeneralsMgr", RedGeneralsMgr)

function RedGeneralsMgr.Init()
	RedGeneralsMgr.queMgr = require "src.app.red_generals.data.RedGeneralsNetWorkQue"
end

function RedGeneralsMgr.Free()
	RedGeneralsMgr.queMgr.Clear()
	RedGeneralsMgr.queMgr = nil
end

function RedGeneralsMgr.Alloc()
	if RedGeneralsMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(RedGeneralsMgr.layout)
	end
	RedGeneralsMgr.layout  = nil
	RedGeneralsMgr.ui_root = nil
	RedGeneralsMgr.view = nil
end

function RedGeneralsMgr.Start(h_id)
	print("RedGeneralsMgr.Start")
	print(h_id)
	RedGeneralsMgr.Alloc()
	RedGeneralsMgr.dataMgr = require("src.app.red_generals.data.RedGeneralsData").new()
	RedGeneralsMgr.view    = require("src.app.red_generals.view.RedGeneralsView").new()
	RedGeneralsMgr.networkQueue,RedGeneralsMgr.netId = RedGeneralsMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("RedGeneralsMgr","red_hero.layout",1,"red_generals")
	RedGeneralsMgr.LoadViewInfo(h_id)
end

function RedGeneralsMgr.Over()
	if RedGeneralsMgr.view then
		RedGeneralsMgr.view:Over()
	end
	RedGeneralsMgr.Alloc()
	RedGeneralsMgr.networkQueue = RedGeneralsMgr.queMgr.ClearNetWorkQue()
    RedGeneralsMgr.netId = -1
end

function RedGeneralsMgr.LoadViewInfo( h_id )
	local cb = RedGeneralsMgr.ShowView
	
	if h_id then
		cb = function  ( ... )
			RedGeneralsMgr.ShowView()
			local data = RedGeneralsMgr.dataMgr:GetListDatas()
			if data then
				local hero_def = nil
				for i=1,#data.hero_infos do
					hero_def = data.hero_infos[i]
					local champ_id = hero_def.champ_id
					if champ_id == h_id then
						break
					end
				end
				RedGeneralsMgr.TryToGetTask( h_id,hero_def )
			end
		end
	end
	RedGeneralsMgr.networkQueue[#RedGeneralsMgr.networkQueue + 1] = cb
	RedGeneralsMgr.dataMgr:LoadListDatas(RedGeneralsMgr.netId)
end

function RedGeneralsMgr.GetDataByIdx( idx )
	return RedGeneralsMgr.dataMgr:GetDataByIdx(idx)
end

function RedGeneralsMgr.ShowView( )
	local data = RedGeneralsMgr.dataMgr:GetListDatas()
	if data then
		RedGeneralsMgr.view:UpdateEnterView(data)
		-- RedGeneralsMgr.view:Start(data)
		-- UITitle.SetTitleText(data.title,TitleType.sp)
	end
end

function RedGeneralsMgr.TryToGetTask( h_id,hero_def )
	local datas = RedGeneralsMgr.dataMgr:GetListDatas()
	local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	local num = datas.playerLvLimit.canHaveNum
	
	if datas.playerLvLimit.playerLv > lv and num <= 1 then
		MessageInfo.ShowMsgError("red_generals_exchange_error_tip9")
		return
	end

	local requestDatas = {name = "getTaskInfo",heroId = h_id}
	RedGeneralsMgr.hero_def = hero_def
	RedGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	RedGeneralsMgr.networkQueue[#RedGeneralsMgr.networkQueue + 1] = RedGeneralsMgr.ShowTaskView
	RedGeneralsMgr.dataMgr:RequestTaskInfo(RedGeneralsMgr.netId)
end

function RedGeneralsMgr.RefreshTaskInfo(  )
	RedGeneralsMgr.networkQueue[#RedGeneralsMgr.networkQueue + 1] = RedGeneralsMgr.ShowTaskView
	RedGeneralsMgr.dataMgr:RequestTaskInfo(RedGeneralsMgr.netId)
end

function RedGeneralsMgr.ShowTaskView( )
	local tasks = RedGeneralsMgr.dataMgr:GetTaskInfo()
	if tasks then
		RedGeneralsMgr.view:UpdateTaskView(tasks,RedGeneralsMgr.hero_def)
	else
		RedGeneralsMgr.hero_def = nil
	end
end

function RedGeneralsMgr.StartDoTask( h_id )
	local requestDatas = {name = "doHeroTask",heroId = h_id}
	RedGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	RedGeneralsMgr.networkQueue[#RedGeneralsMgr.networkQueue + 1] = RedGeneralsMgr.DoTask
	RedGeneralsMgr.dataMgr:RequestStartTask(RedGeneralsMgr.netId)
end

function RedGeneralsMgr.DoTask(  )
	local start = RedGeneralsMgr.dataMgr:IsStart()
	if start then
		local begain = nil
		local layout = wolf.UnitUIMgr:GetUINode(RedGeneralsMgr.view.ui, "Layout")
		begain = require("src.app.nationTaskUI.view.NationTaskBegin").new(layout)
		begain:Start(nil, nil, "red_generals_task_tip3", function ( ... )
			begain:Over()
			RedGeneralsMgr.view:PlayGuide()
		end)
		RedGeneralsMgr.RefreshTaskInfo()
	end
end

function RedGeneralsMgr.LoadSelecltViewInfo(  )
	RedGeneralsMgr.networkQueue[#RedGeneralsMgr.networkQueue + 1] = RedGeneralsMgr.OpenSelectView
	RedGeneralsMgr.dataMgr:RequestExchangeHeros(RedGeneralsMgr.netId)
end

function RedGeneralsMgr.OpenSelectView(  )
	local heros = RedGeneralsMgr.dataMgr:GetExchangeHeros()
	if heros then
		RedGeneralsMgr.view:OpenSelectView(heros)
	end
end

function RedGeneralsMgr.RequestExChangeRedGenerals( c_id,t_id )
	print("RedGeneralsMgr.GetChestRewards")
	local requestDatas = {name = "getRedGenerals",oldHeroId = c_id,newHeroId = t_id}
	RedGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	RedGeneralsMgr.networkQueue[#RedGeneralsMgr.networkQueue + 1] = RedGeneralsMgr.GetRewards
	RedGeneralsMgr.dataMgr:RequestGetRedGenerals(RedGeneralsMgr.netId)
end

function RedGeneralsMgr.GetRewards(  )
	local data = RedGeneralsMgr.dataMgr:GetReward()
	if data then
		-- local view_datas = RedGeneralsMgr.dataMgr:GetListDatas()
		-- RedGeneralsMgr.view:Start(view_datas)
		Utils.ShowRewards(data,function ( ... )
			RedGeneralsMgr.LoadViewInfo()
		end)
		-- print("GetRewards")
	end
end

function RedGeneralsMgr.NetWorkDidEnd( net_id )
	if net_id ~= RedGeneralsMgr.netId then
		return
	end
	if RedGeneralsMgr.networkQueue[1] then
        local operate = RedGeneralsMgr.networkQueue[1]
        table.remove(RedGeneralsMgr.networkQueue,1)
        operate()
    end
end

function RedGeneralsMgr.RecvPush( data )
	if not RedGeneralsMgr.view then
		return
	end
	local h_id = data.heroId
	local pros = data.progress
	pros = string.split(pros,"/")
	local cur = tonumber(pros[1])
	if cur == 1 and RedGeneralsMgr.view.tag == 2 and h_id == RedGeneralsMgr.hero_def.champ_id then
		RedGeneralsMgr.RefreshTaskInfo()
	end 
end
