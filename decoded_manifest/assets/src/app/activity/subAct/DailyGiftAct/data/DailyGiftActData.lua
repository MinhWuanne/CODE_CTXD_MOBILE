--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "everyDayGift@getActivityInfo",params = nil}
requestInfos.buyGift = {sign = "everyDayGift@buyDayGift",params = {pid = 0}}

local DailyGiftActData = class("DailyGiftActData")

function DailyGiftActData:ctor( owner )
	self.owner = owner
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil
end

function DailyGiftActData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function DailyGiftActData:LoadViewInfo( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Activity",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data)
		else
			self.ListDatas = nil
			Utils.DebugLog("Activity",recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getList.sign,requestInfos.getList.params,recv)
end

function DailyGiftActData:SetListDatas( datas )
	self.ListDatas = datas
end

function DailyGiftActData:GetListDatas( )
	return self.ListDatas
end

function DailyGiftActData:BuyGift( gift_info )
	SdkMgr.Pay(gift_info)
end

function DailyGiftActData:SetRewardDatas( datas )
	self.rewardDatas = datas
end

function DailyGiftActData:GetRewardDatas( )
	return self.rewardDatas
end

return DailyGiftActData