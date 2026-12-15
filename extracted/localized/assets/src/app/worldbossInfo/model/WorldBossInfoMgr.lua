WorldBossInfoMgr = tableEx("WorldBossInfoMgr",WorldBossInfoMgr)

WorldBossInfoMgr.WorldBossInfoTabTypes = {
	NATION_RANK = 0,
	PERSION_RANK = 1,
	RESULT =2,
	KILL_RANK = 3, 
}--0国家排名  1个人排名 2战报 3首杀

function WorldBossInfoMgr.Init()
	WorldBossInfoMgr.operationQueue = {}
	
end

function WorldBossInfoMgr.Free()
    WorldBossInfoMgr.operationQueue = nil
    WorldBossInfoMgr.jump_type = nil
    WorldBossInfoMgr.tips = false
end

function WorldBossInfoMgr.Start(type, title_name)
	Utils.SetLogTagEnable("WorldBossInfo",false)
    Utils.DebugLog("WorldBossInfo","WorldBossInfoMgr->Start")
    -- WorldBossInfoMgr.defaultType = type
    -- WorldBossInfoMgr.pray_idx = 1
    
    type = type or WorldBossInfoMgr.WorldBossInfoTabTypes["NATION_RANK"]
    WorldBossInfoMgr.dataMgr = require("src.app.worldbossInfo.model.WorldBossInfoData").new()
    WorldBossInfoMgr.view = require("src.app.worldbossInfo.view.WorldBossInfoView").new(type)

    -- WorldBossInfoMgr.LoadViewInfo(type)
    UITitle.SetTitle("WorldBossInfoMgr","boss_rank.layout",0, title_name)
end

function WorldBossInfoMgr.Over()
    Utils.DebugLog("WorldBossInfo","WorldBossInfoMgr->Over")
    if WorldBossInfoMgr.view then
	   	WorldBossInfoMgr.view:Destory()
	    WorldBossInfoMgr.view = nil
	    WorldBossInfoMgr.dataMgr = nil
	    WorldBossInfoMgr.defaultType = nil
	end
end


function WorldBossInfoMgr.LoadViewData( type )
	WorldBossInfoMgr.cur_type = type
	if type == 3 then
		WorldBossInfoMgr.LoadResultData()
	else
		WorldBossInfoMgr.LoadRankData(type)
	end

end

--排行榜相关
function WorldBossInfoMgr.ShowPlayerInfo( idx )
	local info = nil
	local datas = WorldBossInfoMgr.dataMgr:GetRankListDatas(WorldBossInfoMgr.cur_type)
	if idx then
		info = datas[idx + 1]
	else
		info = datas.self
	end

	local playerId = info.playerId
	UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.NORMAL, playerId)
end

function WorldBossInfoMgr.LoadRankData( type )
	local params = {}
	params.name = "getRankData".. type
	WorldBossInfoMgr.operationQueue[params] = WorldBossInfoMgr.ShowRankView
	params.type = type
	WorldBossInfoMgr.dataMgr:RequestRankDatas(params)
end

function WorldBossInfoMgr.BeginCD(pushData)
    local data = pushData
    if data.startMillis then
        TipsMgr.ShowKfyzCD(math.floor(data.startMillis/1000), "worldBossRank_task_start_tip")
    end
end

function WorldBossInfoMgr.SpecailArmyTip()
	TipsMgr.ShowMsgCD(3, "worldBossRank_task_specail_army_tip", nil,true)
end

function WorldBossInfoMgr.TipArmyWarnning(  )
	-- if not WorldBossInfoMgr.tips then
	local name = MainUI.GetBossName()
	local tip = Utils.GetString("worldBossRank_task_kill_tip")
	tip = string.format(tip,name)
	TipsMgr.ShowKfyzCD(math.floor(2), tip)
end

function WorldBossInfoMgr.ShowResults( pushData )
    local layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_boss_result.layout")
    layout:Hide()
    local rootview = wolf.UnitUIMgr:GetUINode(layout, "rootview")
    local state = pushData.result
    if state == 1 then
        local icon = wolf.UnitUIMgr:GetUINode(rootview, "icon1")
        icon:Hide()
        local icon = wolf.UnitUIMgr:GetUINode(rootview, "icon3")
        icon:Hide()
        local icon = wolf.UnitUIMgr:GetUINode(rootview, "icon2")
        icon:SetImageInfo("img_force_8")
        icon:Show()
        icon:SetAnchorPoint(cc.p(0.5,0.5))
    else
        local icon = wolf.UnitUIMgr:GetUINode(rootview, "icon1")
        icon:Show()
        local icon = wolf.UnitUIMgr:GetUINode(rootview, "icon3")
        icon:Show()
        local icon = wolf.UnitUIMgr:GetUINode(rootview, "icon2")
        icon:SetImageInfo("img_force_2")
        icon:Show()
        icon:SetAnchorPoint(cc.p(0.5,0.5))
    end
    local lbmsg = wolf.UnitUIMgr:GetUINode(rootview, "lbmsg")
    lbmsg:SetTextStr("worldBossRank_results_tip"..state)

    local pnbg   = wolf.UnitUIMgr:GetUINode(rootview, "pnbg")
    local bkbtn  = wolf.UnitUIMgr:GetUINode(rootview, "bkbtn")
    bkbtn:Hide()
    lbmsg:Hide()
    pnbg:Hide()

    layout:PlayShow()
    layout:AddEventLua(Evt.Evt_Core_UI_Show_Over,function()
        bkbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        if layout then
                wolf.UnitUIMgr:GetInstance():RemoveUI(layout)
                layout = nil
            end
        end)

        pnbg:PlayShow()
        pnbg:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
            lbmsg:Hide()
            lbmsg:PlayShow()
            WViewMgr.ShakeScreen(WTag.SHAKE_SCREEN_STRONG,0.15)
            lbmsg:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
                bkbtn:Show()
            end)
        end)
    end)
end

function WorldBossInfoMgr.ShowRankView( datas )
	if datas then
		WorldBossInfoMgr.view:ShowRankView(datas)
	end
end

--战报
function WorldBossInfoMgr.LoadResultData(  )
	local params = {}
	params.name = "getBossReport"
	WorldBossInfoMgr.operationQueue[params] = WorldBossInfoMgr.ShowResultView
	WorldBossInfoMgr.dataMgr:RequestResultDatas(params)
end

function WorldBossInfoMgr.ShowResultView( datas )
	if datas then
		WorldBossInfoMgr.view:ShowResultView(datas)
	end
	-- if datas then
	-- 	WorldBossInfoMgr.view:ShowResultView(datas)
	-- else
	-- 	MessageInfo.ShowMsgError("worldBossRank_result_limit_tip")
	-- 	WorldBossInfoMgr.view:BackLastTab()
	-- end
end

--弹幕相关
function WorldBossInfoMgr.JoinShotGroup( id )
	local params = {}
	params.name = "joinChatShot"
	params.channelName = id
	WorldBossInfoMgr.operationQueue[params] = WorldBossInfoMgr.ShowShot

	WorldBossInfoMgr.dataMgr:SetRequestParams(params)
	WorldBossInfoMgr.dataMgr:RequestJoinShotChatGroup(params)
end

function WorldBossInfoMgr.ShowShot( datas )
	if datas then
		WorldBossInfoMgr.view:InitShot(datas)
	end
end

function WorldBossInfoMgr.LeaveShotGroup( id )
	local params = {}
	params.name = "leaveChatShot"
	params.channelName = id
	WorldBossInfoMgr.dataMgr:SetRequestParams(params)
	WorldBossInfoMgr.dataMgr:RequestLeaveChatShot(params)
end

function WorldBossInfoMgr.NetWorkDidOver( sign )
	if WorldBossInfoMgr.operationQueue[sign] then
		local cal = WorldBossInfoMgr.operationQueue[sign]
		cal(sign.datas)
		WorldBossInfoMgr.operationQueue[sign] = nil
		sign = nil
	end 
end
