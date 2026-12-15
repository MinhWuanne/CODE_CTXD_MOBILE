local ArenaInfoCtrl = class("ArenaInfoCtrl")

function ArenaInfoCtrl:ctor()
	self.arenaInfo = nil
end

function ArenaInfoCtrl:Start()
    local function Response(isCross)
    	self:RequestArenaInfo(isCross)
    end
    DoEvent.AddListenEvent(Evt.Evt_Arena_Info, Response)
end

function ArenaInfoCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Arena_Info)
end

function ArenaInfoCtrl:RequestArenaInfo(isCross)
    if self.arenaInfo then
        DoEvent.ResponseEvent(Evt.Evt_Arena_Info, self.arenaInfo)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
            	self.arenaInfo = require("src.app.arena.data.ArenaInfo").new()
            	self.arenaInfo:SetData(recv_data.data)
                if isCross then
                    self:GetLevelRewardInfo()
                else
                    DoEvent.ResponseEvent(Evt.Evt_Arena_Info, self.arenaInfo)
                end
            else
                DoEvent.ResponseEvent(Evt.Evt_Arena_Info)
            end
    	end
        if not isCross then
    	   Network.Send_A("getArenaInfo", {}, Recv)
        else
           Network.Send_A("cross@getArenaInfo", {}, Recv)
        end
    end
end
-- 跨服段位奖励数据
function ArenaInfoCtrl:GetLevelRewardInfo()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.arenaInfo:SetLevelRewardInfo(recv_data.data.levelRewardList)
            DoEvent.ResponseEvent(Evt.Evt_Arena_Info, self.arenaInfo)
        else
        end
    end
    Network.Send_A("getLevelRewardInfo", {type = 2}, Recv)
end

function ArenaInfoCtrl:GetScoreInfo()
	return self.arenaInfo
end

function ArenaInfoCtrl:GetCurrTurn()
    return self.arenaInfo:GetCurrTurn(day)
end

function ArenaInfoCtrl:GetFirstRewardIndex()
    return self.arenaInfo:GetFirstRewardIndex()
end

function ArenaInfoCtrl:IsJoinRace(day)
    return self.arenaInfo:IsJoinRace(day)
end

function ArenaInfoCtrl:SetRewardStatus(idx)
    local rewardDef = self.arenaInfo.levelRewardList[idx]
    rewardDef.isReward = true
end

function ArenaInfoCtrl:IsArenaRaceEnd()
    return self.arenaInfo:IsArenaRaceEnd()
end

function ArenaInfoCtrl:ResetArenaInfo()
    self.arenaInfo = nil
end

return ArenaInfoCtrl