local requestInfos = {}
requestInfos.getList = {sign = "getActivityEntrance",params = nil}

local function TimeOut( )
	if CampaignEntranceMgr.dataMgr then
		CampaignEntranceMgr.TryToShowView()
	end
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

local CampaignEntranceData = class("CampaignEntranceData")

local function SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		params.name = nil
		local param = target.params
		for k,v in pairs(params) do
			param[k] = v
		end

	end

end

function CampaignEntranceData:ctor(  )
	self.listDatas = nil
end

function CampaignEntranceData:LoadListDatas()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetListDatas(data.list)
		else
			self.listDatas = nil
			print(recv_data.data.msg)
		end

		if CampaignEntranceMgr.dataMgr then
			CampaignEntranceMgr.TryToShowView()
		end
	end

	checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.getList.sign,requestInfos.getList.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function CampaignEntranceData:SetListDatas( datas )
	self.listDatas = {}
	--
	for idx = 1, #datas do
		local data = datas[idx]

		if     data.funcId == CampaignEntranceMgr.fucIds.BoundlessDungeon then
			if VersionMgr.IsEnable(VersionMgr.FuncEnum.LSYJ) then
				table.insert(self.listDatas, data)
			end
		elseif data.funcId == CampaignEntranceMgr.fucIds.SuitsChapter then
			if VersionMgr.IsEnable(VersionMgr.FuncEnum.GGZJ) then
				table.insert(self.listDatas, data)
			end
		else
			table.insert(self.listDatas, data)
		end
	end
end

function CampaignEntranceData:GetListDatas( )
	return self.listDatas
end

function CampaignEntranceData:GetListDataByIndex( index )
	local data = nil

	if self.listDatas then
		data = self.listDatas[index]
	end

	return data
end

return CampaignEntranceData
