--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getChopList1 = {sign = "fund@getFundList",params = nil}	--获得开服基金的列表
requestInfos.buyOpenServiceFund = {sign = "fund@buyOpenServiceFund",params = nil} --购买开服基金
requestInfos.receiveOpenServiceFund = {sign = "fund@receiveOpenServiceFund",params = {fundId = 0}} --领取开服基金
requestInfos.getChopList2 = {sign = "fund@getAllWelfareList",params = nil} --获得全民的列表
requestInfos.receiveAllPlayerWelfare = {sign = "fund@receiveAllPlayerWelfare",params = {welfareId = 0}} --领取全民福利

local function TSort( table,compare_func )
    if not table or not compare_func then
        return
    end
    local temp = nil
    local ele_1 = nil
    local ele_2 = nil
    for i=1,#table do
        ele_1 = table[i]
        for j=i + 1,#table do
            ele_2 = table[j]
            if not compare_func(ele_1,ele_2) then
                table[i] = ele_2
                table[j] = ele_1
                ele_1 = ele_2
            end
        end
    end
end

local function sort( datas )
    local lv = ValueModify.GetValue(ValueModify.type.player_lv)

    local isPurchased = datas.isPurchased or true
    local buy_num = datas.hasPurchasedNum or 0
    local needVipLv = datas.needVipLv or 0

    local function compare(a, b)
	    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	    local vip_lv = ValueModify.GetValue(ValueModify.type.player_vip)
	    local need_lv = a.receivePlayerLv or 1
	    local peoples = a.needBuyNum or 0
	    local opened = a.opened
	    local id_1 = a.welfareId or a.fundId
	    local can_receive_1 = true

	    if not isPurchased or needVipLv > vip_lv or need_lv > lv or buy_num < peoples then
	        can_receive_1 = false
	    end

	    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	    local vip_lv = ValueModify.GetValue(ValueModify.type.player_vip)
	    local need_lv = b.receivePlayerLv or 1
	    local peoples = b.needBuyNum or 0
	    local opened = b.opened
	    local id_2 = b.welfareId or b.fundId
	    local rewards_2 = b.rewardNum or b.rewards
	    local can_receive_2 = true

	    if not isPurchased or needVipLv > vip_lv or need_lv > lv or buy_num < peoples then
	        can_receive_2 = false
	    end

	    if not a.isReceived and b.isReceived then
	    	return true
	    elseif a.isReceived and not b.isReceived then
	    	return false
	    end

	    if can_receive_1 ~= can_receive_2 then
	    	return can_receive_1
	    else
	    	if id_1 < id_2 then
	    		return true
	    	else
	    		return false
	    	end
	    	-- return true
	    end
    end

    TSort(datas.list, compare)
    return datas
end


local ChopActData = class("ChopActData")
function ChopActData:ctor( owner )
	self.owner = owner
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil
end

function ChopActData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function ChopActData:LoadViewInfoByIdx( idx )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data)
		else
			self.ListDatas = nil
			print(recv_data.data.msg)
		end
		self.owner:NetWorkDidOver()
	end

	
	self:LoadOtherDatas(3 - idx , function ( ... )
		local requestInfo = requestInfos["getChopList"..idx]
		Network.Send_A(requestInfo.sign,requestInfo.params,recv)
	end)
end

function ChopActData:LoadOtherDatas( idx,calBack )
	
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.otherDatas = recv_data.data
			self.otherDatas.list = self.otherDatas.fundList or self.otherDatas.welfareList
			self.otherDatas.idx = idx
		else
			self.otherDatas = nil
			print(recv_data.data.msg)
		end
		if calBack then
			calBack()
		end
	end

	local requestInfo = requestInfos["getChopList"..idx]
	Network.Send_A(requestInfo.sign,requestInfo.params,recv)
end

function ChopActData:RefreshRedDatas( )
	local datas = {}
	datas[self.otherDatas.idx] = self.otherDatas
	datas[3 - self.otherDatas.idx] = self.ListDatas
	self.red_datas = {false,false}

	if datas[1] then
		local lv = ValueModify.GetValue(ValueModify.type.player_lv)
		local vip_lv = ValueModify.GetValue(ValueModify.type.player_vip)
		local diamond = ValueModify.GetValue(ValueModify.type.diamond)


		if not datas[1].isPurchased then
			if vip_lv >= datas[1].needVipLv and diamond >= datas[1].cost then
				self.red_datas[1] = true
			else
				self.red_datas[1] = false
			end
		else

			self.red_datas[1] = false
			for i=1,#datas[1].list do
				local need_lv = datas[1].list[i].receivePlayerLv
				local isReceived = datas[1].list[i].isReceived
				if not isReceived and lv >= need_lv then
					self.red_datas[1] = true
					break
				end
			end
		end
	end

	
	if datas[2] then
		local hasPurchasedNum = datas[2].hasPurchasedNum
		for i=1,#datas[2].list do
			local needBuyNum = datas[2].list[i].needBuyNum
			local isReceived = datas[2].list[i].isReceived
			if not isReceived and hasPurchasedNum >= needBuyNum then
				self.red_datas[2] = true
				break
			end
		end
	end
end

function ChopActData:GetRedDatas( )
	return self.red_datas
end

function ChopActData:SetListDatas( datas )
	self.ListDatas = datas
	self.ListDatas.list = datas.fundList or datas.welfareList
	self:ReLoadListDatas()

end

function ChopActData:ReLoadListDatas( )
	sort(self.ListDatas)
	self:RefreshRedDatas()
end

function ChopActData:GetListDatas( )
	return self.ListDatas
end

function ChopActData:BuyOpenService( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.ListDatas.isPurchased =  true
			self:ReLoadListDatas()
		else
			print(recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.buyOpenServiceFund.sign,requestInfos.buyOpenServiceFund.params,recv)
end

function ChopActData:ReceiveOpenService( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			local data = self.ListDatas.list[self.owner.select_idx]
			data.isReceived = true
			self:ReLoadListDatas()
		else
			self.rewardDatas = nil
			print(recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.receiveOpenServiceFund.sign,requestInfos.receiveOpenServiceFund.params,recv)
end

function ChopActData:ReceiveAllPlayerWelfare( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			local data = self.ListDatas.list[self.owner.select_idx]
			data.isReceived = true
			self:ReLoadListDatas()
		else
			self.rewardDatas = nil
			print(recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.receiveAllPlayerWelfare.sign,requestInfos.receiveAllPlayerWelfare.params,recv)
end


function ChopActData:SetRewardDatas( datas )
	self.rewardDatas = datas
end

function ChopActData:GetRewardDatas( )
	return self.rewardDatas
end

return ChopActData