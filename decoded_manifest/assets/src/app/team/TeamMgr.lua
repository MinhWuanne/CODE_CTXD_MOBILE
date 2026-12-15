TeamMgr = tableEx("TeamMgr", TeamMgr)

function TeamMgr.Init()
end

function TeamMgr.Free()
end

function TeamMgr.Alloc()
	TeamMgr.layout = nil
	TeamMgr.ui_root = nil
	TeamMgr.ui_info = nil
	TeamMgr.ui_list = nil
	--
	TeamMgr.view = nil
	TeamMgr.teamInfoView = nil
	TeamMgr.teamCtrl = nil
end

function TeamMgr.Start()
	TeamMgr.Alloc()
	--
	TeamMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/team.layout")
	TeamMgr.ui_root = wolf.UnitUIMgr:GetUINode(TeamMgr.layout, "layout/root")
	TeamMgr.ui_info = wolf.UnitUIMgr:GetUINode(TeamMgr.layout, "layout_info/root")
	TeamMgr.ui_list = wolf.UnitUIMgr:GetUINode(TeamMgr.layout, "layout_list/root")
	--
	TeamMgr.teamCtrl = require("src.app.team.ctrl.TeamCtrl").new()
	TeamMgr.teamCtrl:Start()
	--
	TeamMgr.GetPlayerTeam()
    --
    AppUser.AddPush("push@teamMemberJoin", "TeamMgr", function(pushData) TeamMgr.PushFunc(pushData) end)
end

function TeamMgr.Over()
	if TeamMgr.view then
		TeamMgr.view:Over()
		TeamMgr.teamCtrl:Over()
	end
	if TeamMgr.teamInfoView then
		TeamMgr.teamInfoView:Over()
		TeamMgr.teamCtrl:Over()
	end
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/team.layout")
    AppUser.RemovePush("push@teamMemberJoin", "TeamMgr")
	TeamMgr.Alloc()
end

function TeamMgr.Intent()
    if TeamMgr.teamInfoView then
        -- TeamMgr.teamInfoView:Intent()
    end
end

function TeamMgr.ShowTeamView()
	TeamMgr.view = require("src.app.team.view.TeamView").new(TeamMgr.ui_root)
	TeamMgr.view:Start()
    UITitle.SetTitle("TeamMgr", "team.layout", 1, "title_Team")
end

function TeamMgr.ShowTeamInfoView(teamInfo)
	TeamMgr.teamInfoView = require("src.app.team.view.TeamInfoView").new(TeamMgr.ui_info)
	TeamMgr.teamInfoView:Start(teamInfo)
    UITitle.SetTitle("TeamMgr", "team.layout", 1, "title_Team")
end

------------------------------------------------------------

function TeamMgr.GetPlayerTeam()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	local hasTeam = recv_data.data.hasTeam
        	if hasTeam then
        		TeamMgr.ShowTeamInfoView(recv_data.data)
        	else
        		TeamMgr.ShowTeamView()
        	end
        else  
        end
    end
    Network.Send_A("team@getPlayerTeam", {}, Recv)
end

function TeamMgr.CreateTeam(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if TeamMgr.teamCtrl then
        	   TeamMgr.teamCtrl:InsertTeam(recv_data.data.teamInfo)
            end
            WZdrwMgr.InitTeamTask(recv_data.data.teamInfo)
        	if callback then
        		callback()
        	end
        else  
        end
    end
    Network.Send_A("team@createTeam", {}, Recv)
end

function TeamMgr.QuickJoin(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if true == recv_data.data.isJoin then
                if TeamMgr.teamCtrl then
                    TeamMgr.teamCtrl:SetTeamById(id, recv_data.data)
                end
            end
        	if callback then
        		callback(recv_data.data.isJoin)
        	end
        else  
        end
    end
    Network.Send_A("team@quickJoin", {}, Recv)
end

function TeamMgr.ApplyTeam(id, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	if true == recv_data.data.isJoin then
        		-- TeamMgr.teamCtrl:SetTeamById(id, recv_data.data)
            else
                TeamMgr.teamCtrl:SetTeamApply(id)
        	end
        	if callback then
        		callback(recv_data.data.isJoin)
        	end
        else  
        end
    end
    Network.Send_A("team@teamApply", {teamId = id}, Recv)
end

function TeamMgr.GetTeamApplyList(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	if callback then
        		callback(recv_data.data)
        	end
        else  
        end
    end
    Network.Send_A("team@getApplyList", {}, Recv)
end

function TeamMgr.SetAutoJoin(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	if callback then
        		callback(recv_data.data.isAutoJoin)
        	end
        else  
        end
    end
    Network.Send_A("team@setAutoJoin", {}, Recv)
end

function TeamMgr.DelTeamPlayer(uniqueId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	if callback then
        		callback()
        	end
        else  
        end
    end
    Network.Send_A("team@removeTeamPlayer", {toUniqueId = uniqueId}, Recv)
end

function TeamMgr.LeaveTeam(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	if callback then
        		callback()
        	end
        else  
        end
    end
    Network.Send_A("team@outTeam", {}, Recv)
end

function TeamMgr.ClearApplyList(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        else  
        end
    end
    Network.Send_A("team@removeAllJoinApply", {}, Recv)
end

function TeamMgr.DealApply(uniqueId, isAgree, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback("success")
            end
        else
            if callback then
                callback("fail")
            end
        end
    end
    Network.Send_A("team@doJoinApply", {applyUniqueId = uniqueId, agree = isAgree}, Recv)
end



function TeamMgr.PushFunc(pushData)
    TeamMgr.teamCtrl:SetTeamById(pushData.data.teamId, pushData.data)
    if TeamMgr.view then
        TeamMgr.view:RefreshTeam()
    elseif TeamMgr.teamInfoView then
        TeamMgr.teamInfoView:Intent()
    end
end