GeneralsConversionDarkgoldMgr = tableEx("GeneralsConversionDarkgoldMgr", GeneralsConversionDarkgoldMgr)

function GeneralsConversionDarkgoldMgr.Init()
	GeneralsConversionDarkgoldMgr.queMgr = require "src.app.generalsConversionDarkgold.data.GeneralsConversionDarkgoldNetWorkQue" --kzp
end

function GeneralsConversionDarkgoldMgr.Free()
	GeneralsConversionDarkgoldMgr.queMgr.Clear()
	GeneralsConversionDarkgoldMgr.queMgr = nil
end

function GeneralsConversionDarkgoldMgr.Alloc()
	if GeneralsConversionDarkgoldMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(GeneralsConversionDarkgoldMgr.layout)
	end
	GeneralsConversionDarkgoldMgr.layout  = nil
	GeneralsConversionDarkgoldMgr.ui_root = nil
	GeneralsConversionDarkgoldMgr.view = nil
end
--
function GeneralsConversionDarkgoldMgr.Start(type,h_id)
	--print("GeneralsConversionDarkgoldMgr.Start")
	--print(h_id)
	GeneralsConversionDarkgoldMgr.type = type or 1

    --print( "GeneralsConversionDarkgoldMgr.type  == " .. GeneralsConversionDarkgoldMgr.type )

	GeneralsConversionDarkgoldMgr.Alloc()
	GeneralsConversionDarkgoldMgr.dataMgr = require("src.app.generalsConversionDarkgold.data.GeneralsConversionDarkgoldData").new(type)
	GeneralsConversionDarkgoldMgr.view    = require("src.app.generalsConversionDarkgold.view.GeneralsConversionDarkgoldView").new(type)
	GeneralsConversionDarkgoldMgr.networkQueue,GeneralsConversionDarkgoldMgr.netId = GeneralsConversionDarkgoldMgr.queMgr.GetNetWorkQue()
	local titile = "red_generals"
	if type == GeneralsEnterMgr.EnterType.Gold then
		titile = "god_generals"
	elseif type == GeneralsEnterMgr.EnterType.Platinum then
		titile = "platinum_generals"
    elseif GeneralsEnterMgr.EnterType.Platinum1 == type then
        titile = "newgod_generals"
	end

	UITitle.SetTitle("GeneralsConversionDarkgoldMgr","god_generals.layout",1,titile)
    --print( "GeneralsConversionDarkgoldMgr.LoadViewInfo(h_id) before " )
    --print( h_id )
	GeneralsConversionDarkgoldMgr.LoadViewInfo(h_id)
end

function GeneralsConversionDarkgoldMgr.Quit()
	MessageInfo.ShowMsgError("generals_enter_exchange7_er")
	PageMgr.CloseMgr()
end

function GeneralsConversionDarkgoldMgr.Over()
	if GeneralsConversionDarkgoldMgr.view then
		GeneralsConversionDarkgoldMgr.view:Over()
	end
	GeneralsConversionDarkgoldMgr.Alloc()
	GeneralsConversionDarkgoldMgr.networkQueue = GeneralsConversionDarkgoldMgr.queMgr.ClearNetWorkQue()
    GeneralsConversionDarkgoldMgr.netId = -1
end

function GeneralsConversionDarkgoldMgr.LoadViewInfo( h_id )
	--print( "GeneralsConversionDarkgoldMgr.LoadViewInfo" )
    --print( h_id )
    local cb = GeneralsConversionDarkgoldMgr.ShowView
	
	if h_id then
		cb = function  ( ... )
			GeneralsConversionDarkgoldMgr.ShowView()
			local data = GeneralsConversionDarkgoldMgr.dataMgr:GetListDatas()
			if data then
				local hero_def = nil
				for i=1,#data.hero_infos do
					hero_def = data.hero_infos[i]
					local champ_id = hero_def.champ_id
					if champ_id == h_id then
						break
					end
				end
				GeneralsConversionDarkgoldMgr.TryToGetTask( h_id,hero_def )
			end
		end
	end
	GeneralsConversionDarkgoldMgr.networkQueue[#GeneralsConversionDarkgoldMgr.networkQueue + 1] = cb
	GeneralsConversionDarkgoldMgr.dataMgr:LoadListDatas(GeneralsConversionDarkgoldMgr.netId)
end

function GeneralsConversionDarkgoldMgr.GetDataByIdx( idx )
	return GeneralsConversionDarkgoldMgr.dataMgr:GetDataByIdx(idx)
end

function GeneralsConversionDarkgoldMgr.ShowView( )
    local data = GeneralsConversionDarkgoldMgr.dataMgr:GetListDatas()
    --print( "GeneralsConversionDarkgoldMgr.ShowView" )
    --print( data )
    --clog()
	if data then
		GeneralsConversionDarkgoldMgr.view:UpdateEnterView(data)
		-- GeneralsConversionDarkgoldMgr.view:Start(data)
		-- UITitle.SetTitleText(data.title,TitleType.sp)
	end
end

function GeneralsConversionDarkgoldMgr.TryToGetTask( h_id,hero_def )
	--print( "----------------------------------GeneralsConversionDarkgoldMgr.TryToGetTask" )
    --print( h_id )
    --print( hero_def )

    local datas = GeneralsConversionDarkgoldMgr.dataMgr:GetListDatas()
	local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	local num = datas.playerLvLimit.canHaveNum
	
	if datas.playerLvLimit.playerLv > lv and num <= 1 then
		MessageInfo.ShowMsgError("god_generals_exchange_error_tip9")
		return
	end

	local requestDatas = {name = "getTaskInfo",heroId = h_id}
    --print( "gggggggggggggggggggggggggggggggggggg" )
    --print( requestDatas )

	GeneralsConversionDarkgoldMgr.hero_def = hero_def
	GeneralsConversionDarkgoldMgr.dataMgr:SetRequestParams(requestDatas)
	GeneralsConversionDarkgoldMgr.networkQueue[#GeneralsConversionDarkgoldMgr.networkQueue + 1] = GeneralsConversionDarkgoldMgr.ShowTaskView
	GeneralsConversionDarkgoldMgr.dataMgr:RequestTaskInfo(GeneralsConversionDarkgoldMgr.netId)
end

function GeneralsConversionDarkgoldMgr.RefreshTaskInfo(  )
	GeneralsConversionDarkgoldMgr.networkQueue[#GeneralsConversionDarkgoldMgr.networkQueue + 1] = GeneralsConversionDarkgoldMgr.ShowTaskView
	GeneralsConversionDarkgoldMgr.dataMgr:RequestTaskInfo(GeneralsConversionDarkgoldMgr.netId)
end

function GeneralsConversionDarkgoldMgr.ShowTaskView( )
	local tasks = GeneralsConversionDarkgoldMgr.dataMgr:GetTaskInfo()
	--print( "GeneralsConversionDarkgoldMgr.ShowTaskView ---------------" )
    --print( tasks )
    if tasks then
		GeneralsConversionDarkgoldMgr.view:UpdateTaskView(tasks,GeneralsConversionDarkgoldMgr.hero_def)
	else
		GeneralsConversionDarkgoldMgr.hero_def = nil
	end
end

function GeneralsConversionDarkgoldMgr.StartDoTask( h_id )
	local requestDatas = {name = "doHeroTask",heroId = h_id}
	GeneralsConversionDarkgoldMgr.dataMgr:SetRequestParams(requestDatas)
	GeneralsConversionDarkgoldMgr.networkQueue[#GeneralsConversionDarkgoldMgr.networkQueue + 1] = GeneralsConversionDarkgoldMgr.DoTask
	GeneralsConversionDarkgoldMgr.dataMgr:RequestStartTask(GeneralsConversionDarkgoldMgr.netId)
end

function GeneralsConversionDarkgoldMgr.DoTask(  )
	local start = GeneralsConversionDarkgoldMgr.dataMgr:IsStart()
	if start then
		local begain = nil
		local layout = wolf.UnitUIMgr:GetUINode(GeneralsConversionDarkgoldMgr.view.ui, "Layout")
		begain = require("src.app.nationTaskUI.view.NationTaskBegin").new(layout)
		local title = "god_generals_task_tip3"
		if GeneralsConversionDarkgoldMgr.type == 1 then
			title = "red_generals_task_tip3"
		end
		begain:Start(nil, nil, title, function ( ... )
			begain:Over()
			if GeneralsConversionDarkgoldMgr.view then
				GeneralsConversionDarkgoldMgr.view:PlayGuide()
			end
		end)
		GeneralsConversionDarkgoldMgr.RefreshTaskInfo()
	end
end

function GeneralsConversionDarkgoldMgr.LoadSelecltViewInfo(  )
	GeneralsConversionDarkgoldMgr.networkQueue[#GeneralsConversionDarkgoldMgr.networkQueue + 1] = GeneralsConversionDarkgoldMgr.OpenSelectView
	GeneralsConversionDarkgoldMgr.dataMgr:RequestExchangeHeros(GeneralsConversionDarkgoldMgr.netId)
end

function GeneralsConversionDarkgoldMgr.OpenSelectView(  )
	local heros = GeneralsConversionDarkgoldMgr.dataMgr:GetExchangeHeros()
	if heros then
		GeneralsConversionDarkgoldMgr.view:OpenSelectView(heros)
	end
end

function GeneralsConversionDarkgoldMgr.RequestExChangeRedGenerals( c_id,t_id )
	--print("GeneralsConversionDarkgoldMgr.GetChestRewards")
	local requestDatas = {name = "getRedGenerals",oldHeroId = c_id,newHeroId = t_id}
	GeneralsConversionDarkgoldMgr.dataMgr:SetRequestParams(requestDatas)
	GeneralsConversionDarkgoldMgr.networkQueue[#GeneralsConversionDarkgoldMgr.networkQueue + 1] = GeneralsConversionDarkgoldMgr.GetRewards
	GeneralsConversionDarkgoldMgr.dataMgr:RequestGetRedGenerals(GeneralsConversionDarkgoldMgr.netId)
end

function GeneralsConversionDarkgoldMgr.GetRewards(  )
	local data = GeneralsConversionDarkgoldMgr.dataMgr:GetReward()
	if data then
		-- local view_datas = GeneralsConversionDarkgoldMgr.dataMgr:GetListDatas()
		-- GeneralsConversionDarkgoldMgr.view:Start(view_datas)
		Utils.ShowRewards(data,function ( ... )
			GeneralsConversionDarkgoldMgr.exchange = true
			GeneralsConversionDarkgoldMgr.LoadViewInfo()
		end)
		-- print("GetRewards")
	end
end

function GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id )
	if net_id ~= GeneralsConversionDarkgoldMgr.netId then
		return
	end

    --print( "GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id ) ====" )
    --print( GeneralsConversionDarkgoldMgr.networkQueue[1] )
	if GeneralsConversionDarkgoldMgr.networkQueue[1] then
        local operate = GeneralsConversionDarkgoldMgr.networkQueue[1]
        table.remove(GeneralsConversionDarkgoldMgr.networkQueue,1)
        operate()
    end
end

function GeneralsConversionDarkgoldMgr.RecvPush( data )
	if not GeneralsConversionDarkgoldMgr.view then
		return
	end
	local h_id = data.heroId
	local pros = data.progress
	pros = string.split(pros,"/")
	local cur = tonumber(pros[1])
	if cur == 1 and GeneralsConversionDarkgoldMgr.view.tag == 2 and h_id == GeneralsConversionDarkgoldMgr.hero_def.champ_id then
		GeneralsConversionDarkgoldMgr.RefreshTaskInfo()
	end 
end
