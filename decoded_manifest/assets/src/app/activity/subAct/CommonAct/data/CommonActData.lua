--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "universal@getActivityInfo", params = {activityId = 0}}
requestInfos.receiveReward = {sign = "universal@receiveReward", params = {activityId = 0, taskId = 0,args = ""}}

local CommonActData = class("CommonActData")

function CommonActData:ctor(owner)
	self.owner = owner
	self.TaskDatas = nil
	self.rewardDatas = nil
end

function CommonActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function CommonActData:LoadViewInfo()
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
--[[
		public static final int NEW = 1; 
	/** 进行中 */
	public static final int PROCESSING = 2;
	/** 完成（领取奖励） */
	public static final int FINISHED = 3;
	/** 失败 */
	public static final int FAILED = 4;
]]
function CommonActData:SetTaskDatas(datas)
	-- local function Sort(a, b)
	-- 	if 3 == a.state and 3 == b.state then
	-- 		return false
	-- 	elseif 3 == a.state and 3 ~= b.state then
	-- 		return false
	-- 	elseif 3 ~= a.state and 3 == b.state then
	-- 		return true
	-- 	else
	-- 		if a.completed and b.completed then
	-- 			return false
	-- 		elseif a.completed and not b.completed then
	-- 			return true
	-- 		elseif not a.completed and b.completed then
	-- 			return false
	-- 		elseif not a.completed and not b.completed then
	-- 			return false
	-- 		end
	-- 	end
	-- end
	-- table.sort(datas.taskList, Sort)
	local _tInvalid = {}
	local _tValid = {}
	for _, info in ipairs(datas.taskList) do
		if info.completed and info.state == 2 then
			table.insert(_tValid, info)
		else
			table.insert(_tInvalid, info)
		end
	end
	table.mergeArray(_tValid, _tInvalid)
	datas.taskList = _tValid
	self.TaskDatas = datas
end

function CommonActData:GetTaskDatas()
	return self.TaskDatas
end

--
function CommonActData:ReceiveReward()
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
		else
			self.rewardDatas = nil
		end
		self.owner:NetWorkDidOver(UserDefine.MsgRecvOK == recv_data.state)
	end
	Network.Send_A(requestInfos.receiveReward.sign, requestInfos.receiveReward.params, recv)
end

function CommonActData:SetRewardDatas(datas)
	self.rewardDatas = datas
end

function CommonActData:GetRewardDatas()
	return self.rewardDatas
end

return CommonActData