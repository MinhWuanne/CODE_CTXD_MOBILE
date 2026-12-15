local FlopActControl = class("FlopActControl")

function FlopActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function FlopActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.FlopAct.data.FlopActData").new(self)
	self.view = require("src.app.activity.subAct.FlopAct.view.FlopActView").new(self)
	self:ShowView()
end

function FlopActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function FlopActControl:ShowView()
	self.view:Start()
	ActivityMgr.view:ShowActivityView()
end

function FlopActControl:LoadActivityDatas(callback)
	self.dataMgr:LoadActivityDatas(callback)
end

function FlopActControl:LoadTaskDatas(callback)
	self.dataMgr:LoadTaskDatas(callback)
end

---------
function FlopActControl:GetDataByIdx(idx)
	local datas = self.dataMgr:GetTaskDatas()
	return datas.taskList[idx]
end

function FlopActControl:GetTaskDatas()
	return self.dataMgr.TaskDatas
end

function FlopActControl:GetBaseInfo()
	return self.dataMgr.baseInfo
end

function FlopActControl:GetTaskList()
	return self.dataMgr.taskList
end

function FlopActControl:GetScoreList()
	return self.dataMgr.scoreList
end

function FlopActControl:GetCardsInfo()
	return self.dataMgr.cardInfos
end

function FlopActControl:GetCardRewards()
	return self.dataMgr:GetCardRewards()
end

function FlopActControl:GetCardRewardById(id)
	return self.dataMgr:GetCardRewardById(id)
end

function FlopActControl:GetBestCardReward()
	return self.dataMgr:GetBestCardReward()
end
-----------

--
function FlopActControl:GetScoreRewards(id, callback)
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			for _, info in ipairs(self.dataMgr.scoreList) do
				if info.boxId == recv_data.data.scoreBox.boxId then
					info.boxState = recv_data.data.scoreBox.boxState
					break
				end
			end
			for _, reward in ipairs(recv_data.data.scoreBox.rewardList) do
				if 62 == reward.type then
					self.dataMgr.baseInfo.coinInfo[1].num = reward.num + self.dataMgr.baseInfo.coinInfo[1].num
				end
			end
			-- self.dataMgr.baseInfo.coinInfo = recv_data.data.coinInfo
			self.dataMgr:SetTaskTabRed(recv_data.data.taskTabIsRed)
			Utils.ShowRewards(recv_data.data.scoreBox.rewardList)
			if callback then
				callback()
			end
		else
		end
	end
	Network.Send_A("openCard@receiveScoreBox", {boxId = id}, recv)
end

--
function FlopActControl:GetTaskRewards(id, callback)
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			local taskList = self:GetTaskList()
			for _, taskInfo in ipairs(taskList) do
				if taskInfo.taskId == id then
					Utils.ShowRewards(taskInfo.rewardList)
					for _, reward in ipairs(taskInfo.rewardList) do
						if 62 == reward.type then
							self.dataMgr.baseInfo.coinInfo[1].num = reward.num + self.dataMgr.baseInfo.coinInfo[1].num
						end
					end
					break
				end
			end
			self.dataMgr:SetTaskDatas(recv_data.data)
			self.dataMgr:SetTaskTabRed(recv_data.data.taskTabIsRed)
			if callback then
				callback()
			end
		else
		end
	end
	Network.Send_A("openCard@receiveTaskReward", {taskId = id}, recv)
end

-- 重置
function FlopActControl:ResetCards(callback)
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.dataMgr.cardInfos = recv_data.data.cardInfos
			self.dataMgr.cardRewards = recv_data.data.cardRewards
			if self.dataMgr.baseInfo.leftFreeResetTimes > 0 then
				self.dataMgr.baseInfo.leftFreeResetTimes = self.dataMgr.baseInfo.leftFreeResetTimes - 1
			else
				-- self.dataMgr.baseInfo.coinInfo[1].num = self.dataMgr.baseInfo.coinInfo[1].num - self.dataMgr.baseInfo.resetCostNum
			end
			self.dataMgr.baseInfo.resetTimes = recv_data.data.resetTimes
			self.dataMgr.baseInfo.leftOpenTimes = recv_data.data.leftOpenTimes
			self.dataMgr.baseInfo.resetCostNum = recv_data.data.resetCost[1].num
			--
			if callback then
				callback()
			end
		else
		end
	end
	Network.Send_A("openCard@reset", {}, recv)
end
-- 翻牌
function FlopActControl:OpenCard(id, callback)
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			-- Utils.ShowRewards(recv_data.data.reward)
			for _, info in ipairs(self.dataMgr.cardInfos) do
				if id == info.cardId then
					info.isHasOpen = true
					info.rewardId = recv_data.data.rewardId
					break
				end
			end
			for _, info in ipairs(self.dataMgr.cardRewards) do
				if recv_data.data.rewardId == info.rewardId then
					info.hasGot = true
					break
				end
			end
			--
			if self.dataMgr.baseInfo.leftFreeOpenTimes > 0 then
				self.dataMgr.baseInfo.leftFreeOpenTimes = self.dataMgr.baseInfo.leftFreeOpenTimes - 1
			else
				self.dataMgr.baseInfo.coinInfo[1].num = self.dataMgr.baseInfo.coinInfo[1].num - self.dataMgr.baseInfo.openCostNum
			end
			self.dataMgr.baseInfo.openTimes = recv_data.data.openTimes
			self.dataMgr.baseInfo.leftOpenTimes = recv_data.data.leftOpenTimes
			self.dataMgr.baseInfo.openCostNum = recv_data.data.openCost[1].num
			if recv_data.data.isAutoReset then
				self.dataMgr.cardInfos = recv_data.data.cardInfos
				self.dataMgr.cardRewards = recv_data.data.cardRewards
			end
			--
			self.dataMgr:ResetTaskList()
			--
			if callback then
				callback(recv_data.data.reward, recv_data.data.isAutoReset)
			end
		else
		end
	end
	Network.Send_A("openCard@open", {cardId=id}, recv)
end

return FlopActControl