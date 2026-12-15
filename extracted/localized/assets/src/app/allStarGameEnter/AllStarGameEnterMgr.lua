AllStarGameEnterMgr = tableEx("AllStarGameEnterMgr", AllStarGameEnterMgr)

function AllStarGameEnterMgr.Init()
	AllStarGameEnterMgr.queMgr = require "src.app.allStarGameEnter.data.AllStarGameNetWorkQue"
end

function AllStarGameEnterMgr.Free()
	AllStarGameEnterMgr.queMgr.Clear()
	AllStarGameEnterMgr.queMgr = nil
end

function AllStarGameEnterMgr.Alloc()
	AllStarGameEnterMgr.dataMgr 	= nil
	AllStarGameEnterMgr.view 		= nil
	AllStarGameEnterMgr.ctrl 		= nil

	AllStarGameEnterMgr.queue_view = nil
end

function AllStarGameEnterMgr.Start()
	AllStarGameEnterMgr.Alloc()
	AllStarGameEnterMgr.dataMgr = require("src.app.allStarGameEnter.data.AllStarGameData").new()
	-- AllStarGameEnterMgr.ctrl    = require("src.app.allStarGameEnter.view.AllStarGameCtr").new()
	AllStarGameEnterMgr.view    = require("src.app.allStarGameEnter.view.AllStarGameView").new()
	AllStarGameEnterMgr.view:Start()

	AllStarGameEnterMgr.networkQueue, AllStarGameEnterMgr.netId = AllStarGameEnterMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("AllStarGameEnterMgr", "all_star_game_entrance.layout", 0, "all_star_game")

	AllStarGameEnterMgr.RequestStageInfo()
end

function AllStarGameEnterMgr.Over()
	if AllStarGameEnterMgr.ctrl then
		AllStarGameEnterMgr.ctrl:Over()
	end

	if AllStarGameEnterMgr.view then
		AllStarGameEnterMgr.view:Over()
	end

	if AllStarGameEnterMgr.dataMgr then
		AllStarGameEnterMgr.dataMgr:Over()
	end

	AllStarGameEnterMgr.Alloc()
	AllStarGameEnterMgr.networkQueue = AllStarGameEnterMgr.queMgr.ClearNetWorkQue()
    AllStarGameEnterMgr.netId = -1
end

function AllStarGameEnterMgr.NetWorkDidEnd( net_id , params)
	if net_id ~= AllStarGameEnterMgr.netId then
		return
	end
	if AllStarGameEnterMgr.networkQueue[1] then
        local operate = AllStarGameEnterMgr.networkQueue[1]
        table.remove(AllStarGameEnterMgr.networkQueue,1)
        operate(params)
    end
end

function AllStarGameEnterMgr.LoadAllStarGameInfo(idx)
	if idx == 1 then
		-- 战前准备阶段
		local stage_info = AllStarGameEnterMgr.dataMgr:GetStageInfo()
		if stage_info then
			if stage_info.stage == 0 then
				AllStarGameEnterMgr.view:ShowIsOpen(true)
			elseif stage_info.stage == 1 then
				AllStarGameEnterMgr.RequestCandidatesInfo()
			elseif stage_info.stage == 2 then
				AllStarGameEnterMgr.RequestSelectForceInfo()
			elseif stage_info.stage >=3  then
				AllStarGameEnterMgr.dataMgr:ResetQueuesInfo()
				AllStarGameEnterMgr.RequestQueuesInfo(nil, function (data)
					AllStarGameEnterMgr.view:ShowPrepareView(data)
				end)
			end
		end
	elseif idx == 2 then
		-- 战斗界面
		AllStarGameEnterMgr.RequestBattleState()
	elseif idx == 3 then
		-- 奖励界面
		AllStarGameEnterMgr.RequestRewardList()
	end
end

function AllStarGameEnterMgr.RequestStageInfo()
	local recv = function ( ... )
		local stage_info = AllStarGameEnterMgr.dataMgr:GetStageInfo()
		if stage_info then
			local idx = 1
			if stage_info.stage == 6 then
				-- 直接跳转至战斗入口
				idx = 2
			else
				AllStarGameEnterMgr.LoadAllStarGameInfo(idx)
			end
			AllStarGameEnterMgr.view:InitTab(idx)
		end
	end

	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestStageInfo(AllStarGameEnterMgr.netId)
end

-- 获取候选人列表接口
function AllStarGameEnterMgr.RequestCandidatesInfo()
	local recv = function ( ... )
		local candidates_info = AllStarGameEnterMgr.dataMgr:GetCandidatesInfo()
		if candidates_info then
			AllStarGameEnterMgr.view:ShowPrepareView(candidates_info)
		end
	end

	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestCandidatesInfo(AllStarGameEnterMgr.netId)
end

-- 投票候选者
function AllStarGameEnterMgr.ToVote(uid)
	local recv = function ()
		if AllStarGameEnterMgr.dataMgr:GetIsSelectSuccess() then
			MessageInfo.ShowMsgError("all_star_game_vote_success")
			AllStarGameEnterMgr.LoadAllStarGameInfo(1)
			AllStarGameEnterMgr.dataMgr:SetIsSelectSuccess(false)
		end
	end

	local requestDatas = {name = "toVote", uniqueId = uid}
	AllStarGameEnterMgr.dataMgr:SetRequestParams(requestDatas)
	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:ToVote(AllStarGameEnterMgr.netId)
end

-- 获取队长国家势力选择情况的接口
function AllStarGameEnterMgr.RequestSelectForceInfo()
	local recv = function ( ... )
		local select_force_info = AllStarGameEnterMgr.dataMgr:GetSelectForceInfo()
		if select_force_info then
			AllStarGameEnterMgr.view:ShowPrepareView(select_force_info)
		end
	end

	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestSelectForceInfo(AllStarGameEnterMgr.netId)	
end

-- 队长选择势力
function AllStarGameEnterMgr.ToSelectForce(fId)
	local recv = function ()
		if AllStarGameEnterMgr.dataMgr:GetIsSelectSuccess() then
			MessageInfo.ShowMsgError("all_star_game_selected_force_success")
			AllStarGameEnterMgr.LoadAllStarGameInfo(1)
			AllStarGameEnterMgr.dataMgr:SetIsSelectSuccess(false)
		end
	end

	local requestDatas = {name = "toSelectForce", forceId = fId}
	AllStarGameEnterMgr.dataMgr:SetRequestParams(requestDatas)
	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:ToSelectForce(AllStarGameEnterMgr.netId)
end

-- 获取战队信息列表接口
function AllStarGameEnterMgr.RequestQueuesInfo(group_id, callback)
	if not group_id then group_id = 0 end
	local recv = function ( ... )
		local queues_info = AllStarGameEnterMgr.dataMgr:GetQueuesInfo(group_id)
		if queues_info then
			if callback then
				callback(queues_info)
			end
		end
	end

	local requestDatas = {name = "getQueuesInfo", groupId = group_id}
	AllStarGameEnterMgr.dataMgr:SetRequestParams(requestDatas)
	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestQueuesInfo(AllStarGameEnterMgr.netId, group_id)
end

-- 显示当前阶段剩余时间
function AllStarGameEnterMgr.ShowCurStageEndTime(leftMilliseconds)
	if AllStarGameEnterMgr.view then
		AllStarGameEnterMgr.view:ShowTimer(leftMilliseconds)
	end
end

-- 加入队列
function AllStarGameEnterMgr.ToJoinQueue(uid, callback)
	local recv = function (status)
		if AllStarGameEnterMgr.dataMgr:GetIsSelectSuccess() then
			if status == 0 then
				-- 加入队列成功
				MessageInfo.ShowMsgError("all_star_game_join_queue_success_tips")
			elseif status == 1 then
				-- 加入队列失败 已加入到其他队列
				AllStarGameEnterMgr.dataMgr:ResetQueuesInfo()
				MessageInfo.ShowMsgError("all_star_game_join_queue_failed_tips")
			end

			if callback then
				callback()
			end
			AllStarGameEnterMgr.dataMgr:SetIsSelectSuccess(false)
		end
	end

	local requestDatas = {name = "toJoinQueue", leaderUid = uid}
	AllStarGameEnterMgr.dataMgr:SetRequestParams(requestDatas)
	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:ToJoinQueue(AllStarGameEnterMgr.netId)
end

-- 显示队列界面
function AllStarGameEnterMgr.ShowQueueView(captain_uid)
	PageMgr.OpenView("src.app.allStarGameEnter.view.AllStarGameQueueView", Common.Pack(captain_uid), Common.Pack(AllStarGameEnterMgr.view.panel_queue))
end

--请求队列成员列表
function AllStarGameEnterMgr.RequestQueueMembersList(uid, callback)
	local recv = function ()
		local queue_members_list = AllStarGameEnterMgr.dataMgr:GetQueueMembersList()
		if queue_members_list and callback then
			callback(queue_members_list)
		end
	end

	local requestDatas = {name = "getQueueMembersList", uniqueId = uid}
	AllStarGameEnterMgr.dataMgr:SetRequestParams(requestDatas)
	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestQueueMembersList(AllStarGameEnterMgr.netId)
end

--队长获取申请信息列表接口
function AllStarGameEnterMgr.RequestApplyMembersList(callback)
	local recv = function ()
		local apply_members_list = AllStarGameEnterMgr.dataMgr:GetApplyMembersList()
		if apply_members_list and callback then
			callback(apply_members_list)
		end
	end

	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestApplyMembersList(AllStarGameEnterMgr.netId)
end

-- 审批同意或拒绝加入队列
function AllStarGameEnterMgr:ToExamineJoin(uid, type, callback)
	local recv = function (status)
		if AllStarGameEnterMgr.dataMgr:GetIsSelectSuccess() then
			if status == 0 then
				-- 已同意加入战队
				MessageInfo.ShowMsgError("all_star_game_agree_success_tips")
			elseif status == 1 then
				-- 已加入战队
				MessageInfo.ShowMsgError("all_star_game_agree_failed_tips")
			end
			AllStarGameEnterMgr.dataMgr:SetIsSelectSuccess(false)
			AllStarGameEnterMgr.RequestApplyMembersList(callback)
		end
	end

	local requestDatas = {name = "toExamineJoin", playerUid = uid, type = type}
	AllStarGameEnterMgr.dataMgr:SetRequestParams(requestDatas)
	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:ToExamineJoin(AllStarGameEnterMgr.netId)
end

--获取战斗入口界面信息接口
function AllStarGameEnterMgr.RequestBattleState()
	local recv = function ()
		local battle_state_info = AllStarGameEnterMgr.dataMgr:GetBattleStateInfo()
		if battle_state_info then
			AllStarGameEnterMgr.view:ShowBattleView(battle_state_info)
		end
	end

	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestBattleState(AllStarGameEnterMgr.netId)
end

--获取奖励列表
function AllStarGameEnterMgr.RequestRewardList()
	local recv = function ()
		local reward_list = AllStarGameEnterMgr.dataMgr:GetRewardList()
		if reward_list then
			AllStarGameEnterMgr.view:ShowRewardView(reward_list)
		end
	end

	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestRewardList(AllStarGameEnterMgr.netId)
end

-- 显示规则说明
function AllStarGameEnterMgr.ShowRule(str, callback)
	PageMgr.OpenView("src.app.allStarGameEnter.view.AllStarGameRuleView", Common.Pack(str, callback), Common.Pack(AllStarGameEnterMgr.view.panel_rule))
end

--获取官职信息
function AllStarGameEnterMgr.RequestAppointInfo(pUid, callback)
	local recv = function ()
		local appoint_info = AllStarGameEnterMgr.dataMgr:GetAppointInfo()
		if appoint_info then
			-- 显示任命官职
			PageMgr.OpenView("src.app.allStarGameEnter.view.AllStarGameAppointView", Common.Pack(appoint_info, pUid, callback), 
				Common.Pack(AllStarGameEnterMgr.view.panel_appoint))
		end
	end

	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:RequestAppointInfo(AllStarGameEnterMgr.netId)
end

--任命官职
function AllStarGameEnterMgr.ToAppoint(pUid, official_id, callback)
	local recv = function ()
		if AllStarGameEnterMgr.dataMgr:GetIsSelectSuccess() then
			AllStarGameEnterMgr.dataMgr:SetIsSelectSuccess(false)
			MessageInfo.ShowMsgError("all_star_game_appoint_success_tips")
			AllStarGameEnterMgr.RequestQueueMembersList(AllStarGameEnterMgr.queue_view.captain_uid, callback)
		end
	end

	local requestDatas = {name = "toAppoint", playerUid = pUid, guanzhiId = official_id}
	AllStarGameEnterMgr.dataMgr:SetRequestParams(requestDatas)
	AllStarGameEnterMgr.networkQueue[#AllStarGameEnterMgr.networkQueue + 1] = recv
	AllStarGameEnterMgr.dataMgr:ToAppoint(AllStarGameEnterMgr.netId)
end

--获取投票奖励列表
function AllStarGameEnterMgr.RequestVoteRewardList(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            AllStarGameEnterMgr.VoteRewardList = recv_data.data.rewardList
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("qmx@getVoteRewardInfo", {}, Recv)
end

--开始战斗或进入观战
function AllStarGameEnterMgr.EnterBattleScene(group_id)
	if not group_id then group_id = 0 end

	local function Enter()
		PageMgr.EnterScene("QMXScene", {group_id})
	end

	if group_id == 0 then
		Enter()
	else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	    	    Enter()
	        end
	    end
	    Network.Send_A("qmx@isAllowedToWatchWar", {groupId = group_id}, Recv)
	end
end