ReturnMgr = tableEx("ReturnMgr",ReturnMgr)

function ReturnMgr.Init(  )
	-- body
end

function ReturnMgr.Free( ... )
	-- body
end

function ReturnMgr.Start( )
	ReturnMgr.operationQueue = {}
	ReturnMgr.dataMgr = require("src.app.return_act.model.ReturnData").new()
	ReturnMgr.view = require("src.app.return_act.view.ReturnView").new()
	UITitle.SetTitle("ReturnMgr","return.layout",0,"title_return")
	ReturnMgr.view:Start()
end

function ReturnMgr.Over( )
	ReturnMgr.operationQueue = {}
	if ReturnMgr.view then
		ReturnMgr.view:Over()
	end
	ReturnMgr.view = nil
	ReturnMgr.dataMgr = nil
end

function ReturnMgr.LoadViewInfo( idx )

	if idx == 0 then
		ReturnMgr.dataMgr:LoadBattleInfo()
		ReturnMgr.operationQueue[#ReturnMgr.operationQueue + 1] = function ( ... )
			ReturnMgr.UpdateView(idx)
		end
		return
	end
	local requestData = {name = "getInfo",type = idx - 1}
    ReturnMgr.dataMgr:SetRequestParams(requestData)

	ReturnMgr.operationQueue[#ReturnMgr.operationQueue + 1] = function ( ... )
		ReturnMgr.UpdateView(idx)
	end
	ReturnMgr.dataMgr:LoadActInfo()
end

function ReturnMgr.UpdateView( idx )
	local data = ReturnMgr.dataMgr:GetInfo()
	if data then
		ReturnMgr.view:UpdateView(data,idx)
	end
end

function ReturnMgr.TryToShowBattleRewardView( rewards )
	ReturnMgr.dataMgr:SetRewards(rewards)
	ReturnMgr.dataMgr:TryToRecvBattleRwd()
	ReturnMgr.operationQueue[#ReturnMgr.operationQueue + 1] = ReturnMgr.ShowReward
end


function ReturnMgr.TryToShowRewardView( id,idx,selects,rewards )
	selects = selects or {}
	selects = table.concat(selects,",")
	ReturnMgr.dataMgr:SetRewards(rewards)
	idx = idx - 1
	local requestData = {name = "getRewards",taskId = id, type = idx,args = selects}
    ReturnMgr.dataMgr:SetRequestParams(requestData)

	ReturnMgr.operationQueue[#ReturnMgr.operationQueue + 1] = ReturnMgr.ShowReward
	ReturnMgr.dataMgr:TryToGetRewards()
end

function ReturnMgr.ShowReward(  )
	local get = ReturnMgr.dataMgr:IsGet()
	if get then
		Utils.ShowRewards(ReturnMgr.dataMgr:GetRewards())
		ReturnMgr.LoadViewInfo( ReturnMgr.view.select )
	end
end

function ReturnMgr.TryToBuyItem ( taskId,idx,rewards )
	idx = idx - 1
	ReturnMgr.dataMgr:SetRewards(rewards)
	local requestData = {name = "buyDiscount",taskId = taskId, type = idx}
    ReturnMgr.dataMgr:SetRequestParams(requestData)
    ReturnMgr.operationQueue[#ReturnMgr.operationQueue + 1] = ReturnMgr.BuyItem
	ReturnMgr.dataMgr:TryToBuyItem()
end

function ReturnMgr.BuyItem( )
	local info = ReturnMgr.dataMgr:GetBuyInfo()
	
	if info then
		Utils.ShowRewards(ReturnMgr.dataMgr:GetRewards())
		ReturnMgr.view:UpdateView(info)
	end
end

function ReturnMgr.NetWorkDidFinish(  )
	local operate = ReturnMgr.operationQueue[1]
	if operate then
		table.remove(ReturnMgr.operationQueue,1)
        operate()
	end
end

