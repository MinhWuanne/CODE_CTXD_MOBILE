CostActRankMgr = tableEx("CostActRankMgr",CostActRankMgr)

function CostActRankMgr.Init(  )
	-- body
end

function CostActRankMgr.Free( ... )
	-- body
end

function CostActRankMgr.Start( activityId,idx )
	CostActRankMgr.operationQueue = {}
	CostActRankMgr.activityId = activityId
	CostActRankMgr.dataMgr = require("src.app.costActRank.model.CostActRankData").new()
	CostActRankMgr.view = require("src.app.costActRank.view.CostActRankView").new()
	UITitle.SetTitle("CampaignEntranceMgr","ui_cost_rank_activity.layout",0,"activity_cost_rank_title")
	CostActRankMgr.LoadCommonInfo()
end

function CostActRankMgr.Over( )
	CostActRankMgr.operationQueue = {}
	if CostActRankMgr.view then
		CostActRankMgr.view:Over()
	end
	CostActRankMgr.view = nil
	CostActRankMgr.dataMgr = nil
end

function CostActRankMgr.LoadCommonInfo( idx )
	local requestData = {name = "getMyRankInfo",activityId = CostActRankMgr.activityId}
    CostActRankMgr.dataMgr:SetRequestParams(requestData)
    CostActRankMgr.operationQueue[#CostActRankMgr.operationQueue + 1] = function ( ... )
    	CostActRankMgr.UpdateCommonInfo()
    	CostActRankMgr.view:Start(idx)
    end
	CostActRankMgr.dataMgr:TryToGetRankCommonInfo()
end

function CostActRankMgr.UpdateCommonInfo(  )
	local info = CostActRankMgr.dataMgr:GetCommonInfo()
	if info then
		CostActRankMgr.view:UpdateScoreAndRank(info.scoreLimit,info.myScore)
	end
end

function CostActRankMgr.LoadViewInfo( idx )
	if idx == 0 then
		CostActRankMgr.TryToShowRankRewardView()
	elseif idx == 1 then
		CostActRankMgr.TryToShowRankView()
	elseif idx == 2 then
		CostActRankMgr.TryToShowScoreRewardView()
	end
end

function CostActRankMgr.TryToGetRankReward( )
	local requestData = {name = "getRankReward",activityId = CostActRankMgr.activityId}
    CostActRankMgr.dataMgr:SetRequestParams(requestData)
    CostActRankMgr.operationQueue[#CostActRankMgr.operationQueue + 1] = CostActRankMgr.GetRankRewards
	CostActRankMgr.dataMgr:TryToGetRewards()
end

function CostActRankMgr.GetRankRewards( )
	local rwds = CostActRankMgr.dataMgr:GetRewards()
	if rwds then
		Utils.ShowRewards(rwds,function ( ... )
			UITitle.SetTitle("CampaignEntranceMgr","ui_cost_rank_activity.layout",0,"activity_cost_rank_title")
		end)
		CostActRankMgr.TryToShowRankRewardView()
	end
end

function CostActRankMgr.GetRewardByIdx( idx )
	return CostActRankMgr.dataMgr:GetRewardByIdx(idx)
end

function CostActRankMgr.TryToShowRankRewardView( )
	CostActRankMgr.dataMgr:SetRewards(rewards)
	local requestData = {name = "getRankInfo",activityId = CostActRankMgr.activityId}
    CostActRankMgr.dataMgr:SetRequestParams(requestData)

	CostActRankMgr.operationQueue[#CostActRankMgr.operationQueue + 1] = CostActRankMgr.ShowRankRewardView
	CostActRankMgr.dataMgr:LoadRankRewardInfo()
end

function CostActRankMgr.ShowRankRewardView(  )
	local info = CostActRankMgr.dataMgr:getRankRewardInfo()
	if info then
		CostActRankMgr.view:ShowRankRewardPanel(info)
	end
end

function CostActRankMgr.TryToShowRankView( )
	local requestData = {name = "getRank",activityId = CostActRankMgr.activityId}
    CostActRankMgr.dataMgr:SetRequestParams(requestData)

	CostActRankMgr.operationQueue[#CostActRankMgr.operationQueue + 1] = CostActRankMgr.ShowRankView
	CostActRankMgr.dataMgr:LoadRankLists()
end

function CostActRankMgr.ShowRankView(  )
	local list = CostActRankMgr.dataMgr:GetRankList()
	if list then
		CostActRankMgr.view:ShowRankPanel(list,list.cur)
	end
end

function CostActRankMgr.TryToShowScoreRewardView( )
	local requestData = {name = "getScoreInfo",activityId = CostActRankMgr.activityId}
    CostActRankMgr.dataMgr:SetRequestParams(requestData)

	CostActRankMgr.operationQueue[#CostActRankMgr.operationQueue + 1] = CostActRankMgr.ShowScoreRewardView
	CostActRankMgr.dataMgr:LoadScoreRewards()
end

function CostActRankMgr.ShowScoreRewardView(  )
	local rwds = CostActRankMgr.dataMgr:GetScoreRewards()
	if rwds then
		CostActRankMgr.view:ShowScorePanel(rwds)
	end
end

function CostActRankMgr.GetScoreRewardByIdx( idx )
	return CostActRankMgr.dataMgr:GetScoreRewardByIdx(idx)
end

function CostActRankMgr.TryToGetScoreRankItemReward( id,rewardList )
	local requestData = {name = "getScoreReward",activityId = CostActRankMgr.activityId, taskId = id}
	CostActRankMgr.dataMgr:SetScoreItemReward(rewardList)
    CostActRankMgr.dataMgr:SetRequestParams(requestData)
    CostActRankMgr.operationQueue[#CostActRankMgr.operationQueue + 1] = CostActRankMgr.GetScoreRankItemReward
	CostActRankMgr.dataMgr:TryToScoreItemReward()
end

function CostActRankMgr.GetScoreRankItemReward( )
	local rwd = CostActRankMgr.dataMgr:GetScoreItemReward()
	if rwd then
		Utils.ShowRewards(rwd,function ( ... )
			UITitle.SetTitle("CampaignEntranceMgr","ui_cost_rank_activity.layout",0,"activity_cost_rank_title")
		end)
		CostActRankMgr.ShowScoreRewardView()
	end
end

function CostActRankMgr.NetWorkDidFinish(  )
	local operate = CostActRankMgr.operationQueue[1]
	if operate then
		table.remove(CostActRankMgr.operationQueue,1)
        operate()
	end
end

