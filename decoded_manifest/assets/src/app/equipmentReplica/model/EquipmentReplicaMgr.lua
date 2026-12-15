EquipmentReplicaMgr = tableEx("EquipmentReplicaMgr",EquipmentReplicaMgr)

function EquipmentReplicaMgr.Init()
	EquipmentReplicaMgr.lastIndex = -1
end

function EquipmentReplicaMgr.Free()
    EquipmentReplicaMgr.validStoreTypes = nil
	--EquipmentReplicaMgr.curStoreType = EquipmentReplicaMgr.allStoreType.none
	EquipmentReplicaMgr.confirmCalBack = nil
	EquipmentReplicaMgr.netWorkCalBack = nil
	EquipmentReplicaMgr.activeIndex = -1
	EquipmentReplicaMgr.lastIndex = -1
end

function EquipmentReplicaMgr.Start(idx)
	Utils.SetLogTagEnable("EquipmentReplica",false)
	-- EquipmentReplicaMgr.setEnterTypes(EquipmentReplicaMgr.allStoreType.imperialStore)
	EquipmentReplicaMgr.lastIndex = idx or -1
	EquipmentReplicaMgr.netWorkCalBack = {}
	EquipmentReplicaMgr.confirmCalBack = nil
	EquipmentReplicaMgr.activeIndex = -1
	EquipmentReplicaMgr.dataMgr = require("src.app.equipmentReplica.model.equipmentReplicaData").new()
	EquipmentReplicaMgr.view = require("src.app.equipmentReplica.view.equipmentReplicaView").new()
	UITitle.SetTitle("EquipmentReplicaMgr","equipmentReplica.layout",0,"title_bingqizhong")
	GuideMgr.CheckShow()
	-- EquipmentReplicaMgr.view:showTabButton(EquipmentReplicaMgr.validStoreTypes)
	EquipmentReplicaMgr.LoadPlayViewInfo()--EquipmentReplicaMgr.CheckShow
	TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueInBqz)
end

function EquipmentReplicaMgr.Over()
    EquipmentReplicaMgr.validStoreTypes = nil
    
    	
    if EquipmentReplicaMgr.lastIndex < 1 then
    	EquipmentReplicaMgr.dataMgr = nil
    	EquipmentReplicaMgr.netWorkCalBack = nil
    end

    if EquipmentReplicaMgr.view then
        EquipmentReplicaMgr.view:Destory()
        EquipmentReplicaMgr.view = nil
    end

    EquipmentReplicaMgr.confirmCalBack = nil
    EquipmentReplicaMgr.activeIndex = nil
end

function EquipmentReplicaMgr.CheckShow( )
	local datas = EquipmentReplicaMgr.dataMgr:GetInfoDatas()
	if datas then
		EquipmentReplicaMgr.view = require("src.app.equipmentReplica.view.equipmentReplicaView").new()
		UITitle.SetTitle("EquipmentReplicaMgr","equipmentReplica.layout",0,"title_bingqizhong")
		EquipmentReplicaMgr.TryToShowPlayView()
		GuideMgr.CheckShow()
	end
end

function EquipmentReplicaMgr.LoadPlayViewInfo(calBack)
	local requestData = {name = "getInfo"}
	EquipmentReplicaMgr.dataMgr:SetRequestParams(requestData)
	calBack = calBack or EquipmentReplicaMgr.TryToShowPlayView
	EquipmentReplicaMgr.netWorkCalBack[#EquipmentReplicaMgr.netWorkCalBack + 1] = calBack
	EquipmentReplicaMgr.dataMgr:LoadInfoDatas()
end

function EquipmentReplicaMgr.TryToShowPlayView()
	local datas = EquipmentReplicaMgr.dataMgr:GetInfoDatas()

	if datas then
		local targetIndex = EquipmentReplicaMgr.lastIndex

		if targetIndex < 1 then
			targetIndex = EquipmentReplicaMgr.dataMgr:GetTheLastestPlayIndex()
		else
			targetIndex = math.min(#datas.tumulusList, targetIndex)
		end

		EquipmentReplicaMgr.view:ShowViewByDatas(datas,targetIndex)
		EquipmentReplicaMgr.lastIndex = -1
		
	end

end

function EquipmentReplicaMgr.SetActiveIndex( index )
	EquipmentReplicaMgr.activeIndex = index
end

function EquipmentReplicaMgr.GetActiveIndex()
	return EquipmentReplicaMgr.activeIndex
end

function EquipmentReplicaMgr.TryToChallenge()

	local idx = EquipmentReplicaMgr.activeIndex
	Utils.DebugLog("EquipmentReplica","TryToChallenge")
	Utils.DebugLog("EquipmentReplica",idx)
	if idx < 0 or not idx then
		return
	end

	local left = EquipmentReplicaMgr.dataMgr:GetLeftChallengeTimes()

	if left < 1 then
		EquipmentReplicaMgr.view:ShowTips()
		return
	end

	EquipmentReplicaMgr.ChallengeByIdx(idx)
end

function EquipmentReplicaMgr.ChallengeByIdx( idx )
	EquipmentReplicaMgr.lastIndex = EquipmentReplicaMgr.activeIndex
	local playId = EquipmentReplicaMgr.dataMgr:GetPlayIdByIdx(idx)
	local requestData = {name = "previewFight",id = playId, battleType = BattleConstants.BattleType.EquipmentReplica}
	--BattleUIMgr.ChangeBattle(BattleConstants.BattleType.EquipmentReplica, requestData)
    PageMgr.OpenMgr("BattleUIMgr", Common.Pack(requestData, nil))
	-- EquipmentReplicaMgr.dataMgr:SetRequestParams(requestData)
	-- EquipmentReplicaMgr.netWorkCalBack[#EquipmentReplicaMgr.netWorkCalBack + 1] = EquipmentReplicaMgr.TryToEnterPreviewFightView
	-- EquipmentReplicaMgr.dataMgr:LoadPreviewDatas()
end

function EquipmentReplicaMgr.TryToMop()
	local idx = EquipmentReplicaMgr.activeIndex
	if idx < 0 or not idx then
		return
	end

	local left = EquipmentReplicaMgr.dataMgr:GetLeftChallengeTimes()

	if left < 1 then
		EquipmentReplicaMgr.view:ShowTips()
		return
	end

	EquipmentReplicaMgr.MopByIdx(idx)
end

function EquipmentReplicaMgr.MopByIdx(idx)
	local playId = EquipmentReplicaMgr.dataMgr:GetPlayIdByIdx(idx)
	local requestData = {name = "mopUp",id = playId}
	EquipmentReplicaMgr.dataMgr:SetRequestParams(requestData)
	EquipmentReplicaMgr.netWorkCalBack[#EquipmentReplicaMgr.netWorkCalBack + 1] = EquipmentReplicaMgr.MopOver
	EquipmentReplicaMgr.dataMgr:LoadMopDatas()
end

function EquipmentReplicaMgr.MopOver(  )
	local datas = EquipmentReplicaMgr.dataMgr:GetMopDatas()
	
	if datas then
		local data = EquipmentReplicaMgr.dataMgr:GetInfoDatas()
		local left = data.tumulusNum
		EquipmentReplicaMgr.view:SetLeftChallengeNum(left)
		EquipmentReplicaMgr.view:ShowMopRewards(datas)
	end

end

function EquipmentReplicaMgr.GetDataByIdx( idx )
	return EquipmentReplicaMgr.dataMgr:GetItemDataByIdx(idx)
end

function EquipmentReplicaMgr.UnLockItemByIdx( idx )
	EquipmentReplicaMgr.view:ShowUnLockActionByIdx(idx)
end

function EquipmentReplicaMgr.NetWorkDidOver()
	if EquipmentReplicaMgr.netWorkCalBack[1] then
		local cal = EquipmentReplicaMgr.netWorkCalBack[1]
		table.remove(EquipmentReplicaMgr.netWorkCalBack,1)
		cal()
	end 
end
