--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "period@getActivityInfo", params = {activityId = 0}}
requestInfos.receiveReward = {sign = "period@receiveReward", params = {activityId = 0, taskId = 0}}

local CycleActData = class("CycleActData")

function CycleActData:ctor(owner)
	self.owner = owner
	self.TaskDatas = nil
	self.rewardDatas = nil
end

function CycleActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function CycleActData:LoadViewInfo()
	local recv = function(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetTaskDatas(recv_data.data)
		else
			self.TaskDatas = nil
		end
		self.owner:NetWorkDidOver()
	end
	Network.Send_A(requestInfos.getList.sign, requestInfos.getList.params, recv)
end

function CycleActData:SetTaskDatas(datas)
	-- 数据结构
	self.baseInfo = {}
	self.baseInfo.extra 	 = datas.extra
	self.baseInfo.rewardDec  = datas.rewardDec
	self.baseInfo.beginTime  = datas.beginTime
	self.baseInfo.endTime 	 = datas.endTime
	self.baseInfo.leftTime 	 = datas.leftTime
	self.baseInfo.background = datas.background
	self.baseInfo.smallIcon  = datas.smallIcon
	self.baseInfo.desc 		 = datas.desc
	self.baseInfo.title 	 = datas.title
	self.baseInfo.bigIcon 	 = datas.bigIcon

	self.taskList = datas.taskList
	local _tInvalid = {}
	local _tValid = {}
	for _, info in ipairs(self.taskList) do
		if info.state == 4 or (info.complate and info.state == 3) then
			table.insert(_tInvalid, info)
		else
			table.insert(_tValid, info)
		end
	end
	table.mergeArray(_tValid, _tInvalid)
	datas.taskList = _tValid
	self.taskList = _tValid
	--
	self.TaskDatas = datas
end

function CycleActData:GetTaskDatas()
	return self.TaskDatas
end

function CycleActData:GetBaseInfo()
	return self.baseInfo
end

function CycleActData:GetTaskList()
	return self.taskList
end

function CycleActData:GetTaskByIdx(idx)
	return self.taskList[idx]
end

function CycleActData:GetRewardsByIdx(idx)
	local task = self:GetTaskByIdx(idx)
	return task.rewardList
end


--
function CycleActData:ReceiveReward()
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
		else
			self.rewardDatas = nil
		end
		self.owner:NetWorkDidOver()
	end
	Network.Send_A(requestInfos.receiveReward.sign, requestInfos.receiveReward.params, recv)
end

function CycleActData:SetRewardDatas(datas)
	self.rewardDatas = datas
end

function CycleActData:GetRewardDatas()
	return self.rewardDatas
end

return CycleActData