GeneralsConversionMgr = tableEx("GeneralsConversionMgr", GeneralsConversionMgr)

function GeneralsConversionMgr.Init()
	GeneralsConversionMgr.queMgr = require "src.app.generalsConversion.data.GeneralsConversionNetWorkQue"
end

function GeneralsConversionMgr.Free()
	GeneralsConversionMgr.queMgr.Clear()
	GeneralsConversionMgr.queMgr = nil
end

function GeneralsConversionMgr.Alloc()
	if GeneralsConversionMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(GeneralsConversionMgr.layout)
	end
	GeneralsConversionMgr.layout  = nil
	GeneralsConversionMgr.ui_root = nil
	GeneralsConversionMgr.view = nil
end
--
function GeneralsConversionMgr.Start(type,h_id)
	print("GeneralsConversionMgr.Start")
	print(h_id)
	GeneralsConversionMgr.type = type or 1
	GeneralsConversionMgr.Alloc()
	GeneralsConversionMgr.dataMgr = require("src.app.generalsConversion.data.GeneralsConversionData").new(type)
	GeneralsConversionMgr.view    = require("src.app.generalsConversion.view.GeneralsConversionView").new(type)
	GeneralsConversionMgr.networkQueue,GeneralsConversionMgr.netId = GeneralsConversionMgr.queMgr.GetNetWorkQue()
	local titile = "red_generals"
	if type == GeneralsEnterMgr.EnterType.Gold then
		titile = "god_generals"
	elseif type == GeneralsEnterMgr.EnterType.Platinum then
		titile = "platinum_generals"
	end

	UITitle.SetTitle("GeneralsConversionMgr","god_generals.layout",1,titile)
	GeneralsConversionMgr.LoadViewInfo(h_id)
end

function GeneralsConversionMgr.Quit()
	MessageInfo.ShowMsgError("generals_enter_exchange"..GeneralsConversionMgr.type.."_error")
	PageMgr.CloseMgr()
end

function GeneralsConversionMgr.Over()
	if GeneralsConversionMgr.view then
		GeneralsConversionMgr.view:Over()
	end
	GeneralsConversionMgr.Alloc()
	GeneralsConversionMgr.networkQueue = GeneralsConversionMgr.queMgr.ClearNetWorkQue()
    GeneralsConversionMgr.netId = -1
end

function GeneralsConversionMgr.LoadViewInfo( h_id )
	local cb = GeneralsConversionMgr.ShowView
	
	if h_id then
		cb = function  ( ... )
			GeneralsConversionMgr.ShowView()
			local data = GeneralsConversionMgr.dataMgr:GetListDatas()
			if data then
				local hero_def = nil
				for i=1,#data.hero_infos do
					hero_def = data.hero_infos[i]
					local champ_id = hero_def.champ_id
					if champ_id == h_id then
						break
					end
				end
				GeneralsConversionMgr.TryToGetTask( h_id,hero_def )
			end
		end
	end
	GeneralsConversionMgr.networkQueue[#GeneralsConversionMgr.networkQueue + 1] = cb
	GeneralsConversionMgr.dataMgr:LoadListDatas(GeneralsConversionMgr.netId)
end

function GeneralsConversionMgr.GetDataByIdx( idx )
	return GeneralsConversionMgr.dataMgr:GetDataByIdx(idx)
end

function GeneralsConversionMgr.ShowView( )
	local data = GeneralsConversionMgr.dataMgr:GetListDatas()
	if data then
		GeneralsConversionMgr.view:UpdateEnterView(data)
		-- GeneralsConversionMgr.view:Start(data)
		-- UITitle.SetTitleText(data.title,TitleType.sp)
	end
end

function GeneralsConversionMgr.TryToGetTask( h_id,hero_def )
	local datas = GeneralsConversionMgr.dataMgr:GetListDatas()
	local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	local num = datas.playerLvLimit.canHaveNum
	
	if datas.playerLvLimit.playerLv > lv and num <= 1 then
		MessageInfo.ShowMsgError("god_generals_exchange_error_tip9")
		return
	end

	local requestDatas = {name = "getTaskInfo",heroId = h_id}
	GeneralsConversionMgr.hero_def = hero_def
	GeneralsConversionMgr.dataMgr:SetRequestParams(requestDatas)
	GeneralsConversionMgr.networkQueue[#GeneralsConversionMgr.networkQueue + 1] = GeneralsConversionMgr.ShowTaskView
	GeneralsConversionMgr.dataMgr:RequestTaskInfo(GeneralsConversionMgr.netId)
end

function GeneralsConversionMgr.RefreshTaskInfo(  )
	GeneralsConversionMgr.networkQueue[#GeneralsConversionMgr.networkQueue + 1] = GeneralsConversionMgr.ShowTaskView
	GeneralsConversionMgr.dataMgr:RequestTaskInfo(GeneralsConversionMgr.netId)
end

function GeneralsConversionMgr.ShowTaskView( )
	local tasks = GeneralsConversionMgr.dataMgr:GetTaskInfo()
	if tasks then
		GeneralsConversionMgr.view:UpdateTaskView(tasks,GeneralsConversionMgr.hero_def)
	else
		GeneralsConversionMgr.hero_def = nil
	end
end

function GeneralsConversionMgr.StartDoTask( h_id )
	local requestDatas = {name = "doHeroTask",heroId = h_id}
	GeneralsConversionMgr.dataMgr:SetRequestParams(requestDatas)
	GeneralsConversionMgr.networkQueue[#GeneralsConversionMgr.networkQueue + 1] = GeneralsConversionMgr.DoTask
	GeneralsConversionMgr.dataMgr:RequestStartTask(GeneralsConversionMgr.netId)
end

function GeneralsConversionMgr.DoTask(  )
	local start = GeneralsConversionMgr.dataMgr:IsStart()
	if start then
		local begain = nil
		local layout = wolf.UnitUIMgr:GetUINode(GeneralsConversionMgr.view.ui, "Layout")
		begain = require("src.app.nationTaskUI.view.NationTaskBegin").new(layout)
		local title = "god_generals_task_tip3"
		if GeneralsConversionMgr.type == 1 then
			title = "red_generals_task_tip3"
		end
		begain:Start(nil, nil, title, function ( ... )
			begain:Over()
			if GeneralsConversionMgr.view then
				GeneralsConversionMgr.view:PlayGuide()
			end
		end)
		GeneralsConversionMgr.RefreshTaskInfo()
	end
end

function GeneralsConversionMgr.LoadSelecltViewInfo(  )
	GeneralsConversionMgr.networkQueue[#GeneralsConversionMgr.networkQueue + 1] = GeneralsConversionMgr.OpenSelectView
	GeneralsConversionMgr.dataMgr:RequestExchangeHeros(GeneralsConversionMgr.netId)
end

function GeneralsConversionMgr.OpenSelectView(  )
	local heros = GeneralsConversionMgr.dataMgr:GetExchangeHeros()
	if heros then
		GeneralsConversionMgr.view:OpenSelectView(heros)
	end
end

function GeneralsConversionMgr.RequestExChangeRedGenerals( c_id,t_id )
	print("GeneralsConversionMgr.GetChestRewards")
	local requestDatas = {name = "getRedGenerals",oldHeroId = c_id,newHeroId = t_id}
	GeneralsConversionMgr.dataMgr:SetRequestParams(requestDatas)
	GeneralsConversionMgr.networkQueue[#GeneralsConversionMgr.networkQueue + 1] = GeneralsConversionMgr.GetRewards
	GeneralsConversionMgr.dataMgr:RequestGetRedGenerals(GeneralsConversionMgr.netId)
end

function GeneralsConversionMgr.GetRewards(  )
	local data = GeneralsConversionMgr.dataMgr:GetReward()
	if data then
		-- local view_datas = GeneralsConversionMgr.dataMgr:GetListDatas()
		-- GeneralsConversionMgr.view:Start(view_datas)
		Utils.ShowRewards(data,function ( ... )
			GeneralsConversionMgr.exchange = true
			GeneralsConversionMgr.LoadViewInfo()
		end)
		-- print("GetRewards")
	end
end

function GeneralsConversionMgr.NetWorkDidEnd( net_id )
	if net_id ~= GeneralsConversionMgr.netId then
		return
	end
	if GeneralsConversionMgr.networkQueue[1] then
        local operate = GeneralsConversionMgr.networkQueue[1]
        table.remove(GeneralsConversionMgr.networkQueue,1)
        operate()
    end
end

function GeneralsConversionMgr.RecvPush( data )
	if not GeneralsConversionMgr.view then
		return
	end
	local h_id = data.heroId
	local pros = data.progress
	pros = string.split(pros,"/")
	local cur = tonumber(pros[1])
	if cur == 1 and GeneralsConversionMgr.view.tag == 2 and h_id == GeneralsConversionMgr.hero_def.champ_id then
		GeneralsConversionMgr.RefreshTaskInfo()
	end 
end
