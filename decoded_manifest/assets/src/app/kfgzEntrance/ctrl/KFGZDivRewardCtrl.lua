local KFGZDivRewardCtrl = class("KFGZDivRewardCtrl")

function KFGZDivRewardCtrl:ctor()
    self.rewardInfo = nil
end

function KFGZDivRewardCtrl:Start()
    local function Response(seasonUid)
        self:RequestDivReward(seasonUid)
    end
    DoEvent.AddListenEvent(Evt.Evt_CrossFight_Div_Reward, Response)
end

function KFGZDivRewardCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_CrossFight_Div_Reward)
end

function KFGZDivRewardCtrl:RequestDivReward()
    if not self.rewardInfo then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                --
                self.rewardInfo = (require "src.app.kfgzEntrance.data.KFGZDivReward").new()
                self.rewardInfo:SetData(recv_data.data)
                --
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Div_Reward, self.rewardInfo)
            else
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Div_Reward)
            end
        end
        Network.Send_A("cross@showDivRewardList", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_CrossFight_Div_Reward, self.rewardInfo)
    end
end

function KFGZDivRewardCtrl:GetDivRewardInfo()
    return self.rewardInfo
end

function KFGZDivRewardCtrl:SetDivRewardStatus(div)
    for _, info in ipairs(self.rewardInfo.divList) do
        if info.div == div then
            info.rewardState = 2
            return
        end
    end
end

return KFGZDivRewardCtrl