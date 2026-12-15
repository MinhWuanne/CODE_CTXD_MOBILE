local PlayerHeroInfoData = class("PlayerHeroInfoData")

function PlayerHeroInfoData:ctor()
	self.infoType = nil
	self.extraParam = nil
	self.tabIdx = nil
	self.armyInfo = nil
	self.decoList = nil
end

function PlayerHeroInfoData:Start(type, ...)
	self.infoType = type
	self.extraParam = {...}
end

function PlayerHeroInfoData:Over()
	self.armyInfo = nil
end

function PlayerHeroInfoData:GetPlayerInfo(tabIdx, ...)
	self.tabIdx = tabIdx
    if PlayerHeroInfoType.NORMAL == self.infoType then
    	if 1 == tabIdx then
    		self:GetRoleInfo(self.extraParam[1])
    	else
    		local param = {...}
    		self:GetDecosInfo(self.extraParam[1], param[1])
    	end
    elseif PlayerHeroInfoType.CROSS_ARENA == self.infoType then
    	if 1 == tabIdx then
    		self:GetCrossRoleInfo(self.extraParam[1], self.extraParam[2])
    	else
    		local param = {...}
    		self:GetCrossDecosInfo(self.extraParam[1], self.extraParam[2], param[1])
    	end
    elseif PlayerHeroInfoType.SECRET_ARENA == self.infoType then
        if 1 == tabIdx then
            self:GetCrossColiseumLineUp(self.extraParam[1], self.extraParam[2])
        else
            local param = {...}
            self:GetCrossDecosInfo(self.extraParam[1], self.extraParam[2], param[1])
        end
    end
end

function PlayerHeroInfoData:GetRoleInfo(playerId)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.armyInfo = recv_data.data
        	EventMgr.Dispatch(Evt.Evt_Player_Army_Info, self.tabIdx)
        else
        	PageMgr.CloseView()
        end
	end
	Network.Send_A("player@getLineUpInfo", {playerId  = playerId}, Recv)
end

function PlayerHeroInfoData:GetArmyInfo()
	return self.armyInfo
end

function PlayerHeroInfoData:GetHeroInfo(armyTab, heroIdx)
	return self.armyInfo.armyObjes[armyTab].heroObjs[heroIdx]
end

--
function PlayerHeroInfoData:GetDecosInfo(playerId, heroVid)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.decoList = recv_data.data
        	EventMgr.Dispatch(Evt.Evt_Player_Army_Info, self.tabIdx)
        end
	end
	Network.Send_A("set@getLineUpDecorations", {playerId  = playerId, heroVid = heroVid}, Recv)
end

function PlayerHeroInfoData:GetDecoList()
	return self.decoList
end


---------------------------cross---------------------------------

function PlayerHeroInfoData:GetCrossRoleInfo(uniqueId, serverId)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.armyInfo = recv_data.data
        	EventMgr.Dispatch(Evt.Evt_Player_Army_Info, self.tabIdx)
        end
	end
	Network.Send_A("player@getCrossLineUpInfo", {uniqueId  = uniqueId, serverId = serverId}, Recv)
end

function PlayerHeroInfoData:GetCrossColiseumLineUp(uniqueId, serverId)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.armyInfo = recv_data.data
            EventMgr.Dispatch(Evt.Evt_Player_Army_Info, self.tabIdx)
        end
    end
    Network.Send_A("player@getCrossColiseumLineUp", {uniqueId  = uniqueId, serverId = serverId}, Recv)
end

--
function PlayerHeroInfoData:GetCrossDecosInfo(uniqueId, serverId, heroVid)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.decoList = recv_data.data
        	EventMgr.Dispatch(Evt.Evt_Player_Army_Info, self.tabIdx)
        end
	end
	Network.Send_A("set@getCrossLineUpDecorations", {uniqueId  = uniqueId, serverId = serverId, heroVid = heroVid}, Recv)
end


return PlayerHeroInfoData