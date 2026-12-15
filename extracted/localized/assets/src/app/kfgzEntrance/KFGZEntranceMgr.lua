KFGZEntranceMgr = tableEx("KFGZEntranceMgr", KFGZEntranceMgr)

KFGZEntranceMgr.TAB_INDEX = {Rule = 0, Group = 1, Rank = 2}

function KFGZEntranceMgr.Init()
	KFGZEntranceMgr.KFGZ_INFO = {}
	--
	AppUser.AddPush("push@cross", "KFGZEntranceMgr", KFGZEntranceMgr.PushFunc)
end

function KFGZEntranceMgr.Free()
	KFGZEntranceMgr.KFGZ_INFO = {}
	--
	AppUser.RemovePush("push@cross", "KFGZEntranceMgr")
end

function KFGZEntranceMgr.Alloc()
	KFGZEntranceMgr.layout 		  = nil
	KFGZEntranceMgr.ui_entrance   = nil
	KFGZEntranceMgr.ui_rank		  = nil
	KFGZEntranceMgr.ui_div_reward = nil
	KFGZEntranceMgr.ui_div		  = nil
	--
	KFGZEntranceMgr.ruleCtrl  = nil
	KFGZEntranceMgr.rewardCtrl = nil
	KFGZEntranceMgr.divCtrl = nil
	-- KFGZEntranceMgr.groupCtrl = nil
	-- KFGZEntranceMgr.rankCtrl  = nil
	--
	KFGZEntranceMgr.DIV_INFO = nil
end

function KFGZEntranceMgr.Start()
	KFGZEntranceMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/kfgz_entrance.layout")

	KFGZEntranceMgr.ui_entrance   = wolf.UnitUIMgr:GetUINode(KFGZEntranceMgr.layout, "layout_kfgz_entrance/root")
	KFGZEntranceMgr.ui_rank		  = wolf.UnitUIMgr:GetUINode(KFGZEntranceMgr.layout, "layout_pt_rank/root")
	KFGZEntranceMgr.ui_div_reward = wolf.UnitUIMgr:GetUINode(KFGZEntranceMgr.layout, "layout_div_reward/root")
	KFGZEntranceMgr.ui_div		  = wolf.UnitUIMgr:GetUINode(KFGZEntranceMgr.layout, "layout_division/root")
	--
	KFGZEntranceMgr.ruleCtrl = require("src.app.kfgzEntrance.ctrl.KFGZRuleCtrl").new()
	KFGZEntranceMgr.ruleCtrl:Start()
	-- KFGZEntranceMgr.groupCtrl = require("src.app.kfgzEntrance.ctrl.KFGZGroupCtrl").new()
	-- KFGZEntranceMgr.groupCtrl:Start()
	KFGZEntranceMgr.rewardCtrl = require("src.app.kfgzEntrance.ctrl.KFGZSeasonRewardCtrl").new()
	KFGZEntranceMgr.rewardCtrl:Start()
	KFGZEntranceMgr.divCtrl = require("src.app.kfgzEntrance.ctrl.KFGZDivRewardCtrl").new()
	KFGZEntranceMgr.divCtrl:Start()
	-- KFGZEntranceMgr.rankCtrl = require("src.app.kfgzEntrance.ctrl.KFGZRankCtrl").new()
	-- KFGZEntranceMgr.rankCtrl:Start()
	--
	KFGZEntranceMgr.DIV_INFO = Config.GetDataWithId("kfkingdom_division", "division")
	--
	KFGZEntranceMgr.ShowKFEntranceView()
end

function KFGZEntranceMgr.Over()
	if KFGZEntranceMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(KFGZEntranceMgr.layout)
		KFGZEntranceMgr.entranceView:Over()
		--
		KFGZEntranceMgr.ruleCtrl:Over()
		KFGZEntranceMgr.rewardCtrl:Over()
		KFGZEntranceMgr.divCtrl:Over()
		-- KFGZEntranceMgr.groupCtrl:Over()
		-- KFGZEntranceMgr.rankCtrl:Over()
		--
		KFGZEntranceMgr.Alloc()
	end
end

function KFGZEntranceMgr.ShowKFEntranceView()
	KFGZEntranceMgr.entranceView = require("src.app.kfgzEntrance.view.KFEntranceView").new(KFGZEntranceMgr.ui_entrance)
	KFGZEntranceMgr.entranceView:Start(KFGZEntranceMgr.TAB_INDEX.Rule)
	UITitle.SetTitle("KFGZEntranceMgr", "kfgz_entrance.layout", 1, "title_Kuafuguozhan")
end
--
function KFGZEntranceMgr.ShowKFGZView()
	if KFGZEntranceMgr.KFGZ_INFO.action == "init" then
		PageMgr.OpenView("src.app.kfgzEntrance.view.KFOpenRuleView")
	else
		PageMgr.OpenMgr("KFGZEntranceMgr", Common.Pack(KFGZEntranceMgr.TAB_INDEX.Rule), Common.Pack(KFGZEntranceMgr.ui_entrance))
	end
end


function KFGZEntranceMgr.GetDWIdxByLevel(level)
    return math.floor((level-1)/4)+1
end

function KFGZEntranceMgr.GetImageByLevel(level)
    -- local idx = KFGZEntranceMgr.GetDWIdxByLevel(level)
    -- return "icon_duanwei_"..idx
    return KFGZEntranceMgr.DIV_INFO[tostring(level)]["pic"]
end

------------------------------------------------------------------------

function KFGZEntranceMgr.GetSeasonReward(id, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	Utils.ShowRewards(recv_data.data.rewards)
        	KFGZEntranceMgr.rewardCtrl:SetSeasonRewardStatus(id)
        	if callback then
        		callback()
        	end
        else
        end
    end
    Network.Send_A("cross@getScoreReward", {scoreId = id}, Recv)
end

function KFGZEntranceMgr.GetDivReward(div, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	Utils.ShowRewards(recv_data.data.rewards)
        	KFGZEntranceMgr.divCtrl:SetDivRewardStatus(div)
        	if callback then
        		callback()
        	end
        else
        end
    end
    Network.Send_A("cross@getDivisionReward", {division = div}, Recv)
end

------------------------------------------------------------------------

function KFGZEntranceMgr.PushFunc(pushInfo)
	KFGZEntranceMgr.KFGZ_INFO = pushInfo.data
	if "turnStart" == pushInfo.data.action then
		if PageMgr.IsViewOpened("KFOpenRuleView") then
			PageMgr.CloseView()
			KFGZEntranceMgr.ShowKFGZView()
		end
	elseif "turnEnd" == pushInfo.data.action then
		if PageMgr.IsInCrossScene() then
			PageMgr.BackScene()
		end
	end
end
