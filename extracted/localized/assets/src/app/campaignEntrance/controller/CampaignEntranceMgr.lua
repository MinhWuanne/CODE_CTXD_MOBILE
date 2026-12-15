CampaignEntranceMgr = tableEx("CampaignEntranceMgr",CampaignEntranceMgr)

function CampaignEntranceMgr.Init( )
	CampaignEntranceMgr.dataMgr = nil
	CampaignEntranceMgr.view = nil
	CampaignEntranceMgr.constant = require "src.app.campaignEntrance.model.CampaiginEntranceConstant"
	CampaignEntranceMgr.fucIds = CampaignEntranceMgr.constant.GetAllFuncId()
end

function CampaignEntranceMgr.Free( )
	CampaignEntranceMgr.dataMgr = nil
	if CampaignEntranceMgr.view then
		CampaignEntranceMgr.view:Destory()
	end
	CampaignEntranceMgr.view = nil
end

function CampaignEntranceMgr.Start( func_id )
	CampaignEntranceMgr.dataMgr = require("src.app.campaignEntrance.model.CampaignEntranceData").new()
	CampaignEntranceMgr.view = require("src.app.campaignEntrance.view.CampaignEntranceView").new()
	UITitle.SetTitle("CampaignEntranceMgr","campaign_entrance.layout",0,"title_zhenzhan")
	CampaignEntranceMgr.LoadView()
	CampaignEntranceMgr.func_id = func_id
    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.BattleUI)
end

function CampaignEntranceMgr.Over( )
	if CampaignEntranceMgr.view then
		CampaignEntranceMgr.view:Destory()
	end
	CampaignEntranceMgr.view = nil
	CampaignEntranceMgr.dataMgr = nil
    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.WorldBg)
end

function CampaignEntranceMgr.LoadView( )
	CampaignEntranceMgr.dataMgr:LoadListDatas()
end

function CampaignEntranceMgr.TryToShowView( )
	local viewDatas = CampaignEntranceMgr.dataMgr:GetListDatas()
	if viewDatas then
		CampaignEntranceMgr.view:RefreshView(#viewDatas)
		GuideMgr.CheckShow()
		if CampaignEntranceMgr.func_id then
			CampaignEntranceMgr.MoveToPage(CampaignEntranceMgr.func_id)
			CampaignEntranceMgr.func_id = nil
		end
	end
end

function CampaignEntranceMgr.EnterCampaignByFucId( fucId )
	if fucId == CampaignEntranceMgr.fucIds.EquipmentReplicaId then
		PageMgr.OpenMgr("EquipmentReplicaMgr")
	elseif fucId == CampaignEntranceMgr.fucIds.MainReplicId then
        PageMgr.OpenMgr("ChapterMgr", Common.Pack(ChapterMgr.Constant.ChapterType_Zhuxian, 0))
	elseif fucId == CampaignEntranceMgr.fucIds.EliteReplicId then
        PageMgr.OpenMgr("ChapterMgr", Common.Pack(ChapterMgr.Constant.ChapterType_Elite, 0))
	elseif fucId == CampaignEntranceMgr.fucIds.ThreeKindomBattleId then
		local timeItem = CampaignEntranceMgr.view.times[fucId]
		local time = timeItem and timeItem.num or 0
        if  time > 0 then
            --ThreeKindomBattleMgr.GetTips()
            local texts = Utils.SetTextTimerUI(nil,time,nil,{hours = true},"campaign_times_tip_5",true)
        	MessageInfo.ShowMsgNormal(texts)
        else
            Utils.TryEnterSceneOrMgr("ThreeKindomBattleScene", "ThreeKindomBattleMgr")
        end
	elseif fucId == CampaignEntranceMgr.fucIds.TeamReplicId then
		-- PageMgr.OpenMgr("SevenMgr")
	elseif fucId == CampaignEntranceMgr.fucIds.WarId then
		-- PageMgr.OpenMgr("WarMgr")
	elseif fucId == CampaignEntranceMgr.fucIds.Emperor then
		Utils.TryEnterSceneOrMgr("EmperorCityScene", "EmperorCityMgr")
	elseif fucId == CampaignEntranceMgr.fucIds.BoundlessDungeon then
		PageMgr.OpenMgr("BoundlessDungeonMgr")
	elseif fucId == CampaignEntranceMgr.fucIds.PVP then

		local timeItem = CampaignEntranceMgr.view.times[fucId]
		local time = timeItem and timeItem.num or 0
		if time > 0 then
            --ThreeKindomBattleMgr.GetTips()
            local texts = Utils.SetTextTimerUI(nil,timeItem.num,nil,{hours = true},"campaign_times_tip_5",true)
        	MessageInfo.ShowMsgNormal(texts)
        else
            ArenaMgr.EnterArena(ArenaMgr.ARENA_TYPE.Native)
        end
    elseif fucId == CampaignEntranceMgr.fucIds.SuitsChapter then
		PageMgr.OpenMgr("SuitsChapterMgr")
	end
end

function CampaignEntranceMgr.GetDataByIdx( idx )
	return CampaignEntranceMgr.dataMgr:GetListDataByIndex(idx)
end

function CampaignEntranceMgr.Update( _delta )
	if CampaignEntranceMgr.view then
		CampaignEntranceMgr.view:Update(_delta)
	end
end

--设置Box是否可以移动
function CampaignEntranceMgr.SetMapMovable(state)
	if CampaignEntranceMgr.view then
		CampaignEntranceMgr.view:SetBoxState(state)
	end
end

function CampaignEntranceMgr.MoveToPage( func_id, cb )
 	if CampaignEntranceMgr.view then
		CampaignEntranceMgr.view:MoveToPageByfuncid(func_id,cb)
	end
end

--获取page-btn
function CampaignEntranceMgr.GetPageBtn(id)
	return CampaignEntranceMgr.view:GetPageBtn(id)
end
