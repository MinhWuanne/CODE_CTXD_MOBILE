--国家buff
WBuffMgr = WBuffMgr or {}

function WBuffMgr.Init()
	WBuffMgr.buffList = {}
end

function WBuffMgr.Start()

end

function WBuffMgr.Over()
	WBuffMgr.FreeList()
end

function WBuffMgr.Free()
	WBuffMgr.FreeList()
end

function WBuffMgr.FreeList()
	WBuffMgr.buffList = {}
end

function WBuffMgr.InitBuffList(list)
	WBuffMgr.buffList = {}
	if list then
		for i=1,#list do
			local data = list[i]
			local force = data.forceId
			WBuffMgr.buffList[force] = WBuffMgr.buffList[force] or {}
			local temp = WBuffMgr.buffList[force]
			temp[data.id] = data
		end
	end
	WBuffMgr.RefreshBuffEffects()
end

function WBuffMgr.RefreshBuffEffects( id,force )
	local force_arr = {}
	if id then
		for k,v in pairs(WBuffMgr.buffList) do
			if v[id] then
				force_arr[k] = true
			end
		end
	else
		force_arr = {1,2,3}
	end
		
	if force and force_arr[force] then
		force_arr = {force}
	end

	WArmyMgr.RefreshBuff(force_arr)
end

function WBuffMgr.GetBuffById( id,force )
	if not id then
		return
	end
	local buff_datas = nil 
	for k,v in pairs(WBuffMgr.buffList) do
		if v[id] then
			buff_datas = buff_datas or {}
			buff_datas[#buff_datas + 1] = v[id]
		end
	end
	if buff_datas and force then
		buff_datas = buff_datas[force]
	end
	return buff_datas
end
--添加buff
function WBuffMgr.PushBuffAdd(data)
	local buffDatas = WBuffMgr.GetBuffById(data.id,data.forceId)
	if not buffDatas then
		WBuffMgr.buffList[data.forceId] = WBuffMgr.buffList[data.forceId] or {}
		WBuffMgr.buffList[data.forceId][data.id] = data
	end
	WBuffMgr.RefreshBuffEffects( data.id )
end

--修改buff
function WBuffMgr.PushBuffChange(data)
	local buffData = WBuffMgr.GetBuffById(data.id,data.force)
	--add
	if not buffData then
		WBuffMgr.buffList[data.forceId] = WBuffMgr.buffList[data.forceId] or {}
		WBuffMgr.buffList[data.forceId][data.id] = data
	--change
	else
		WBuffMgr.buffList[data.forceId][data.id] = data
	end
	--刷新特效
	WBuffMgr.RefreshBuffEffects( data.id , data.forceId )
end

--移除buff
function WBuffMgr.PushBuffRemove( data )
	local buffData = WBuffMgr.GetBuffById(data.id,data.force)
	if buffData and data.id and data.force then
		local temp = WBuffMgr.buffList[data.forceId]
		if not temp or not temp[data.id] then
			return
		end
		WBuffMgr.buffList[data.forceId][data.id] = nil
		WBuffMgr.RefreshBuffEffects( data.id,data.force )
	end
end

------------------------------------------------------public--------------------------------------------------
function WBuffMgr.GetBuffByForceId( fid )
	return WBuffMgr.buffList[fid]
end

function WBuffMgr.CheckArmyBuffByForceId( fid )
	local buffData = WBuffMgr.GetBuffById(1,fid)
	return buffData ~= nil
end
