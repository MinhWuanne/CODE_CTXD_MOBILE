SacrificeMgr = tableEx("SacrificeMgr",SacrificeMgr)

SacrificeMgr.prayTypes = {Gold = 3,Equipment = 2,Treasure = 4, Honor = 1,TreasureRefining = 5,EquipmentRefining = 6,Official = 7}

function SacrificeMgr.Init()
	SacrificeMgr.operationQueue = {}
	SacrificeMgr.buyType = nil
    SacrificeMgr.defaultType = nil
    SacrificeMgr.accessType = nil
end

function SacrificeMgr.Free()
    SacrificeMgr.operationQueue = nil
    SacrificeMgr.buyType = nil

    if SacrificeMgr.view then
    	SacrificeMgr.view:Destory()
    end
    SacrificeMgr.view = nil
    SacrificeMgr.defaultType = nil
    SacrificeMgr.accessType = nil
end

function SacrificeMgr.Start(type,ext_str)
	Utils.SetLogTagEnable("Sacrifice",false)
    Utils.DebugLog("Sacrifice","SacrificeMgr->Start")
    SacrificeMgr.accessType = type
    SacrificeMgr.defaultType = type or SacrificeMgr.prayTypes.Honor
    SacrificeMgr.pray_idx = 1
    SacrificeMgr.is_sky = ext_str ~= nil
    SacrificeMgr.dataMgr = require("src.app.sacrifice.model.SacrificeData").new(ext_str)
    SacrificeMgr.LoadViewInfo(SacrificeMgr.CheckShow)
end

function SacrificeMgr.Over()
    Utils.DebugLog("Sacrifice","SacrificeMgr->Over")
    if SacrificeMgr.view then
   		SacrificeMgr.view:Destory()
    	SacrificeMgr.view = nil
    	SacrificeMgr.dataMgr = nil
    	SacrificeMgr.defaultType = nil
	end
end

function SacrificeMgr.CheckShow( )
	local viewDatas = SacrificeMgr.dataMgr:GetListDatas()
	if viewDatas then

		if SacrificeMgr.accessType == nil and not GuideMgr.inGuide then
			SacrificeMgr.CheckDefaultType(viewDatas)
		end
		
		SacrificeMgr.view = require("src.app.sacrifice.view.SacrificeView").new(SacrificeMgr.is_sky)
		UITitle.SetTitle("SacrificeMgr","sacrifice.layout",1,"title_jisi")
		SacrificeMgr.TryToShowView()
		GuideMgr.CheckShow()
	else
		PageMgr.CloseMgr()
	end
end

--free is first!
function SacrificeMgr.CheckDefaultType( datas )
	if datas then
		for i=1,#datas do
			local data = datas[i]
			if data.freeNum > 0 then
				SacrificeMgr.defaultType = data.type
				break
			end
		end
	end
end

--[[
	界面信息相关
]]
function SacrificeMgr.LoadViewInfo( calBack )
	calBack = calBack or SacrificeMgr.TryToShowView
	SacrificeMgr.operationQueue[#SacrificeMgr.operationQueue + 1] = calBack
	SacrificeMgr.dataMgr:LoadListDatas()
end

function SacrificeMgr.TryToShowView(  )
	
	local viewDatas = SacrificeMgr.dataMgr:GetListDatas()
	if viewDatas then
		--显示操作
		SacrificeMgr.view:RefreshViewByDatas(viewDatas)
		if SacrificeMgr.defaultType then
			SacrificeMgr.view:TurnToPrayByIdx(SacrificeMgr.defaultType)
			SacrificeMgr.defaultType = nil
		end
	end

end

--[[
	祭祀相关
]]

--[[
	0不用弹出
	1祭祀花费元宝提示
	2元宝不足提示
	3祭祀次数不足
	]]
local prayBuyStatue = {free = 0,needCost = 1,unPay = 2,unBuy = 3}

function SacrificeMgr.TryToPray( times,is_just_show )
	local idx = SacrificeMgr.pray_idx
	times = times or 1

	if idx < 1 then
		return
	end

	local statue = prayBuyStatue.free
	local extern = nil
	local leftPrayNum = SacrificeMgr.dataMgr:GetLeftPrayNumByIdx(idx)
	local data = SacrificeMgr.GetDataByIdx( idx )

	local cost = SacrificeMgr.GetCostByIdx(nil,times)
	print("TryToPray")
	print(leftPrayNum)
	
	if cost > 0 then
		--显示操作
		local left = SacrificeMgr.dataMgr:CheckPrayByIdx(idx)
		print(left)
		statue = prayBuyStatue.needCost

		if left < 0 then
			statue = prayBuyStatue.unPay
			leftPrayNum  = 1
		--选确认后一次，就不用再提示花费
		else
			--{Gold = 0,Equipment = 1,Treasure = 2, Honor = 8,TreasureRefining = 3,EquipmentRefining = 4,Official = 5}

			local cost_types = {
				[3] = CostLimitMgr.Type.SacrificeCoin,
				[2] = CostLimitMgr.Type.SacrificeEquipment,
				[4] = CostLimitMgr.Type.SacrificeTreasure,
				[1] = CostLimitMgr.Type.SacrificeExp,
				[5] = CostLimitMgr.Type.SacrificeTreasureRefine,
				[6] = CostLimitMgr.Type.SacrificeEquipmentRefine,
				[7] = CostLimitMgr.Type.SacrificeFeat,
				[11] = CostLimitMgr.Type.SacrificeSuitsExp
			}

			local function cb( ... )
				SacrificeMgr.Pray(times,is_just_show)
			end

			CostLimitMgr.CostDiamond(cost_types[data.type], cost, cb)
			return
		end
	end

	if leftPrayNum < times then
		extern = {}
		extern.cur,extern.next = SacrificeMgr.dataMgr:GetCurrentAndNextPrayLimitNumByIdx(idx)
		statue = prayBuyStatue.unBuy
		cost = 1
	end

	if cost == 0 then
		SacrificeMgr.Pray(times,is_just_show)
	else
		SacrificeMgr.view:ShowTipsByStatue(statue,cost,extern,times)
	end

end

function SacrificeMgr.Pray( times,is_just_show )
	local idx = SacrificeMgr.pray_idx
	local params = {}
	params.name = "pray"
	params.type = SacrificeMgr.dataMgr:GetPrayTypeByIdx(idx)
	params.param = 0
	params.times = times
	SacrificeMgr.operationQueue[#SacrificeMgr.operationQueue + 1] = function ( ... )
		SacrificeMgr.TryToShowPrayRewardView(is_just_show)
	end

	SacrificeMgr.dataMgr:SetRequestParams(params)
	SacrificeMgr.dataMgr:LoadPrayData()
end

function SacrificeMgr.TryToShowPrayRewardView( is_just_show )
	local prayData,rewardDatas = SacrificeMgr.dataMgr:GetPrayData()

	if rewardDatas then
		--显示操作
		if is_just_show then
			SacrificeMgr.view:ShowReward(rewardDatas)
		else
			SacrificeMgr.view:PlayRewardEffects(rewardDatas)
		end
	end

end

function SacrificeMgr.GetDataByIdx( idx )
	local viewDatas = SacrificeMgr.dataMgr:GetListDatas()
	return viewDatas[idx]
end

function SacrificeMgr.GetCostByIdx( idx,times )
	idx = idx or SacrificeMgr.pray_idx
	return SacrificeMgr.dataMgr:GetPrayCostByIdx(idx,times)
end

function SacrificeMgr.CheckIsOpen( idx )
	idx = idx or SacrificeMgr.pray_idx
	return SacrificeMgr.dataMgr:CheckOpen(idx)
end


function SacrificeMgr.SetPrayIdx( idx , key )
	SacrificeMgr.pray_idx = idx
	SacrificeMgr.pray_key = key
end

function SacrificeMgr.GetPrayIdx( )
	return SacrificeMgr.pray_idx,SacrificeMgr.pray_key
end

function SacrificeMgr.SetDefaultBuyType(type)
	SacrificeMgr.buyType = type
end

function SacrificeMgr.NetWorkDidOver()
	if SacrificeMgr.operationQueue[1] then
		local cal = SacrificeMgr.operationQueue[1]
		cal()
		table.remove(SacrificeMgr.operationQueue,1)
	end 
end

function SacrificeMgr.ShowVIPView()
	wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
            PageMgr.OpenMgr("ChargeMgr",{ChargeMgr.types.Vip})
        end, 0.25, true)
end
