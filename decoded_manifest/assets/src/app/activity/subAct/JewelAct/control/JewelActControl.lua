local JewelActControl = class("JewelActControl")

function JewelActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function JewelActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.JewelAct.data.JewelActData").new(self)
	self.view = require("src.app.activity.subAct.JewelAct.view.JewelActView").new(self)
	self:ShowView()
end

function JewelActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function JewelActControl:ShowView()
	self.view:Start()
	ActivityMgr.view:ShowActivityView()
end

function JewelActControl:LoadActivityDatas(callback)
	self.dataMgr:LoadActivityDatas(callback)
end

function JewelActControl:LoadStoreDatas(callback)
	self.dataMgr:LoadStoreDatas(callback)
end

---------
function JewelActControl:GetDataByIdx(idx)
	local datas = self.dataMgr:GetTaskDatas()
	return datas.taskList[idx]
end

function JewelActControl:GetTaskDatas()
	return self.dataMgr.TaskDatas
end

function JewelActControl:GetBaseInfo()
	return self.dataMgr.baseInfo
end

function JewelActControl:GetTaskList()
	return self.dataMgr.taskList
end

function JewelActControl:GetScoreList()
	return self.dataMgr.scoreList
end
-----------

function JewelActControl:GetStoreDatas()
	return self.dataMgr:GetStoreDatas()
end

function JewelActControl:IsBuyAllItems()
	return self.dataMgr:IsBuyAllItems()
end

--
function JewelActControl:GetScoreRewards(id, callback)
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			local scoreList = self:GetScoreList()
			for _, scoreInfo in ipairs(scoreList) do
				if scoreInfo.boxId == id then
					scoreInfo.boxState = recv_data.data.jewelryScoreBox.boxState
					break
				end
			end
			Utils.ShowRewards(recv_data.data.jewelryScoreBox.rewardList)
			local baseInfo = self:GetBaseInfo()
			for _, reward in ipairs(recv_data.data.jewelryScoreBox.rewardList) do
				if 48 == reward.type then
					baseInfo.playerJewelry = reward.num + baseInfo.playerJewelry
				end
			end
			self.dataMgr:ResetStoreDatas()
			if callback then
				callback()
			end
		else
		end
	end
	Network.Send_A("jewelry@receiveScoreBox", {boxId = id}, recv)
end

--
function JewelActControl:GetTaskRewards(id, callback)
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			local taskList = self:GetTaskList()
			for _, taskInfo in ipairs(taskList) do
				if taskInfo.taskId == id then
					Utils.ShowRewards(taskInfo.rewardList)
					break
				end
			end
			self.dataMgr:SetTaskDatas(recv_data.data)
			self.dataMgr:ResetStoreDatas()
			if callback then
				callback()
			end
		else
		end
	end
	Network.Send_A("jewelry@receiveTaskReward", {taskId = id}, recv)
end

--
function JewelActControl:RefreshStoreItems(callback)
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.dataMgr:SetStoreDatas(recv_data.data)
			if callback then
				callback()
			end
		else
		end
	end
	Network.Send_A("jewelry@refresh", {}, recv)
end

function JewelActControl:BuyStoreItems(id, callback)
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.dataMgr:SetItemBuyFlag(id, true)
			if callback then
				callback()
			end
		else
		end
	end
	Network.Send_A("jewelry@buyItem", {storeId=id, num=1}, recv)
end

return JewelActControl