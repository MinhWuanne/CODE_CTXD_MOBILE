BattleSimEnterMgr = tableEx("BattleSimEnterMgr",BattleSimEnterMgr)

BattleSimEnterMgr.WorldBossInfoTabTypes = {
	NATION_RANK = 0,
	PERSION_RANK = 1,
	RESULT =2,
	KILL_RANK = 3, 
}--0国家排名  1个人排名 2战报 3首杀

function BattleSimEnterMgr.Init()
	BattleSimEnterMgr.operationQueue = {}
	
end

function BattleSimEnterMgr.Free()
    BattleSimEnterMgr.operationQueue = nil
    BattleSimEnterMgr.jump_type = nil
    BattleSimEnterMgr.tips = false
end

function BattleSimEnterMgr.Start()
	Utils.SetLogTagEnable("WorldBossInfo",false)
    Utils.DebugLog("WorldBossInfo","BattleSimEnterMgr->Start")
    
    BattleSimEnterMgr.dataMgr = require("src.app.battlesimEnter.model.BattleSimEnterData").new()
    BattleSimEnterMgr.view = require("src.app.battlesimEnter.view.BattleSimEnterView").new()

    BattleSimEnterMgr.LoadBattleHeros(type)
    UITitle.SetTitle("BattleSimEnterMgr","battle_sim_new.layout",0, title_name)
end

function BattleSimEnterMgr.Over()
    Utils.DebugLog("WorldBossInfo","BattleSimEnterMgr->Over")
    if BattleSimEnterMgr.view then
	   	BattleSimEnterMgr.view:Destory()
	    BattleSimEnterMgr.view = nil
	    BattleSimEnterMgr.dataMgr = nil
	    BattleSimEnterMgr.defaultType = nil
	end
end


function BattleSimEnterMgr.LoadBattleHeros(  )
	local params = {}
	BattleSimEnterMgr.operationQueue[params] = BattleSimEnterMgr.ShowBattlePreview
	BattleSimEnterMgr.dataMgr:RequestEndlessBattleHeros(params)
end


function BattleSimEnterMgr.ShowBattlePreview( heros )
	if heros then
		BattleSimEnterMgr.view:Show(heros)
	end
end


function BattleSimEnterMgr.SendEndlessBattleHeros( heros,enemys )
	local params = {}
	params.attFormation = heros
	params.defTroopsInfo = SdkMgr.cjson.encode(enemys)
	params.name = "startSimulatedBattle"
	BattleSimEnterMgr.dataMgr:SetRequestParams(params)
	BattleSimEnterMgr.operationQueue[params] = BattleSimEnterMgr.EnterBattle
	BattleSimEnterMgr.dataMgr:SendSimBattleInfo(params)
end

function BattleSimEnterMgr.EnterBattle( datas )
	PageMgr.EnterScene("BattleScene", Common.Pack(nil, datas, nil, BattleConstants.BattleType.SimNew))
end

function BattleSimEnterMgr.NetWorkDidOver( sign )
	if BattleSimEnterMgr.operationQueue[sign] then
		local cal = BattleSimEnterMgr.operationQueue[sign]
		cal(sign.datas)
		BattleSimEnterMgr.operationQueue[sign] = nil
		sign = nil
	end 
end
