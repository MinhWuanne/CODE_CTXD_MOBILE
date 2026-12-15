local requestInfos = {}
requestInfos.getList = {sign = "chariot@getPlayerChariotsList" , params = nil}
requestInfos.getPlayerChariotInfo = {sign = "chariot@getPlayerChariotInfo",params = {vid = 0,type = "lv"}}--lv代表改良，star改变星级,basic 为属性
requestInfos.upStar = {sign = "chariot@upStar",params = {vid = 0,bagVids = ""}}
requestInfos.getCostChariot = {sign = "chariot@getSameQuality",params = {vid = 0}}
requestInfos.improve = {sign = "chariot@improve",params = {vid = 0}}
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

local ChariotDevelopData = class("ChariotDevelopData")

function ChariotDevelopData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		params.name = nil
		local param = target.params
		for k,v in pairs(params) do
			param[k] = v
		end
	end

end

function ChariotDevelopData:ctor(  )
	self.listDatas = nil
end

function ChariotDevelopData:LoadListDatas( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetListDatas(data)
		else
			self.listDatas = nil
			print(recv_data.data.msg)
		end
		
		ChariotDevelopMgr.NetWorkDidEnd( net_id )
	end

	checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.getList.sign,requestInfos.getList.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChariotDevelopData:SetListDatas( datas )
	self.listDatas = {} 
	for i=1,#datas do
		if not datas[i].chipNum then
			self.listDatas[#self.listDatas + 1] = datas[i]
		end
	end

end

function ChariotDevelopData:GetListDatas( )
	return self.listDatas
end

function ChariotDevelopData:GetListDataByIndex( index )
	local data = nil

	if self.listDatas then
		data = self.listDatas[index]
	end

	return data
end

function ChariotDevelopData:LoadPlayerChariotInfo( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetPlayerChariotInfo(data)
		else
			self.playerChariotInfo = nil
			print(recv_data.data.msg)
		end
		ChariotDevelopMgr.NetWorkDidEnd( net_id )
	end

	local ret = Network.Send_A_2(requestInfos.getPlayerChariotInfo.sign,requestInfos.getPlayerChariotInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChariotDevelopData:SetPlayerChariotInfo( data )
	self.playerChariotInfo = data
end

function ChariotDevelopData:GetPlayerChariotInfo( )
	return self.playerChariotInfo
end

function ChariotDevelopData:RequestUpStar( net_id )

	local chariot_data = ChariotDevelopMgr.view.cur_chariot_info
	local attr_data = self.playerChariotInfo
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			chariot_data.star = chariot_data.star + 1
			local data = recv_data.data
			self:SetUpStarInfo(chariot_data, attr_data)
		else
			self.upStarInfo = nil
			print(recv_data.data.msg)
		end
		ChariotDevelopMgr.NetWorkDidEnd( net_id )
	end
	print("requestInfos.RequestUpStar.sign")
	local ret = Network.Send_A_2(requestInfos.upStar.sign,requestInfos.upStar.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChariotDevelopData:SetUpStarInfo( info,attr_info )
	self.upStarInfo = clone(info)
	self.upStarInfo.cur = attr_info.current
	self.upStarInfo.next = attr_info.next
	local name_info = nil
	local star = self.upStarInfo.star
	for i=1,#attr_info.starName do
		name_info = attr_info.starName[i]
		if name_info.level == star then
			self.upStarInfo.specialAdd = name_info.specialAdd
			break
		end
	end
	self.upStarInfo.specialName = name_info.name
	self.upStarInfo.skillInfo = attr_info.skillInfo
end

function ChariotDevelopData:GetUpStarInfo(  )
	return self.upStarInfo
end

function ChariotDevelopData:RequestCostChariot( net_id )

	local chariot_data = ChariotDevelopMgr.view.cur_chariot_info
	local attr_data = self.playerChariotInfo
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetCostChariots(data, attr_data)
		else
			self.costChariots = nil
			print(recv_data.data.msg)
		end
		ChariotDevelopMgr.NetWorkDidEnd( net_id )
	end
	print("requestInfos.RequestUpStar.sign")
	local ret = Network.Send_A_2(requestInfos.getCostChariot.sign,requestInfos.getCostChariot.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChariotDevelopData:SetCostChariots( info,attr_info )
	self.costChariots = info.chariotList
end

function ChariotDevelopData:GetCostChariots(  )
	return self.costChariots
end


function ChariotDevelopData:RequestImprove( net_id )

	local chariot_data = ChariotDevelopMgr.view.cur_chariot_info
	local attr_data = self.playerChariotInfo
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			chariot_data.lv = chariot_data.lv + 1
			local data = recv_data.data
			self:SetImproveInfo(chariot_data, attr_data)
		else
			self.improve_info = nil
		end
		ChariotDevelopMgr.NetWorkDidEnd( net_id )
	end

	local ret = Network.Send_A_2(requestInfos.improve.sign,requestInfos.improve.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChariotDevelopData:SetImproveInfo( info,attr_info )
	self.improve_info = clone(info)
	self.improve_info.cur = attr_info.current
	self.improve_info.next = attr_info.next
	self.improve_info.magicWeapon = attr_info.magicWeapon
end

function ChariotDevelopData:GetImproveInfo( )
	return self.improve_info
end

return ChariotDevelopData
