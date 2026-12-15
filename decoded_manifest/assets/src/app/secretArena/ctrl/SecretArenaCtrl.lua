local SecretArenaCtrl = class("SecretArenaCtrl")

function SecretArenaCtrl:ctor()
end

function SecretArenaCtrl:Start()
    local function Response()
    	self:RequestInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_SecretArena_Info, Response)
end

function SecretArenaCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_SecretArena_Info)
end

function SecretArenaCtrl:RequestInfo()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.arenaData = require("src.app.secretArena.data.SecretArenaData").new()
        	self.arenaData:SetData(recv_data.data)
            DoEvent.ResponseEvent(Evt.Evt_SecretArena_Info, self.arenaData)
        else  
            DoEvent.ResponseEvent(Evt.Evt_SecretArena_Info)
        end
    end
    Network.Send_A("enterColiseum", {}, Recv)
end

function SecretArenaCtrl:GetSecretArenaData()
	return self.arenaData
end

function SecretArenaCtrl:GetSecretArenaKingInfo()
	if self.arenaData and self.arenaData.challengeKing then
		return self.arenaData.kingdomInfo
	end
end

function SecretArenaCtrl:GetSecretArenaRecords()
    if self.arenaData and self.arenaData.challengeKing then
        return self.arenaData.battleRecords
    else
        return {}
    end
end

function SecretArenaCtrl:GetTotalRankList()
    if self.arenaData then
        return self.arenaData:GetTotalRankList()
    end
end

function SecretArenaCtrl:RefreshHerosList(data)
	if self.arenaData then
		-- self.arenaData:RefreshHerosList(data.list)
  --       self.arenaData:RefreshKindInfo(data.challengeKing, data.kingdomInfo)
        self.arenaData:RefreshInfo(data)
		return self.arenaData
	end
end

function SecretArenaCtrl:AddChallengeTimes(times)
	if self.arenaData then
		self.arenaData.times = self.arenaData.times + times
	end
end

return SecretArenaCtrl