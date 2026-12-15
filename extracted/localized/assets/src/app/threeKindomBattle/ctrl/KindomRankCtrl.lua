local KindomRankCtrl = class("KindomRankCtrl")

function KindomRankCtrl:ctor()
    self.nation_rank = nil
    self.level_rank = nil
end

function KindomRankCtrl:Start()
    local function Response(rank_type)
        if 0 == rank_type then
            self:ResponseNationRank(moreData, forHead)
        elseif 1 == rank_type then
            self:ResponseLevelRank(moreData, forHead)
        end
    end
    DoEvent.AddListenEvent(Evt.Evt_Kingdom_Battle_Rank, Response)
end

function KindomRankCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Kingdom_Battle_Rank)
end

function KindomRankCtrl:ResponseNationRank()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.nation_rank = require("src.app.threeKindomBattle.data.KindomNationRankData").new()
            self.nation_rank:SetData(recv_data.data)
            DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Rank, self.nation_rank)
        else
            DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Rank)
        end
    end
    if nil == self.nation_rank then --本地没有数据，直接请求数据
        Network.Send_A("contend@getNationRank", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Rank, self.nation_rank)
    end
end

function KindomRankCtrl:ResponseLevelRank()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.level_rank = require("src.app.threeKindomBattle.data.KindomLevelRankData").new()
            self.level_rank:SetData(recv_data.data)
            DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Rank, self.level_rank)
        else
            DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Rank)
        end
    end
    if nil == self.level_rank then
        Network.Send_A("contend@getLevelRank", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Rank, self.level_rank)
    end
end

function KindomRankCtrl:RemoveUpLvRewardByLv(level)
    self.level_rank:RemoveUpLvRewardByLv(level)
end

function KindomRankCtrl:ResetNationRankData()
    self.nation_rank = nil
end

return KindomRankCtrl
