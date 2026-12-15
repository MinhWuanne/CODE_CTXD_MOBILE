local ArenaBuzzRewardCtrl = class("ArenaBuzzRewardCtrl")

function ArenaBuzzRewardCtrl:ctor()
    self.buzzReward = nil
end

function ArenaBuzzRewardCtrl:Start()
    local function Response()
        self:ResponseInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Cross_Arena_Buzz_Reward, Response)
end

function ArenaBuzzRewardCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Cross_Arena_Buzz_Reward)
end

function ArenaBuzzRewardCtrl:ResponseInfo()
    -- if self.buzzReward then
    --     DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Buzz_Reward, self.buzzReward)
    -- else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.buzzReward = require("src.app.areanCelebrate.data.ArenaBuzzRewardData").new()
                self.buzzReward:SetData(recv_data.data)
                DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Buzz_Reward, self.buzzReward)
            else
                DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Buzz_Reward)
            end
        end
        Network.Send_A("celebration@popularityReward", {}, Recv)
    -- end
end

function ArenaBuzzRewardCtrl:SetRewardStatus(rewardId)
    self.buzzReward:SetRewardStatus(rewardId)
end

return ArenaBuzzRewardCtrl