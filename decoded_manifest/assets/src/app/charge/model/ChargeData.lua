local requestInfos = {}
requestInfos.getPlayerVipInfo = {sign = "getPlayerVipInfo",params = nil}
requestInfos.getReturnedInfo = {sign = "pay@getReturnedInfo",params = nil}
requestInfos.receiveReturnedRewards = {sign = "pay@receiveReturnedRewards",params = nil}
requestInfos.getAllVipPrivilegeInfo = {sign = "vip@getAllVipPrivilegeInfo",params = nil}
requestInfos.purchaseVipGifts = {sign = "vip@purchaseVipGifts",params = {vipLv = -1}}

local function TimeOut( )
	ChargeMgr.NetWorkDidFinish()
	MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local ChargeData = class("ChargeData")
local _charge_info = nil
function ChargeData:ctor(  )
	
end

--添加协议
function ChargeData:SetChargeRequestInfo( infos )
	local info = nil
	local requestInfo = {}

	for i=1,#infos do
		info = infos[i]
		if not requestInfos[info.name] then
			requestInfo = {}
			requestInfos[info.name] = requestInfo
			requestInfo.sign = info.sign
			requestInfo.params = info.params
		end
		
	end
end

--设置协议参数
function ChargeData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function ChargeData:LoadChargeViewInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Charge",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetChargeInfo(recv_data.data)
		else
			Utils.DebugLog("Charge",recv_data.data.msg)
		end

		ChargeMgr.NetWorkDidFinish()
	end
	self.info_charge = nil
	local ret = Network.Send_A_2(requestInfos.getPlayerVipInfo.sign,requestInfos.getPlayerVipInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChargeData:SetChargeInfo( infos )
	self.info_charge = infos
	_charge_info = self.info_charge
	--合并
	if self.info_charge.monthCard then
		local idx = 1
		if ProductLine.useMobo then
			idx = #self.info_charge.pay + 1
		end
		for i=1,#self.info_charge.monthCard do
			local card = self.info_charge.monthCard[i]
			local pay_info = {}
			pay_info.recommend = false
			if card.daily >= 0 then
				if card.daily == 0 then
					card.daily = 100
				end
				pay_info.extra = clone(card.reward)
				pay_info.extra.num = card.daily
			end
			pay_info.isPurchased   = card.isPurchased
			pay_info.reward        = card.reward
			pay_info.cost          = card.cost
			pay_info.name          = card.name
			pay_info.pid 		   = card.pid
			pay_info.productId     = card.productId
			pay_info.countAmount   = card.countAmount
			pay_info.countCurrency = card.countCurrency
			pay_info.currency 	   = card.currency
			pay_info.amount 	   = card.amount
			pay_info.payLevel 	   = i - 1
			table.insert(self.info_charge.pay,idx,pay_info)
			idx = idx + 1
		end
	end
end

function ChargeData:GetChargeInfo(  )
	return self.info_charge
end

function ChargeData:GetChargeItemInfoByIdx( idx )
	local datas = self.info_charge.pay

	return datas[idx]
end

function ChargeData:GetChargeItemInfoBySku( sku )
	print("ChargeData:1 "..tostring(self))
	local datas = _charge_info.pay
	for key,data in pairs(datas) do
		if data.productId == sku then
			return data
		end
	end
	return nil
end

function ChargeData:Charge( )
	
end

function ChargeData:BuyItem( )
	
end

function ChargeData:LoadVipInfo( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetVipInfo(recv_data.data.privilegeList)
		else
			Utils.DebugLog("Charge",recv_data.data.msg)
		end

		ChargeMgr.NetWorkDidFinish()
	end
	self.info_vip = nil
	local ret = Network.Send_A_2(requestInfos.getAllVipPrivilegeInfo.sign,requestInfos.getAllVipPrivilegeInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChargeData:SetVipInfo( info )
	
	self.info_vip = info
	-- for i=#info,1 , -1 do
	-- 	self.info_vip[#self.info_vip + 1] = info[i]
	-- end

end

function ChargeData:BuyVipGifts( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Charge",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:BuyItemSucc()
			local data = self.info_vip[ChargeMgr.view.last_vip_idx]
			data.isPurchase = true
		else
			
			Utils.DebugLog("Charge",recv_data.data.msg)
		end
		ChargeMgr.NetWorkDidFinish()
	end
	self.is_bought = false
	local ret = Network.Send_A_2(requestInfos.purchaseVipGifts.sign,requestInfos.purchaseVipGifts.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChargeData:BuyItemSucc( )
	self.is_bought = true
	MessageInfo.ShowMsgError("emperor_buy_times_success")
end

function ChargeData:CheckReturnInfo( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Charge",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetReturnInfo(recv_data.data)
		else
			
			Utils.DebugLog("Charge",recv_data.data.msg)
		end
		ChargeMgr.ChangeTipInfo()
	end
	self.returnInfo = nil
	local ret = Network.Send_B(requestInfos.getReturnedInfo.sign,requestInfos.getReturnedInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChargeData:SetReturnInfo( info )

	if not info.diamond then
		self.returnInfo = {}
		return
	end

	self.returnInfo = info
end

function ChargeData:GetReturnInfo(  )
	return self.returnInfo
end

function ChargeData:ReceiveReturnedRewards( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Charge",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetReturnRewards(recv_data.data)
		else
			Utils.DebugLog("Charge",recv_data.data.msg)
		end
		ChargeMgr.ShowReturnRewards()
	end
	self.rewards = nil
	local ret = Network.Send_A_2(requestInfos.receiveReturnedRewards.sign,requestInfos.receiveReturnedRewards.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChargeData:SetReturnRewards( rewards )
	self.rewards = {rewards}
	self.returnInfo.isReceived = true
end

function ChargeData:GetReturnRewards(  )
	return self.rewards
end

return ChargeData