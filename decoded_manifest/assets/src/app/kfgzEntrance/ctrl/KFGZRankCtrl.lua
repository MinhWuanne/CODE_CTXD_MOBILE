local KFGZRankCtrl = class("KFGZRankCtrl")

function KFGZRankCtrl:ctor()
	self.rankList = nil
end

function KFGZRankCtrl:Start()
    local function Response(seasonUid)
    	self:RequestKFRank(seasonUid)
    end
    DoEvent.AddListenEvent(Evt.Evt_CrossFight_Rank, Response)
end

function KFGZRankCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_CrossFight_Rank)
end

function KFGZRankCtrl:RequestKFRank(seasonUid)
    if not self.rankList then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local rankInfo = (require "src.app.kfgzEntrance.data.KFGZRankData").new()
                rankInfo:SetData(recv_data.data)
                self.rankList = rankInfo
                --
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Rank, self.rankList)
            else  
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Rank)
            end
        end
        Network.Send_A("cross@getCrossScoreRanks", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_CrossFight_Rank, self.rankList)
    end
end

return KFGZRankCtrl