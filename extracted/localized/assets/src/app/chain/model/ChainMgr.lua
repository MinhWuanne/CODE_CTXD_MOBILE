ChainMgr = tableEx("ChainMgr",ChainMgr)

ChainMgr.chainTypes = {
	EQUIPMENT_QULITY = 1,
	EQUIPMENT_AWKENING = 2,
	TREASURE_AWKENING = 3, 
	GENERALS_QULITY =4, 
	TREASURE_UPLEVEL = 5,
	TREASURE_STAR = 6,
	OFFICIAL_LEVEL = 7, 
	RED_GENERALS = 8,
	GOD_GENERALS = 9,
	DECO_LV = 10,
}--1装备品质  2装备觉醒 3宝物觉醒 4 武将品质 5 宝物强化 6 宝物精炼 7晋升等级 8红将连锁 9金将连锁 9命格升级

function ChainMgr.Init()
	ChainMgr.operationQueue = {}
	
end

function ChainMgr.Free()
    ChainMgr.operationQueue = nil
    ChainMgr.jump_type = nil
end

function ChainMgr.Start(type)
	Utils.SetLogTagEnable("Chain",false)
    Utils.DebugLog("Chain","ChainMgr->Start")
    -- ChainMgr.defaultType = type
    -- ChainMgr.pray_idx = 1
    
    type = type or ChainMgr.chainTypes["GOD_GENERALS"]
    ChainMgr.CheckAllKeys()
    if ChainMgr.jump_type then
    	type = ChainMgr.jump_type
    	ChainMgr.jump_type = nil
    end
    print("ChainMgr.Start")
    print(type)
    ChainMgr.dataMgr = require("src.app.chain.model.ChainData").new()
    ChainMgr.view = require("src.app.chain.view.ChainView").new(type)

    -- ChainMgr.LoadViewInfo(type)
    UITitle.SetTitle("ChainMgr","chain.layout",0,"title_qianhualiansuo")
end

function ChainMgr.Over()
    Utils.DebugLog("Chain","ChainMgr->Over")
    if ChainMgr.view then
	   	ChainMgr.view:Destory()
	    ChainMgr.view = nil
	    ChainMgr.dataMgr = nil
	    ChainMgr.defaultType = nil
	end
end

--[[
	界面信息相关
]]
function ChainMgr.LoadViewInfo( type )
	Utils.DebugLog("Chain","ChainMgr.LoadViewInfo")
	Utils.DebugLog("Chain",type)
	ChainMgr.cur_type = type
	local params = {}
	params.name = "getArmyChain"
	params.type = type
	ChainMgr.dataMgr:SetRequestParams(params)

	ChainMgr.operationQueue[#ChainMgr.operationQueue + 1] = ChainMgr.TryToShowView
	ChainMgr.dataMgr:LoadListDatas()
end

function ChainMgr.TryToShowView(  )
	
	local viewDatas = ChainMgr.dataMgr:GetListDatas()
	if viewDatas then
		--显示操作
		ChainMgr.view:RefreshView(viewDatas)
		if ChainMgr.defaultType then
			ChainMgr.view:TurnToPrayByIdx(ChainMgr.defaultType)
			ChainMgr.defaultType = nil
		end
	end

end

function ChainMgr.GetInitDes( type )
	type = type or ChainMgr.cur_type
	local des = "hero_armys_chain_init_tip"..type
	return Utils.GenerateHtmlStr(
                {des, "new_common2_24", 24}
            )
end

function ChainMgr.CheckAllKeys( )
	ChainMgr.allKeys = {} 
	local keys = {
        "GOD_GENERALS",
        "RED_GENERALS",
        "GENERALS_QULITY",
        "EQUIPMENT_QULITY",
        "EQUIPMENT_AWKENING",
        "TREASURE_AWKENING",
        "TREASURE_UPLEVEL",
        "TREASURE_STAR",
        "OFFICIAL_LEVEL",
        "DECO_LV",
    }
	local enables = {
						VersionMgr.IsEnable(VersionMgr.FuncEnum.JJXT),
						VersionMgr.IsEnable(VersionMgr.FuncEnum.SPHJ),
						true,
						true,
						true,
						true,
						true,
						true,
						true,
						VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE)
					}
	for i=1,#keys do
		local enable = enables[i]
		if enable then
			ChainMgr.allKeys[#ChainMgr.allKeys + 1] = keys[i]
		end
	end

end

function ChainMgr.GetAllKeys(  )
	return ChainMgr.allKeys
end

function ChainMgr.GetHerosDatasByIdx( idx )
	return ChainMgr.dataMgr:GetHerosDatasByIdx(idx)
end


function ChainMgr.EnterToStrengthen( heroid )

	local type = nil
	local tab_index = nil
	local mgr = "EquipmentMgr"
	local args = {heroid}
	if ChainMgr.cur_type == ChainMgr.chainTypes.EQUIPMENT_QULITY  then
		args[2] = 1
		args[3] = 2
	elseif ChainMgr.cur_type == ChainMgr.chainTypes.EQUIPMENT_AWKENING then
		args[2] = 1
		args[3] = 1
	elseif ChainMgr.cur_type == ChainMgr.chainTypes.TREASURE_AWKENING then
		args[2] = 5
		args[3] = 0
	elseif ChainMgr.cur_type == ChainMgr.chainTypes.GENERALS_QULITY then
		mgr = "HeroMgr"
		args[2] = "Quality"
	elseif ChainMgr.cur_type == ChainMgr.chainTypes.TREASURE_UPLEVEL then
		args[2] = 5
		args[3] = 1
	elseif ChainMgr.cur_type == ChainMgr.chainTypes.TREASURE_STAR then
		args[2] = 5
		args[3] = 3
	elseif ChainMgr.cur_type == ChainMgr.chainTypes.OFFICIAL_LEVEL then
		mgr = "HeroMgr"
		if VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE) then
			args[2] = 4
		else
			args[2] = 3
		end
	elseif ChainMgr.cur_type == ChainMgr.chainTypes.RED_GENERALS or ChainMgr.cur_type == ChainMgr.chainTypes.GOD_GENERALS then
		mgr = "HeroFormationMgr"
		args[1] = 0
	elseif ChainMgr.cur_type == ChainMgr.chainTypes.DECO_LV then
		mgr = "SuitsMgr"
		args[2] = nil
		args[3] = 1
	end
	ChainMgr.jump_type = ChainMgr.cur_type
	Utils.DebugLog("Chain","ChainMgr.EnterToStrengthen")
    PageMgr.OpenMgr(mgr, args)
end

function ChainMgr.GetCurType()
	return ChainMgr.cur_type
end

function ChainMgr.NetWorkDidOver()
	if ChainMgr.operationQueue[1] then
		local cal = ChainMgr.operationQueue[1]
		cal()
		table.remove(ChainMgr.operationQueue,1)
	end 
end

function ChainMgr.GetTypeText( type )
	type = type or ChainMgr.cur_type
	--1装备品质  2装备觉醒 3宝物觉醒 4 武将品质 5 宝物强化 6 宝物精炼 
	local texts = {"hero_armys_chain_equip_quality",
					"hero_armys_chain_equip_star",
					"hero_armys_chain_treasure_quality",
					"hero_armys_chain_hero_quality",
					"hero_armys_chain_treasure_level",
					"hero_armys_chain_treasure_star",
					"hero_armys_chain_official_level",
					"hero_armys_chain_red_hero_limit_tip",
					"hero_armys_chain_god_hero_limit_tip"
				}
	return texts[type]
end

function ChainMgr.AccepetPush(data)
	Utils.DebugLog("Chain","AccepetPush")
	Utils.DebugLog("Chain",data)
	local current = data.achieve[1]
	local level = current.lv
	local typeStr = ChainMgr.GetTypeText( current.type )
	local content = "装备连锁到达"
	content = typeStr..content..level.."级"
	-- MessageInfo.ShowMsgError(content)

	if ChainMgr.view == nil then
		return
	end

	ChainMgr.LoadViewInfo(ChainMgr.cur_type)
end
