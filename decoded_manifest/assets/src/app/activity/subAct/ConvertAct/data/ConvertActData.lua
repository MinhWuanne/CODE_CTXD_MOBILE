--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "exchange@getActivityInfo", params = {activityId = 0}}
requestInfos.receiveReward = {sign = "exchange@getExchangeItem", params = {activityId = 0, taskId = 0,args = ""}}
requestInfos.getCurrList = {sign = "exchange@getByPage", params = {pageId = 0}}

local ConvertActData = class("ConvertActData")

function ConvertActData:ctor(owner)
	self.owner = owner
	self.actInfo = {}
	self.rewardDatas = nil
	self.currList = {}
end

function ConvertActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function ConvertActData:LoadActivityDatas(callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetTaskDatas(recv_data.data)
			if callback then
				callback()
			end
		else
			self.actInfo = nil
		end
	end
	Network.Send_A("exchange@getActivityInfo", {}, Recv)
end

function ConvertActData:SetTaskDatas(datas)
	self.actInfo.beginTime = datas.beginTime
	self.actInfo.endTime = datas.endTime
	self.actInfo.bigIcon = datas.bigIcon
	self.actInfo.smallIcon = datas.smallIcon
	self.actInfo.smallTitle = datas.smallTitle
	self.actInfo.smallDesc = datas.smallDesc
	self.actInfo.leftTime = datas.leftTime
	-- self.actInfo.eventList = datas.eventList
	self.actInfo.page = datas.page
	--
	-- self:FormatEventList()
end

-- function ConvertActData:FormatEventList()
-- 	for _, event in ipairs(self.actInfo.eventList) do
-- 		for _, info in ipairs(event.requestItems) do
-- 			if 1 == info.requestItem[1].type then
-- 				if nil == info.costDiamond then
-- 					event.costDiamond = 0
-- 				end
-- 				event.costDiamond = event.costDiamond + info.requestItem[1].num
-- 			end
-- 		end
-- 	end
-- end

function ConvertActData:GetTaskDatas()
	return self.actInfo
end

function ConvertActData:ConvertItems(eventId, eid, callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			-- for _, event in ipairs(self.actInfo.eventList) do
			-- 	if event.eventId == eventId then
			-- 		for _, request in ipairs(event.requestItems) do
			-- 			request.requestItem[1].num = request.requestItem[1].num - request.requestItem[1].needNum
			-- 			if request.requestItem[1].num < request.requestItem[1].needNum then
			-- 				event.canExchange = "false"
			-- 			end
			-- 		end
			-- 		event.finishTimes = event.finishTimes + 1
			-- 		if event.finishTimes >= event.maxTimes then
			-- 			event.canExchange = "false"
			-- 		end
			-- 	end
			-- end
			-- if callback then
			-- 	callback(recv_data.data.gainItems)
			-- end
			self:LoadActivityDatas(function()
				callback(recv_data.data.gainItems)
			end)
		else
		end
	end
	Network.Send_A("exchange@getExchangeItem", {eventId = eventId, eid = eid}, Recv)
end

function ConvertActData:ConvertMultipleItems( eventId, eid, num, callback )
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			-- for _, event in ipairs(self.actInfo.eventList) do
			-- 	if event.eventId == eventId then
			-- 		for _, request in ipairs(event.requestItems) do
			-- 			request.requestItem[1].num = request.requestItem[1].num - request.requestItem[1].needNum
			-- 			if request.requestItem[1].num < request.requestItem[1].needNum then
			-- 				event.canExchange = "false"
			-- 			end
			-- 		end
			-- 		event.finishTimes = event.finishTimes + 1
			-- 		if event.finishTimes >= event.maxTimes then
			-- 			event.canExchange = "false"
			-- 		end
			-- 	end
			-- end
			-- if callback then
			-- 	callback(recv_data.data.gainItems)
			-- end
			self:LoadActivityDatas(function()
				callback(recv_data.data.gainItems)
			end)
		else
		end
	end
	Network.Send_A("exchange@getExchangeItemWithNum", {eventId = eventId, eid = eid,num = num}, Recv)
end

--
function ConvertActData:ReceiveReward()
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

function ConvertActData:SetRewardDatas(datas)
	self.rewardDatas = datas
end

function ConvertActData:GetRewardDatas()
	return self.rewardDatas
end

function ConvertActData:GetCurrPageEventList(pageId, resetData, callback)
	if not resetData and self.currList[pageId] and #self.currList[pageId] > 0 then
		callback(self.currList[pageId])
	else

		if resetData then
			for i=1,#self.currList do
				self.currList[i] = {} 
			end
		end

		local recv = function (evt_data)
			local recv_data = Network.RecvEvt(evt_data)
			if UserDefine.MsgRecvOK == recv_data.state then
				if #recv_data.data.eventList > 0 then
					self.currList[pageId] = recv_data.data.eventList
					self:FormatCurEventList(self.currList[pageId])
					if callback then
						callback(self.currList[pageId])
					end
				end
			else
				self.currList[pageId] = nil
			end
		end

		local params = {}
		params.name = "getCurrList"
		params.pageId = pageId
		self:SetRequestParams(params)
		Network.Send_A(requestInfos.getCurrList.sign, requestInfos.getCurrList.params, recv)
	end
end

function ConvertActData:FormatCurEventList(list)
	for _, event in ipairs(list) do
		for _, info in ipairs(event.requestItems) do
			if 1 == info.requestItem[1].type then
				if nil == info.costDiamond then
					event.costDiamond = 0
				end
				event.costDiamond = event.costDiamond + info.requestItem[1].num
			end
		end
	end
end

return ConvertActData