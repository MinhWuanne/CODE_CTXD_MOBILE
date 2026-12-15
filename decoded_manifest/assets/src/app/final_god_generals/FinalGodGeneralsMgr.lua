FinalGodGeneralsMgr = tableEx("FinalGodGeneralsMgr", FinalGodGeneralsMgr)
FinalGodGeneralsMgr.EnterViewType = {Enter = 0, Exchange = 3, Inherit = -3}

function FinalGodGeneralsMgr.Init()
	FinalGodGeneralsMgr.queMgr = require "src.app.final_god_generals.data.FinalGodGeneralsNetWorkQue"
end

function FinalGodGeneralsMgr.Free()
	FinalGodGeneralsMgr.queMgr.Clear()
	FinalGodGeneralsMgr.queMgr = nil
end

function FinalGodGeneralsMgr.Alloc()
	if FinalGodGeneralsMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(FinalGodGeneralsMgr.layout)
	end
	FinalGodGeneralsMgr.layout  = nil
	FinalGodGeneralsMgr.ui_root = nil
	FinalGodGeneralsMgr.enter_view = nil
	FinalGodGeneralsMgr.view_type = nil
end
--
function FinalGodGeneralsMgr.Start(type)
	FinalGodGeneralsMgr.Alloc()
	FinalGodGeneralsMgr.view_type = type
	FinalGodGeneralsMgr.dataMgr = require("src.app.final_god_generals.data.FinalGodGeneralsData").new(type)
	FinalGodGeneralsMgr.enter_view = require("src.app.final_god_generals.view.FinalGodGeneralsEnterView").new()

	if FinalGodGeneralsMgr.view_type == FinalGodGeneralsMgr.EnterViewType.Exchange then
		FinalGodGeneralsMgr.task_view = require("src.app.final_god_generals.view.FinalGodGeneralsExchangeView").new(FinalGodGeneralsMgr.enter_view.panel_task)
	else
		FinalGodGeneralsMgr.task_view = require("src.app.final_god_generals.view.FinalGodGeneralsInheritView").new(FinalGodGeneralsMgr.enter_view.panel_task)
	end

	FinalGodGeneralsMgr.networkQueue,FinalGodGeneralsMgr.netId = FinalGodGeneralsMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("FinalGodGeneralsMgr","god_generals.layout",1,"final_god_generals")

	FinalGodGeneralsMgr.LoadViewInfo()
end

function FinalGodGeneralsMgr.Over()
	if FinalGodGeneralsMgr.enter_view then
		FinalGodGeneralsMgr.enter_view:Over()
	end
	FinalGodGeneralsMgr.Alloc()
	FinalGodGeneralsMgr.networkQueue = FinalGodGeneralsMgr.queMgr.ClearNetWorkQue()
    FinalGodGeneralsMgr.netId = -1
end

function FinalGodGeneralsMgr.LoadViewInfo()
	FinalGodGeneralsMgr.networkQueue[#FinalGodGeneralsMgr.networkQueue + 1] = FinalGodGeneralsMgr.ShowView
	FinalGodGeneralsMgr.dataMgr:LoadListDatas(FinalGodGeneralsMgr.netId)
end

function FinalGodGeneralsMgr.GetDataByIdx( idx )
	return FinalGodGeneralsMgr.dataMgr:GetDataByIdx(idx)
end

function FinalGodGeneralsMgr.ShowView()
	local data = FinalGodGeneralsMgr.dataMgr:GetListDatas()
	if data then
		FinalGodGeneralsMgr.enter_view:ShowEnterView(data)
	end
end

function FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
	if net_id ~= FinalGodGeneralsMgr.netId then
		return
	end
	if FinalGodGeneralsMgr.networkQueue[1] then
        local operate = FinalGodGeneralsMgr.networkQueue[1]
        table.remove(FinalGodGeneralsMgr.networkQueue,1)
        operate()
    end
end

function FinalGodGeneralsMgr.TryToGetTask(select_idx)
    local hero_def = FinalGodGeneralsMgr.GetDataByIdx(select_idx)
    if not hero_def.open then
        MessageInfo.ShowMsgError("final_god_generals_exchange_error_tip1")
        return
    end
    if hero_def.recruit then
        MessageInfo.ShowMsgError("red_generals_btn_tip")
        return
    end

	local requestDatas = {name = "getTaskInfo",champId = hero_def.champ_id}
	FinalGodGeneralsMgr.hero_def = hero_def
	FinalGodGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	FinalGodGeneralsMgr.networkQueue[#FinalGodGeneralsMgr.networkQueue + 1] = FinalGodGeneralsMgr.ShowTaskView
	FinalGodGeneralsMgr.dataMgr:RequestTaskInfo(FinalGodGeneralsMgr.netId)
end

function FinalGodGeneralsMgr.ShowTaskView( )
	local tasks = FinalGodGeneralsMgr.dataMgr:GetTaskInfo()
	if tasks then
        FinalGodGeneralsMgr.enter_view:ShowTaskView()
        FinalGodGeneralsMgr.task_view:LoadViewInfo(tasks, FinalGodGeneralsMgr.hero_def)
	else
		FinalGodGeneralsMgr.hero_def = nil
	end
end

function FinalGodGeneralsMgr:ShowRuleView()
    PageMgr.OpenView("src.app.final_god_generals.view.FinalGodGeneralsRule",nil,{FinalGodGeneralsMgr.enter_view.panel_rule})
end

function FinalGodGeneralsMgr.LoadSelecltViewInfo(  )
	local requestDatas = {name = "getCanInheritGenerals", champId = FinalGodGeneralsMgr.hero_def.champ_id}
	FinalGodGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	FinalGodGeneralsMgr.networkQueue[#FinalGodGeneralsMgr.networkQueue + 1] = FinalGodGeneralsMgr.OpenSelectView
	FinalGodGeneralsMgr.dataMgr:RequestCanInheritGenerals(FinalGodGeneralsMgr.netId)
end

function FinalGodGeneralsMgr.OpenSelectView()
	local data = FinalGodGeneralsMgr.dataMgr:getCanInheritGenerals()
	if data then
	    if #data == 0 then
    		MessageInfo.ShowMsgError("final_god_generals_exchange_error_tip2")
    		return
		end

	    PageMgr.OpenView("src.app.final_god_generals.view.FinalGodGeneralsSelectView", Common.Pack(data),{FinalGodGeneralsMgr.enter_view.panel_hero,function ( data )
	        FinalGodGeneralsMgr.task_view:SelectHeroCallBack(data)
	    end})
	end
end

function FinalGodGeneralsMgr.StartDoTask( h_id )
	local requestDatas = {name = "doHeroTask",champId = h_id}
	FinalGodGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	FinalGodGeneralsMgr.networkQueue[#FinalGodGeneralsMgr.networkQueue + 1] = FinalGodGeneralsMgr.DoTask
	FinalGodGeneralsMgr.dataMgr:RequestStartTask(FinalGodGeneralsMgr.netId)
end

function FinalGodGeneralsMgr.DoTask(  )
	local start = FinalGodGeneralsMgr.dataMgr:IsStart()
	if start then
		local begain = nil
		local layout = wolf.UnitUIMgr:GetUINode(FinalGodGeneralsMgr.enter_view.ui, "Layout")
		begain = require("src.app.nationTaskUI.view.NationTaskBegin").new(layout)
		begain:Start(nil, nil, "final_god_generals_task_tip", function ( ... )
			begain:Over()
		end, 999)
		FinalGodGeneralsMgr.RefreshTaskInfo()
	end
end

function FinalGodGeneralsMgr.RefreshTaskInfo(  )
	FinalGodGeneralsMgr.networkQueue[#FinalGodGeneralsMgr.networkQueue + 1] = FinalGodGeneralsMgr.ShowTaskView
	FinalGodGeneralsMgr.dataMgr:RequestTaskInfo(FinalGodGeneralsMgr.netId)
end

function FinalGodGeneralsMgr.RequestExChangeGenerals(new_id, old_id)
	local requestDatas = {name = "toExchangeGenerals"}
	if old_id == nil then
		requestDatas.champId = new_id
	else
		requestDatas.oldChampId = old_id
		requestDatas.newChampId = new_id
	end

	FinalGodGeneralsMgr.dataMgr:SetRequestParams(requestDatas)
	FinalGodGeneralsMgr.networkQueue[#FinalGodGeneralsMgr.networkQueue + 1] = FinalGodGeneralsMgr.GetRewards
	FinalGodGeneralsMgr.dataMgr:RequestExChangeGenerals(FinalGodGeneralsMgr.netId)
end

function FinalGodGeneralsMgr.GetRewards(  )
	local data = FinalGodGeneralsMgr.dataMgr:GetReward()
	if data then
		Utils.ShowRewards(data,function ( ... )
			FinalGodGeneralsMgr.LoadViewInfo()
		end)
	end
end