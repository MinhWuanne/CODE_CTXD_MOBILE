local KFGZSeasonRewardCtrl = class("KFGZSeasonRewardCtrl")

function KFGZSeasonRewardCtrl:ctor()
    self.rewardInfo = nil
end

function KFGZSeasonRewardCtrl:Start()
    local function Response()
        self:RequestKFSeasonReward()
    end
    DoEvent.AddListenEvent(Evt.Evt_CrossFight_Season_Reward, Response)
end

function KFGZSeasonRewardCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_CrossFight_Season_Reward)
end

function KFGZSeasonRewardCtrl:RequestKFSeasonReward()
    if not self.rewardInfo then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                --
                self.rewardInfo = (require "src.app.kfgzEntrance.data.KFGZSeasonReward").new()
                self.rewardInfo:SetData(recv_data.data)
                --
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Season_Reward, self.rewardInfo)
            else
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Season_Reward)
            end
        end
        Network.Send_A("cross@showScoreRewardList", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_CrossFight_Season_Reward, self.rewardInfo)
    end
end

function KFGZSeasonRewardCtrl:GetSeasonRewardInfo()
    return self.rewardInfo
end

function KFGZSeasonRewardCtrl:SetSeasonRewardStatus(id)
    for _, info in ipairs(self.rewardInfo.scoreList) do
        if info.scoreId == id then
            info.rewardState = 2
            return
        end
    end
end

return KFGZSeasonRewardCtrl