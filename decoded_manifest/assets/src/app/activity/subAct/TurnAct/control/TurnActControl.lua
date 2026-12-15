local TurnActControl = class("TurnActControl")

function TurnActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function TurnActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.TurnAct.data.TurnActData").new(self)
	self.view = require("src.app.activity.subAct.TurnAct.view.TurnActView").new(self)
	self:LoadViewDatas()
end

function TurnActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function TurnActControl:LoadViewDatas()
	local data = ActivityMgr.dataMgr:GetDataByIdx(self.idx)
	local params = {}
	params.name = "getList"
	params.activityId = data.activityId
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#self.operationQueue + 1] = function()
		self:ShowView()
	end
	self.dataMgr:LoadViewInfo()
end

function TurnActControl:ShowView()
	local datas = self.dataMgr:GetTaskDatas()
	if datas then
		self.view:Start(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function TurnActControl:GetBaseInfo()
	return self.dataMgr:GetBaseInfo()
end

function TurnActControl:GetTaskList()
	return self.dataMgr:GetTaskList()
end

function TurnActControl:GetRewardList()
	return self.dataMgr:GetRewardList()
end

function TurnActControl:GetPrizeList()
	return self.dataMgr:GetPrizeList()
end

---------------------------------------------------

function TurnActControl:TryToGetRewards(id, callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data

			local rewardList = self:GetRewardList()
			for i, reward in ipairs(rewardList) do
				if id == reward.rewardId then
					reward.state = recv_data.data.rewardStatus
					break
				end
			end
            Utils.ShowRewards(recv_data.data.reward)
            if recv_data.data.reward[1].heroInfo then
                PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(rewards.heroInfo.champId))
            end
            --
			if callback then
				callback()
			end
		else
		end
	end
	Network.Send_A("turntable@GetReward", {rewardId = id}, Recv)
end

function TurnActControl:TryToGetGambling(callback,times)
	times = times or 1
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			local baseInfo = self:GetBaseInfo()
			baseInfo.totalTimes = baseInfo.totalTimes + times
			baseInfo.dayTimes = baseInfo.dayTimes + times
			baseInfo.hasTimes = baseInfo.hasTimes - times
			baseInfo.achiveCnt = 0

			local rewardList = self:GetRewardList()
			for i, reward in ipairs(rewardList) do
				reward.state = data["reward"..i]
				if reward.acquiredTimes <= baseInfo.totalTimes then
					baseInfo.achiveCnt = baseInfo.achiveCnt + times
				end
			end

			local prizeList = self:GetPrizeList()
			local idxs = {}
			for i=1,#data.prizeId do
				local id = data.prizeId[i]
				for i, prize in ipairs(prizeList) do
					if prize.prizeId == id then
						idxs[#idxs + 1] = i
					end
				end
			end
			if callback then
				callback(idxs)
			end
		else

		end
	end
	Network.Send_A("turntable@Gambling", {["times"] = times}, Recv)
end

function TurnActControl:GetRewards(rewards, state)
	if rewards then
		if state then
			Utils.ShowRewards(rewards)
			if rewards.heroInfo then
				PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(rewards.heroInfo.champId))
			end
		end
		self:LoadViewDatas()
	end
end

function TurnActControl:NetWorkDidOver(state)
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal(state)
		table.remove(self.operationQueue,1)
	end 
end

return TurnActControl