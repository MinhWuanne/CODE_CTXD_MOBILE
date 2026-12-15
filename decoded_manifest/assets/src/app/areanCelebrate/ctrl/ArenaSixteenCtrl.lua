local ArenaSixteenCtrl = class("ArenaSixteenCtrl")

function ArenaSixteenCtrl:ctor()
    self.list = {}
end

function ArenaSixteenCtrl:Start()
    local function Response()
        self:ResponseInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Cross_Arena_Sixteen, Response)
    --
    AppUser.AddPush("cross@push@toast", "ArenaSixteenCtrl", function(pushData) self:PushFunc(pushData) end)
end

function ArenaSixteenCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Cross_Arena_Sixteen)
    AppUser.RemovePush("cross@push@toast", "ArenaSixteenCtrl")
end

function ArenaSixteenCtrl:ResponseInfo()
    if 0 ~= #self.list then
        DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Sixteen, self.list)
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                for _, info in ipairs(recv_data.data) do
                    local playerDef = require("src.app.areanCelebrate.data.ArenaSixteenData").new()
                    playerDef:SetData(info)
                    table.insert(self.list, playerDef)
                end
                DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Sixteen, self.list)
            else
                DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Sixteen)
            end
        end
        Network.Send_A("celebration@getSixteenList", {}, Recv)
    end
end

function ArenaSixteenCtrl:ResetInfo()
    self.list = {}
end

function ArenaSixteenCtrl:PushFunc(pushData)
    for _, info in ipairs(self.list) do
    end
end

return ArenaSixteenCtrl