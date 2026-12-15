local CongratulateInfoCtrl = class("CongratulateInfoCtrl")

function CongratulateInfoCtrl:ctor()
    self.list = {}
end

function CongratulateInfoCtrl:Start()
    local function Response(vid)
        self:RequestList(vid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Congratulate_Info, Response)   
end

function CongratulateInfoCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Congratulate_Info)
end

function CongratulateInfoCtrl:RequestList(vid)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.blessInfoDef = (require "src.app.congratulate.data.CongratulateInfo").new()
            self.blessInfoDef:SetData(recv_data.data)
            --
            DoEvent.ResponseEvent(Evt.Evt_Congratulate_Info, self.blessInfoDef)
        else
            DoEvent.ResponseEvent(Evt.Evt_Congratulate_Info)
        end
    end
    Network.Send_A("bless@getInfo", {blessVid = vid}, Recv)
end

return CongratulateInfoCtrl