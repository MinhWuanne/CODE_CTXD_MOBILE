local requestInfos = {}
requestInfos.getList = {sign = "bigEvent@getList",params = nil}
requestInfos.getSpecifiedInfo = {sign = "bigEvent@getSpecifiedInfo",params = {type = " "}}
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

local KirinCourtData = class("KirinCourtData")

function KirinCourtData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		params.name = nil
		local param = target.params
		for k,v in pairs(params) do
			param[k] = v
		end
	end

end

function KirinCourtData:ctor(  )
	self.listDatas = nil
end

function KirinCourtData:LoadListDatas( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetListDatas(data)
		else
			self.listDatas = nil
			print(recv_data.data.msg)
		end
		KirinCourtMgr.NetWorkDidEnd( net_id )
	end

	checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.getList.sign,requestInfos.getList.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function KirinCourtData:SetListDatas( datas )
	self.listDatas = datas
end

function KirinCourtData:GetListDatas( )
	return self.listDatas
end

function KirinCourtData:GetDataById( id )
	local data = nil
	for i=1,#self.listDatas do
		data = self.listDatas[i]
		if data.chariotId == id then
			break
		end
	end
	return data
end

function KirinCourtData:GetListDataByIndex( index )
	local data = nil

	if self.listDatas then
		data = self.listDatas[index]
	end

	return data
end

function KirinCourtData:RequestSpecifiedInfo( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetSpecifiedData(recv_data.data)
		else
			print(recv_data.data.msg)
		end
		KirinCourtMgr.NetWorkDidEnd( net_id )
	end
	self.recruit_data = nil
	checkRequestParams(requestInfos.getSpecifiedInfo)
	local ret = Network.Send_A_2(requestInfos.getSpecifiedInfo.sign,requestInfos.getSpecifiedInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function KirinCourtData:SetSpecifiedData( info )
	self.recruit_data = info
end	

function KirinCourtData:GetSpecifiedData( )
	return self.recruit_data
end

return KirinCourtData
