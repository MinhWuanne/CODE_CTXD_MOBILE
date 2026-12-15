local requestInfos = {}
requestInfos.getList = {sign = "chariot@getPlayerChariotsList",params = nil}
requestInfos.chariotRecruit = {sign = "hero@chariotRecruit",params = {chariotId = 0}}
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

local ChariotQueData = class("ChariotQueData")

function ChariotQueData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		params.name = nil
		local param = target.params
		for k,v in pairs(params) do
			param[k] = v
		end
	end

end

function ChariotQueData:ctor(  )
	self.listDatas = nil
end

function ChariotQueData:LoadListDatas( net_id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetListDatas(data)
		else
			self.listDatas = nil
			print(recv_data.data.msg)
		end
		ChariotQueMgr.NetWorkDidEnd( net_id )
	end

	checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.getList.sign,requestInfos.getList.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChariotQueData:SetListDatas( datas )
	self.listDatas = datas
	-- local nextLock = datas.nextLockedChariot
	-- if nextLock and nextLock.chariotId then
	-- 	nextLock.itemId = nextLock.chariotId
	-- 	nextLock.type = nextLock.picType
	-- 	nextLock.lock = true
	-- 	nextLock.armyId = 0
	-- 	nextLock.star = 0
	-- 	nextLock.lv = 0
	-- 	self.listDatas[#self.listDatas + 1] = nextLock
	-- end
	-- for i=1,#nextLock do
	-- 	local data = nextLock[i]
	-- 	local id = data.chariotId
	-- 	for i=1,#self.listDatas do
	-- 		local _data = self.listDatas[i]
	-- 		if id == _data.itemId then
	-- 			_data.lockedLv = data.lockedLv
	-- 			_data.lock = true
	-- 			-- table.remove(self.listDatas,i)
	-- 			-- table.insert(self.listDatas,1,_data)
	-- 			break
	-- 		end
	-- 	end
	-- end
end

function ChariotQueData:GetListDatas( )
	return self.listDatas
end

function ChariotQueData:GetDataById( id )
	local data = nil
	for i=1,#self.listDatas do
		data = self.listDatas[i]
		if data.chariotId == id then
			break
		end
	end
	return data
end

function ChariotQueData:GetListDataByIndex( index )
	local data = nil

	if self.listDatas then
		data = self.listDatas[index]
	end

	return data
end

function ChariotQueData:RequestChariotRecruit( net_id )
	local id = requestInfos.chariotRecruit.params.chariotId
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetRecruitData(recv_data.data,id)
		else
			print(recv_data.data.msg)
		end
		ChariotQueMgr.NetWorkDidEnd( net_id )
	end
	self.recruit_data = nil
	checkRequestParams(requestInfos.chariotRecruit)
	local ret = Network.Send_A_2(requestInfos.chariotRecruit.sign,requestInfos.chariotRecruit.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChariotQueData:SetRecruitData( info,id )
	self.recruit_data = self:GetDataById(id)
	if self.recruit_data then
		self.recruit_data.basicAttr = info.basicAttr
	end
end	

function ChariotQueData:IsRecruitSucc( )
	return self.recruit_data
end

return ChariotQueData
