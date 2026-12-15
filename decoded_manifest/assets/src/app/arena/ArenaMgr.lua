ArenaMgr = tableEx("ArenaMgr", ArenaMgr)

ArenaMgr.TAB_INDEX = {Sign = 0, Rank = 1, Finals = 2}
ArenaMgr.RACE_STATE = {Wait = 0, Prepare = 1, Fight = 2}
ArenaMgr.ARENA_TYPE = {Native = 1, Cross = 2} -- 本服、跨服擂台

function ArenaMgr.Init()
	local lv = RoleLocalData.GetValueForKey("ARENA_LV", "")
	if lv:len() == 0 then
    	ArenaMgr.ARENA_LV = 0
	else
    	ArenaMgr.ARENA_LV = tonumber(lv)
	end
	ArenaMgr.openDate = nil  -- 跨服擂台开启时间
	--
	AppUser.AddPush("push@arenaRedPoint", "ArenaMgr", function(pushInfo) ArenaMgr.PushFunc(pushInfo, "REDPOINT") end)
	AppUser.AddPush("push@arenaMatchLeftTime", "ArenaMgr", function(pushInfo) ArenaMgr.PushFunc(pushInfo, "RACECD") end)
end

function ArenaMgr.Free()
	AppUser.RemovePush("push@arenaRedPoint", "ArenaMgr")
	AppUser.RemovePush("push@arenaMatchLeftTime", "ArenaMgr")
	RoleLocalData.SetValueForKey("ARENA_LV", tostring(ArenaMgr.ARENA_LV))
	ArenaMgr.openDate = nil  -- 跨服擂台开启时间
end

function ArenaMgr.Alloc()
	ArenaMgr.layout = nil
	ArenaMgr.ui_root = nil
	ArenaMgr.ui_report = nil
	ArenaMgr.ui_notice_up = nil
	ArenaMgr.ui_guess_detail = nil
	ArenaMgr.ui_guess_list = nil
	ArenaMgr.ui_final_reward = nil

	ArenaMgr.arenaView = nil
	ArenaMgr.arenaInfoCtrl = nil
	ArenaMgr.finalInfoCtrl =nil
	ArenaMgr.finalStackInfoCtrl = nil

	ArenaMgr.isRegist = false
end

function ArenaMgr.Start(arenaType, isRegist, matchStage)
	ArenaMgr.Alloc()
	ArenaMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/arena.layout")

	ArenaMgr.ui_root 		 = wolf.UnitUIMgr:GetUINode(ArenaMgr.layout, "layout_arena/root")
	ArenaMgr.ui_report 		 = wolf.UnitUIMgr:GetUINode(ArenaMgr.layout, "layout_report/root")
	ArenaMgr.ui_rank 		 = wolf.UnitUIMgr:GetUINode(ArenaMgr.layout, "layout_rank/root")
	ArenaMgr.ui_notice_up 	 = wolf.UnitUIMgr:GetUINode(ArenaMgr.layout, "layout_notice_up/root")
	ArenaMgr.ui_guess_detail = wolf.UnitUIMgr:GetUINode(ArenaMgr.layout, "layout_guess_detail/root")
	ArenaMgr.ui_guess_list   = wolf.UnitUIMgr:GetUINode(ArenaMgr.layout, "layout_guess_list/root")
	ArenaMgr.ui_final_reward = wolf.UnitUIMgr:GetUINode(ArenaMgr.layout, "layout_final_reward/root")

	ArenaMgr.arenaInfoCtrl = require("src.app.arena.ctrl.ArenaInfoCtrl").new()
	ArenaMgr.arenaInfoCtrl:Start()
	ArenaMgr.finalInfoCtrl = require("src.app.arena.ctrl.FinalInfoCtrl").new()
	ArenaMgr.finalInfoCtrl:Start()
	ArenaMgr.finalStackInfoCtrl = require("src.app.arena.ctrl.FinalStakeInfoCtrl").new()
	ArenaMgr.finalStackInfoCtrl:Start()
	--
	ArenaMgr.ShowArenaView(arenaType, isRegist, matchStage)
end

function ArenaMgr.Over()
	if ArenaMgr.arenaView then
		ArenaMgr.arenaView:Over()
		ArenaMgr.arenaInfoCtrl:Over()
		ArenaMgr.finalInfoCtrl:Over()
		ArenaMgr.finalStackInfoCtrl:Over()

		wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/arena.layout")
		ArenaMgr.Alloc()
	end
end

function ArenaMgr.ShowArenaView(arenaType, isRegist, matchStage)
	ArenaMgr.arenaView = require("src.app.arena.view.ArenaView").new(ArenaMgr.ui_root)
	ArenaMgr.arenaView:Start(arenaType, isRegist, matchStage)
	if ArenaMgr.ARENA_TYPE.Cross == arenaType then
    	UITitle.SetTitle("ArenaMgr", "arena.layout", 6, "title_crossArena")
	else
    	UITitle.SetTitle("ArenaMgr", "arena.layout", 6, "title_arena")
	end
end

function ArenaMgr.ShowReport(isCross)
	PageMgr.OpenView("src.app.arena.view.ArenaReportView", Common.Pack(isCross), Common.Pack(ArenaMgr.ui_report))
end

function ArenaMgr.ShowRank(isCross)
	PageMgr.OpenView("src.app.arena.view.ArenaRankView", Common.Pack(isCross), Common.Pack(ArenaMgr.ui_rank))
end

function ArenaMgr.ShowGuessListView(callback)
	PageMgr.OpenView("src.app.arena.view.FinalGuessListView", Common.Pack(callback), Common.Pack(ArenaMgr.ui_guess_list))
end

function ArenaMgr.ShowGuessDetailView(groupId, callback)
	PageMgr.OpenView("src.app.arena.view.FinalGuessDetailView", Common.Pack(groupId, callback), Common.Pack(ArenaMgr.ui_guess_detail))
end

function ArenaMgr.ShowFinalRewardView()
	PageMgr.OpenView("src.app.arena.view.FinalRewardView", Common.Pack(nil), Common.Pack(ArenaMgr.ui_final_reward))
end

-----------------------------net-------------------------------
function ArenaMgr.EnterArena(ArenaType, callback)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	local isRegist = recv_data.data.isRegist
        	local matchState = recv_data.data.matchState
        	local myStage = recv_data.data.myStage
        	local stage = recv_data.data.stage
        	--
        	ArenaMgr.isRegist = isRegist
        	ArenaMgr.openDate = recv_data.data.openDate
        	ArenaMgr.serverList = recv_data.data.servers
        	-- 未报名时，等级都为0
        	if not isRegist then        		
				ArenaMgr.ARENA_LV = 0
        	end
        	if matchState == ArenaMgr.RACE_STATE.Wait then
        		-- 进入擂台界面
        		PageMgr.OpenMgr("ArenaMgr", Common.Pack(ArenaType, isRegist, stage))
        	elseif matchState == ArenaMgr.RACE_STATE.Prepare then
        		-- 进入擂台战斗准备界面
        		local battleArrayData = {}
        		if ArenaMgr.ARENA_TYPE.Native == ArenaType then
        			battleArrayData.battleType = BattleConstants.BattleType.Arena
        		else
        			battleArrayData.battleType = BattleConstants.BattleType.CrossArena
        		end
        		PageMgr.OpenMgr("BattleUIMgr", Common.Pack(battleArrayData))
        	elseif matchState == ArenaMgr.RACE_STATE.Fight then
        		-- 直接进入擂台战斗
        		if ArenaMgr.ARENA_TYPE.Native == ArenaType then
        			BattleUIMgr.StartBattle(BattleConstants.BattleType.Arena)
        		else
        			BattleUIMgr.StartBattle(BattleConstants.BattleType.CrossArena)
        		end
        	end
	    else
			print("----------- enterArena error -------------")
			print(recv_data.data.msg)
        end
	end
	if ArenaMgr.ARENA_TYPE.Native == ArenaType then
		Network.Send_A("enterArena", {}, Recv)
	else
		Network.Send_A("cross@enterArena", {}, Recv)
	end
end

function ArenaMgr.IsRegist(ArenaType, callback)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	local isRegist = recv_data.data.isRegist
        	local myStage = recv_data.data.myStage
        	--
        	ArenaMgr.openDate = recv_data.data.openDate
        	ArenaMgr.serverList = recv_data.data.servers
        	if callback then
        		callback(isRegist, myStage)
        	end
	    else
			print("----------- enterArena error -------------")
			print(recv_data.data.msg)
        end
	end
	if ArenaMgr.ARENA_TYPE.Native == ArenaType then
		Network.Send_A("enterArena", {}, Recv)
	else
		Network.Send_A("cross@enterArena", {}, Recv)
	end
end

function ArenaMgr.PushFunc(pushInfo, tag)
	print("----------- ArenaMgr --------------")
	print(pushInfo)
	print("----------- ArenaMgr --------------")
	local data = pushInfo["data"]
	if "REDPOINT" == tag then
	elseif "RACECD" == tag then
		if PageMgr.IsInWorldScene() or PageMgr.IsInCapitalScene() then
    		TipsMgr.ShowMsgCD(data.startMillis/1000, (1 == data.type) and "arena_fight_coming_soon" or "arena_kf_fight_coming_soon")
		end
	end
end