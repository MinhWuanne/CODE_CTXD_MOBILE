local FinalStakeInfoCtrl = class("FinalStakeInfoCtrl")

function FinalStakeInfoCtrl:ctor()
	self.finalStakeInfo = nil
end

function FinalStakeInfoCtrl:Start()
    local function Response()
    	self:RequestFinalInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Arena_Final_Stake_Info, Response)
end

function FinalStakeInfoCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Arena_Final_Stake_Info)
end

function FinalStakeInfoCtrl:RequestFinalInfo()
    if self.finalStakeInfo then
        DoEvent.ResponseEvent(Evt.Evt_Arena_Final_Stake_Info, self.finalStakeInfo)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
            	self.finalStakeInfo = require("src.app.arena.data.FinalStakeInfo").new()
            	self.finalStakeInfo:SetData(recv_data.data)
                DoEvent.ResponseEvent(Evt.Evt_Arena_Final_Stake_Info, self.finalStakeInfo)
            else
                DoEvent.ResponseEvent(Evt.Evt_Arena_Final_Stake_Info)
            end
    	end
        Network.Send_A("cross@arenaPlayerStakeList", {}, Recv)
    end
end

function FinalStakeInfoCtrl:GetStakeByGroupId(id)
    return self.finalStakeInfo:GetStakeByGroupId(id)
end

function FinalStakeInfoCtrl:GetStakeByIdx(idx)
    return self.finalStakeInfo.stakeListEx[idx]
end

function FinalStakeInfoCtrl:SetUniqueIdByGroupId(groupId, uniqueId)
    self.finalStakeInfo:SetUniqueIdByGroupId(groupId, uniqueId)
end

return FinalStakeInfoCtrl