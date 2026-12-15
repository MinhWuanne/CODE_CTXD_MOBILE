--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "jewelry@getActivityInfo", params = {}}
requestInfos.storeList = {sign = "jewelry@enterStore", params = {}}

local JewelActData = class("JewelActData")

function JewelActData:ctor(owner)
	self.owner = owner
	self.taskDatas = nil
	self.storeDatas = nil
	self.rewardDatas = nil
end

function JewelActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function JewelActData:LoadActivityDatas(callback)
	if not self.taskDatas then
		local function Recv(evt_data)
			local recv_data = Network.RecvEvt(evt_data)
			if UserDefine.MsgRecvOK == recv_data.state then
				self:SetTaskDatas(recv_data.data)
				if callback then
					callback()
				end
			else
			end
		end
		Network.Send_A("jewelry@getActivityInfo", {}, Recv)
	else
		if callback then
			callback()
		end
	end
end

function JewelActData:LoadStoreDatas(callback)
	if not self.storeDatas then
		local function Recv(evt_data)
			local recv_data = Network.RecvEvt(evt_data)
			if UserDefine.MsgRecvOK == recv_data.state then
				self.storeDatas = {}
				self:SetStoreDatas(recv_data.data)
				if callback then
					callback()
				end
			else
			end
		end
		Network.Send_A("jewelry@enterStore", {}, Recv)
	else
		if callback then
			callback()
		end
	end
end

function JewelActData:SetTaskDatas(datas)
	self.baseInfo = {}
	self.baseInfo.leftTime 	  = datas.leftTime
	self.baseInfo.smallIcon   = datas.smallIcon
	self.baseInfo.smallTitle  = datas.smallTitle
	self.baseInfo.beginTime   = datas.beginTime
	self.baseInfo.endTime 	  = datas.endTime
	self.baseInfo.playerScore = datas.playerScore
	self.baseInfo.smallDesc   = datas.smallDesc
	self.baseInfo.bigIcon 	  = datas.bigIcon
	self.baseInfo.playerJewelry = datas.playerJewelry

	self.scoreList = datas.scoreBox
	self.taskList = datas.taskList
	--
	self.baseInfo.maxScore = 0
	for _, scoreInfo in ipairs(self.scoreList) do
		if scoreInfo.score > self.baseInfo.maxScore then
			self.baseInfo.maxScore = scoreInfo.score
		end
	end
	--
	local _tInvalid = {}
	local _tValid = {}
	for _, info in ipairs(datas.taskList) do
		if info.completed and info.state == 3 then
			table.insert(_tInvalid, info)
		else
			table.insert(_tValid, info)
		end
	end
	table.mergeArray(_tValid, _tInvalid)
	datas.taskList = _tValid
	self.taskList = datas.taskList
	self.taskDatas = datas
end

function JewelActData:GetTaskDatas()
	return self.taskDatas
end

function JewelActData:GetBaseInfo()
	return self.baseInfo
end

function JewelActData:GetTaskList()
	return self.taskList
end

function JewelActData:GetScoreList()
	return self.scoreList
end
--

function JewelActData:SetStoreDatas(datas)
	self.storeDatas.resource = datas.resource
	self.storeDatas.refreshTime = datas.refreshTime
	self.storeDatas.canRefresh = datas.canRefresh
	self.storeDatas.leftAddTime = datas.leftAddTime
	self.storeDatas.freeFreshTimes = datas.freeFreshTimes
	self.storeDatas.freeFreshMaxTimes = datas.freeFreshMaxTimes
	self.storeDatas.playerJewelry = datas.playerJewelry
	--
	self.storeDatas.isBuy = false  -- 标识是否购买完，在购买完返回中重置
	self.storeDatas.items = datas.items
	for _, itemInfo in ipairs(self.storeDatas.items) do
		itemInfo.isBuy = false
	end
end

function JewelActData:SetItemBuyFlag(storeId, flag)
	for _, itemInfo in ipairs(self.storeDatas.items) do
		if storeId == itemInfo.storeId then
			itemInfo.isBuy = flag
			itemInfo.boughtTimes = itemInfo.boughtTimes + 1
			for _, cost in ipairs(itemInfo.costList) do
				if 48 == cost.type then
					self.storeDatas.playerJewelry = self.storeDatas.playerJewelry - cost.num
					if self.baseInfo then
						self.baseInfo.playerJewelry = self.storeDatas.playerJewelry
					end
				end
			end
			return
		end
	end
end

function JewelActData:IsBuyAllItems()
	for _, item in ipairs(self.storeDatas.items) do
		if item.boughtTimes < item.maxTimes then
			return false
		end
	end
	return true
end

function JewelActData:GetStoreDatas()
	return self.storeDatas
end
--

function JewelActData:ResetStoreDatas()
	self.storeDatas = nil
end

return JewelActData