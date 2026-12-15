--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getNationView = {sign = "nation@getNationView",params = nil}
requestInfos.saveNotice = {sign = "nation@saveNotice",params = {notice  = nil}}
requestInfos.saveQQ = {sign = "nation@saveQQ",params = {qq  = nil}}
requestInfos.saveWeixin = {sign = "nation@saveWeixin",params = {weixin  = nil}}
requestInfos.upgrade = {sign = "nation@upgrade",params = nil}
requestInfos.killRank = {sign = "nation@killRank",params = {pageNo = 0}}
requestInfos.getUnionInfo = {sign = "getWorldInfo",params = {nil}}
requestInfos.getNationPrivilege = {sign = "nation@getNationPrivilege",params = {nil}}
requestInfos.allBuff = {sign = "nation@allBuff",params = {nil}}
--王朝
requestInfos.changeDynastyName = {sign = "dynasty@changeName",params = {forceName = ""}}


local checkRequestParams = function ( request )
	Utils.DebugLog("NationMgr","checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			Utils.DebugLog("NationMgr",k)
			Utils.DebugLog("NationMgr",v)
		end
	end

end

local NationData = class("NationData")
function NationData:ctor(  )
	self.viewInfos = nil
	self.noticeStr = nil
	self.isUpgrade = false
	self.rankData = nil
end

function NationData:SetRequestParams( params )
Utils.DebugLog("NationMgr","SetRequestParams")
	if type(params) == "table" then
		local target = requestInfos[params.name]
		params.name = nil
		local param = target.params
		for k,v in pairs(params) do
			Utils.DebugLog("NationMgr",k)
			Utils.DebugLog("NationMgr",v)
			param[k] = v
		end
	end

end

local function TimeOut()
	NationMgr.NetWorkDidOver()
 	MessageInfo.ShowMsgError("san_slg_common_time_out")
end

--界面信息
function NationData:LoadViewInfos()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetViewInfos(data)
		else
			self.viewInfos = nil
			Utils.DebugLog("NationMgr",recv_data.data.msg)
		end
		NationMgr.NetWorkDidOver()
	end

	-- checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.getNationView.sign,requestInfos.getNationView.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function NationData:LoadNationUnionInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			
			self:SetNationUnionInfo(data.league)
		else
			self.unionInfo = nil
			Utils.DebugLog("NationMgr",recv_data.data.msg)
		end
		NationMgr.NetWorkDidOver()
	end

	-- checkRequestParams(requestInfos.getList)
	Network.Send_B(requestInfos.getUnionInfo.sign,requestInfos.getUnionInfo.params,recv)
end

function NationData:SetNationUnionInfo( info )
	self.unionInfo = info
end

function NationData:GetNationUnionInfo( ... )
	return self.unionInfo
end

function NationData:SetViewInfos(data)
	self.viewInfos = data
	print("NationData:SetViewInfos")
	print(self.viewInfos)
end

function NationData:GetViewInfos()
	return self.viewInfos
end

--发布公告
function NationData:LoadNoticeInfo()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self.noticeStr = requestInfos.saveNotice.params.notice
		else
			Utils.DebugLog("NationMgr",recv_data.data.msg)
			Utils.Delay(function ( ... )
				MessageInfo.ShowMsgError(recv_data.data.msg)
			end,1)
			self.noticeStr = nil
		end
		NationMgr.NetWorkDidOver()
	end
	self.noticeStr = nil
	checkRequestParams(requestInfos.saveNotice)
	local ret = Network.Send_A_2(requestInfos.saveNotice.sign,requestInfos.saveNotice.params,recv,TimeOut)

	if ret == -1 then
		TimeOut()
	end
end

function NationData:GetNotice()
	return self.noticeStr
end

--修改王朝名字
function NationData:LoadDynastyName( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self.dynastyName = requestInfos.changeDynastyName.params.forceName
		else
			Utils.DebugLog("NationMgr",recv_data.data.msg)
			Utils.Delay(function ( ... )
				MessageInfo.ShowMsgError(recv_data.data.msg)
			end,1)
			self.dynastyName = nil
		end
		NationMgr.NetWorkDidOver()
	end
	self.dynastyName = nil
	local ret = Network.Send_A_2(requestInfos.changeDynastyName.sign,requestInfos.changeDynastyName.params,recv,TimeOut)

	if ret == -1 then
		TimeOut()
	end
end

function NationData:GetDynastyName( )
	return self.dynastyName
end

function NationData:SaveQQInfo()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self.qqStr = requestInfos.saveQQ.params.qq
		else
			Utils.DebugLog("NationMgr",recv_data.data.msg)
			Utils.Delay(function ( ... )
				MessageInfo.ShowMsgError(recv_data.data.msg)
			end,1)
			self.qqStr = nil
		end
		NationMgr.NetWorkDidOver()
	end
	self.qqStr = nil
	checkRequestParams(requestInfos.saveQQ)
	local ret = Network.Send_A_2(requestInfos.saveQQ.sign,requestInfos.saveQQ.params,recv,TimeOut)

	if ret == -1 then
		TimeOut()
	end
end

function NationData:GetQQ()
	return self.qqStr
end

function NationData:SaveWeiXinInfo()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self.wxStr = requestInfos.saveWeixin.params.weixin
		else
			Utils.DebugLog("NationMgr",recv_data.data.msg)
			Utils.Delay(function ( ... )
				MessageInfo.ShowMsgError(recv_data.data.msg)
			end,1)
			self.wxStr = nil
		end
		NationMgr.NetWorkDidOver()
	end
	self.wxStr = nil
	checkRequestParams(requestInfos.saveWeixin)
	local ret = Network.Send_A_2(requestInfos.saveWeixin.sign,requestInfos.saveWeixin.params,recv,TimeOut)

	if ret == -1 then
		TimeOut()
	end
end

function NationData:GetWeiXin()
	return self.wxStr
end


--国家升级
function NationData:LoadUpgrade()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self.isUpgrade = true
		else
			Utils.DebugLog("NationMgr",recv_data.data.msg)
		end
		NationMgr.NetWorkDidOver()
	end
	self.isUpgrade = false
	-- checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.upgrade.sign,requestInfos.upgrade.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function NationData:IsUpgrade(data)
	return self.isUpgrade
end

--国家杀敌榜
function NationData:LoadRankInfos()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetRankDatas(data)
		else
			Utils.DebugLog("NationMgr",recv_data.data.msg)
		end
		NationMgr.NetWorkDidOver()
	end

	-- checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.killRank.sign,requestInfos.killRank.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function NationData:SetRankDatas(data)
	self.rankData = data
end

function NationData:GetRankDatas()
	return self.rankData
end

function NationData:LoadNationPrivilege( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetNationPreviewDatas(data.privilege)
		else
			Utils.DebugLog("NationMgr",recv_data.data.msg)
		end
		NationMgr.NetWorkDidOver()
	end
	self.previewDatas = nil
	local ret = Network.Send_A_2(requestInfos.getNationPrivilege.sign,requestInfos.getNationPrivilege.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function NationData:SetNationPreviewDatas( datas )
	self.previewDatas = datas
end

function NationData:GetNationPreviewDatas(  )
	return self.previewDatas
end

function NationData:LoadBuffInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetBuffInfo(data.buffs)
		else
			Utils.DebugLog("NationMgr",recv_data.data.msg)
		end
		NationMgr.NetWorkDidOver()
	end
	self.buffInfo = nil
	local ret = Network.Send_A_2(requestInfos.allBuff.sign,requestInfos.allBuff.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function NationData:SetBuffInfo( info )
	self.buffInfo = info
end

function NationData:GetBuffInfo(  )
	return self.buffInfo
end

return NationData