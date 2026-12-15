local requestInfos = {}
requestInfos.getList = {sign = "pray@getList",params = nil}
requestInfos.getComponentDropGroups = {sign = "chariot@getComponentDropGroups",params = nil}
requestInfos.changeComponentDropGroup = {sign = "chariot@changeDropGroup",params = {groupId = 0}}
requestInfos.sacrifice = {sign = "pray@doPray",params = {type = 0,param = 0,times = 1}}
local function TimeOut( )
	MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local checkRequestParams = function ( request )
	print("checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			print(k)
			print(v)
		end
	end
end

local WorkShopData = class("WorkShopData")

function WorkShopData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		params.name = nil
		local param = target.params
		for k,v in pairs(params) do
			param[k] = v
		end
	end

end

function WorkShopData:ctor(  )
	self.listDatas = nil
end

function WorkShopData:LoadListDatas( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetListDatas(data)
		else
			self.listDatas = nil
			print(recv_data.data.msg)
		end
		WorkShopMgr.NetWorkDidEnd( net_id )
	end

	checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.getList.sign,requestInfos.getList.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function WorkShopData:SetListDatas( datas )
	self.listDatas = {datas.prayList[8],datas.prayList[9]}
end

function WorkShopData:GetListDatas( )
	return self.listDatas
end

function WorkShopData:GetListDataByIndex( index )
	local data = nil

	if self.listDatas then
		data = self.listDatas[index]
	end

	return data
end

function WorkShopData:LoadChipGroups( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetChipGroupsDatas(data)
		else
			self.chipGroupDatas = nil
			print(recv_data.data.msg)
		end
		WorkShopMgr.NetWorkDidEnd( net_id )
	end

	local ret = Network.Send_A_2(requestInfos.getComponentDropGroups.sign,requestInfos.getComponentDropGroups.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function WorkShopData:SetChipGroupsDatas( data )
	self.chipGroupDatas = data
end

function WorkShopData:GetChipGroupsDatas( )
	return self.chipGroupDatas
end

function WorkShopData:ChangeChip( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self.isChange = true
		else
			self.isChange = false
			print(recv_data.data.msg)
		end
		WorkShopMgr.NetWorkDidEnd( net_id )
	end
	print("requestInfos.changeComponentDropGroup.sign")
	print(requestInfos.changeComponentDropGroup.sign)
	local ret = Network.Send_A_2(requestInfos.changeComponentDropGroup.sign,requestInfos.changeComponentDropGroup.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function WorkShopData:IsChangeSucc(  )
	return self.isChange
end

function WorkShopData:RequestCasting( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetCastingRewards(data.rewardList)
		else
			self.rewards = nil
		end
		WorkShopMgr.NetWorkDidEnd( net_id )
	end

	local ret = Network.Send_A_2(requestInfos.sacrifice.sign,requestInfos.sacrifice.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function WorkShopData:SetCastingRewards( rewards )
	self.rewards = rewards
	local max_tag = 0
	for idx=1,#self.rewards do
		local temp = self.rewards[idx]
		if temp.tag and temp.tag > max_tag then
			max_tag = temp.tag
		end
	end
	self.rewards.level_lucky = max_tag
end

function WorkShopData:GetCastingRewards( )
	return self.rewards
end

return WorkShopData
