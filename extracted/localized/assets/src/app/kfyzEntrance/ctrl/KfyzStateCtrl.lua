local KfyzStateCtrl = class("KfyzStateCtrl")

function KfyzStateCtrl:ctor()
	self.stateInfo = nil
end

function KfyzStateCtrl:Start()
    local function Response()
        self:RequestInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Kfyz_State_Info, Response)
end

function KfyzStateCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Kfyz_State_Info)
end

function KfyzStateCtrl:RequestInfo()
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.stateInfo = require("src.app.kfyzEntrance.data.KfyzStateInfo").new()
        	self.stateInfo:SetData(recv_data.data)
            DoEvent.ResponseEvent(Evt.Evt_Kfyz_State_Info, self.stateInfo)
        else
            DoEvent.ResponseEvent(Evt.Evt_Kfyz_State_Info)
        end
	end
    Network.Send_A("yz@getStateInfo", {}, Recv)
end

function KfyzStateCtrl:GetStateInfo()
	return self.stateInfo
end

function KfyzStateCtrl:GetNationInfo(serverId, forceId)
    return self.stateInfo:GetNationInfo(serverId, forceId)
end

function KfyzStateCtrl:GetServerInfo(serverId)
    return self.stateInfo:GetServerInfo(serverId)
end

function KfyzStateCtrl:GetServerInfoByIdx(idx)
    return self.stateInfo:GetServerInfoByIdx(idx)
end

function KfyzStateCtrl:RefreshStateInfo(data)
    self.stateInfo:SetData(data)
end

return KfyzStateCtrl