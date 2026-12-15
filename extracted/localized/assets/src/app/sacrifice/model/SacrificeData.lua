
--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "Pray@getList",params = nil}
requestInfos.pray = {sign = "pray@doPray",params = {type = 0,param = 0,times = 1}}

local function TimeOut( )
	SacrificeMgr.NetWorkDidOver()
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

--[[
<Translate ID="sacrifice_pray_type_name_1" text="金币祭祀" />
<Translate ID="sacrifice_pray_type_name_2" text="装备祭祀" />
<Translate ID="sacrifice_pray_type_name_3" text="宝物祭祀" />
<Translate ID="sacrifice_pray_type_name_4" text="宝箱祭祀" />
]]

local earth_types = {3,2,4,1}
local sky_types = {5,6,7,11}
local types = {}
local pray_idx = 0

local earth_func = {22,20,21,19}
local sky_func = {52,51,57,70}
local fucids = {}
--[[
{
"type":1, 祭祀类型，1功勋宝箱2装备3金币4宝物
"param":0 //type=1时，表示功勋宝箱ID
}
]]


local checkRequestParams = function ( request )
	
	if request.params then
		for k,v in pairs(request.params) do
			-- print(k)
			-- print(v)
		end
	end

end

local SacrificeData = class("SacrificeData")

--heaven , earth

function SacrificeData:ctor( str )
	self.ListDatas = nil
	str = str or "earth"
	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil

	if str ~= "earth" then
		types = clone(sky_types)
		fucids = clone(sky_func)
		if not VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE) then
			types[4] = nil
			fucids[4] = nil
		end
	else
		types = earth_types
		fucids = earth_func
	end

	self.extra = str
end

function SacrificeData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		
		end
	end
end

function SacrificeData:GetPrayTypeByIdx( idx )
	pray_idx = idx

	return types[pray_idx]
end

function SacrificeData:GetIdxByPrayType( type )
	local idx = 1
	for i=1,#types do
		if type == types[i] then
			idx = i
			break
		end
	end
	return idx
end

function SacrificeData:LoadListDatas()

	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Sacrifice",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data.prayList)
		else
			self.ListDatas = nil
			Utils.DebugLog("Sacrifice",recv_data.data.msg)
		end
		SacrificeMgr.NetWorkDidOver()
	end
	checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(self.extra..requestInfos.getList.sign,requestInfos.getList.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function SacrificeData:SetListDatas( datas )
	self.ListDatas = {}
	local idx = 0
	local count = #types
	for i=1,#datas do
		if count == 0 then
			break
		end
		Utils.DebugLog("Sacrifice","SacrificeData"..i)
		local data = {}
		data.type = datas[i].type
		data.freeNum = datas[i].freeNum
		data.prayNum = datas[i].buyNum
		data.diamond = datas[i].diamond
		data.vipMaxNum = datas[i].vipMaxNum
		data.nextMaxNum = datas[i].nextVipMaxNum
		data.switchList = datas[i].switchList
		data.multDiamond = datas[i].fivePrayCost or 5000
		for index = 1,#types do
			if types[index] == data.type then
				idx = index
				count = count - 1
				break
			end
		end
		self.ListDatas[idx] = data
	end
end

function SacrificeData:CheckOpen( idx )
	local fucid = fucids[idx]
	local str = nil
	if not UnLockMgr.GetUnLockState(fucid) then
		str = UnLockMgr.GetUnLockDesc(fucid)
        return str
    end
    return str
end

function SacrificeData:GetListDatas(  )
	return self.ListDatas
end

function SacrificeData:LoadPrayDataByTenPray(  )
	-- body
end

function SacrificeData:LoadPrayData()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetPrayData(recv_data.data)
		else
			self.prayData = {isFree = false,diamond = 0,pray = {}}
			Utils.DebugLog("Sacrifice",recv_data.data.msg)
		end

		SacrificeMgr.NetWorkDidOver()
	end
	
	self.rewardDatas = nil
	checkRequestParams(requestInfos.pray)
	local ret = Network.Send_A_2(requestInfos.pray.sign,requestInfos.pray.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function SacrificeData:SetPrayData( datas )
	self.prayData.isFree = datas.isFree
	self.prayData.diamond = datas.diamond
	self.prayData.pray.type = datas.pray.type
	self.prayData.pray.freeNum = datas.pray.freeNum
	self.prayData.pray.prayNum = datas.pray.buyNum
	self.prayData.pray.diamond = datas.pray.diamond
	self.prayData.pray.fivePrayCost = datas.pray.fivePrayCost

	self.rewardDatas = {}

	self.rewardDatas.level_lucky = 1
	local temp = nil

	for idx=1,#datas.rewardList do
		
		temp = datas.rewardList[idx]

		if temp.tag and temp.tag > self.rewardDatas.level_lucky then
			self.rewardDatas.level_lucky = temp.tag
		end

		local data = {}

		if temp.to then
			data.type = temp.to.type
			data.itemId = temp.to.itemId
			data.num = temp.to.num
			data.pic = temp.to.pic
			data.quality = temp.to.quality
			data.name = temp.to.name
			data.intro = temp.to.intro
			data.introAdditional = temp.to.introAdditional
			data.expireDays = temp.to.expireDays
			data.price = temp.to.price
			data.rare = temp.to.rare
		else
			data.type = temp.type
			data.itemId = temp.itemId
			data.num = temp.num
			data.pic = temp.pic
			data.quality = temp.quality
			data.name = temp.name
			data.intro = temp.intro
			data.introAdditional = temp.introAdditional
			data.expireDays = temp.expireDays
			data.price = temp.price
			data.rare = temp.rare
		end
		self.rewardDatas[idx] = data
	end

	self:UpdateListDataByData(self.prayData.pray)
end

function SacrificeData:GetPrayData()

	return self.prayData,self.rewardDatas
end

function SacrificeData:UpdateListDataByData( data )
	local idx = pray_idx
	local target = self.ListDatas[idx]

	target.type = data.type
	target.freeNum = data.freeNum
	target.prayNum = data.prayNum
	target.diamond = data.diamond
	target.multDiamond = data.fivePrayCost
end

function SacrificeData:GetPrayCostByIdx( idx,times )

	Utils.DebugLog("Sacrifice",idx)
	Utils.DebugLog("Sacrifice",self.ListDatas)
	print(idx)
	print(self.ListDatas)
	times = times or 1
	local data = self.ListDatas[idx]

	local cost = 0
	if data.freeNum < times then
		if times > 1 then 
			cost = data.multDiamond
		else
			cost = data.diamond
		end
	end
	-- print("SacrificeData:GetPrayCostByIdx")
	-- print(data.multDiamond)
	return cost,data.freeNum
end

function SacrificeData:GetLeftPrayNumByIdx( idx )
	local data = self.ListDatas[idx]
	local max = data.vipMaxNum + data.freeNum
	local use = data.prayNum
	return max - use
end

function SacrificeData:GetCurrentAndNextPrayLimitNumByIdx( idx )
	local data = self.ListDatas[idx]

	return data.vipMaxNum,data.nextMaxNum
end

function SacrificeData:CheckPrayByIdx( idx )

	local diamond = ValueModify.GetValue(ValueModify.type.diamond)

	local cost = self:GetPrayCostByIdx(idx)

	return diamond - cost 
end

return SacrificeData
