local TeamCtrl = class("TeamCtrl")

function TeamCtrl:ctor()
	self.teamList = {}
end

function TeamCtrl:Start()
    local function Response()
        self:RequestInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Team_List, Response)
end

function TeamCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Team_List)
end

function TeamCtrl:RequestInfo()
	if 0 ~= #self.teamList then
		DoEvent.ResponseEvent(Evt.Evt_Team_List, self.teamList)
	else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	            for _, info in ipairs(recv_data.data) do
	                local teamInfo = require("src.app.team.data.TeamData").new()
	                teamInfo:SetData(info)
	                table.insert(self.teamList, teamInfo)
	            end
	            DoEvent.ResponseEvent(Evt.Evt_Team_List, self.teamList)
	        else  
	            DoEvent.ResponseEvent(Evt.Evt_Team_List)
	        end
	    end
	    Network.Send_A("team@getAllTeam", {}, Recv)
	end
end

function TeamCtrl:GetTeamList()
	return self.teamList
end

function TeamCtrl:InsertTeam(info)
    local teamInfo = require("src.app.team.data.TeamData").new()
    teamInfo:SetData(info)
	table.insert(self.teamList, teamInfo)
end

function TeamCtrl:SetTeamById(teamId, info)
	for _, teamInfo in ipairs(self.teamList) do
		if teamInfo.teamId == teamId then
			teamInfo:SetData(info)
			return
		end
	end
end

function TeamCtrl:SetTeamApply(teamId)
	for _, teamInfo in ipairs(self.teamList) do
		if teamInfo.teamId == teamId then
			teamInfo.isApply = true
			return
		end
	end	
end

return TeamCtrl