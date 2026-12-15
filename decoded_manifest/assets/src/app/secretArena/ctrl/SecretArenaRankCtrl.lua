local SecretArenaRankCtrl = class("SecretArenaRankCtrl")

function SecretArenaRankCtrl:ctor()
    self.nation_rank = nil
    self.level_rank = nil
    --
    self.rank_from = 1
    self.dis = 20
end

function SecretArenaRankCtrl:Start()
    local function Response(tab_idx)
        if 0 == tab_idx then
            self:ResponseNationRank()
        elseif 1 == tab_idx then
            self:ResponseLevelRank()
        end
    end
    DoEvent.AddListenEvent(Evt.Evt_SecretArenaRank_Info, Response)
end

function SecretArenaRankCtrl:Over()
    self.nation_rank = nil
    self.level_rank = nil
    --
    self.rank_from = 1
    self.dis = 20
    DoEvent.RemoveListenEvent(Evt.Evt_SecretArenaRank_Info)
end

function SecretArenaRankCtrl:ResponseNationRank()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	if nil == self.nation_rank then
            	self.nation_rank = require("src.app.secretArena.data.SecretArenaNationData").new()
        		self.nation_rank:InitRankCnt(recv_data.data.allCount)
            end
        	self.nation_rank:InitSelfRank(recv_data.data.self)
        	self.nation_rank:InsertRankList(recv_data.data.rankList)
            DoEvent.ResponseEvent(Evt.Evt_SecretArenaRank_Info, self.nation_rank)
        else
            DoEvent.ResponseEvent(Evt.Evt_SecretArenaRank_Info)
        end
    end
    if self.nation_rank then
    	self.rank_from = self.nation_rank:GetRankCnt() + 1
    end
    local to = self.rank_from + self.dis - 1
    if nil == self.nation_rank or (self.nation_rank:GetRankCnt() < self.nation_rank.allCount and self.nation_rank:GetRankCnt() < self.rank_from) then
        Network.Send_A("rank", {rankType = 4001, fromRank = self.rank_from, toRank = to}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_SecretArenaRank_Info, self.nation_rank)
    end
end

function SecretArenaRankCtrl:ResponseLevelRank()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.level_rank = require("src.app.secretArena.data.SecretArenaLevelData").new()
            self.level_rank:SetData(recv_data.data)
            DoEvent.ResponseEvent(Evt.Evt_SecretArenaRank_Info, self.level_rank)
        else
            DoEvent.ResponseEvent(Evt.Evt_SecretArenaRank_Info)
        end
    end
    if nil == self.level_rank then
        Network.Send_A("coliseum@getRewardsInfo", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_SecretArenaRank_Info, self.level_rank)
    end
end

function SecretArenaRankCtrl:RemoveUpLvRewardByLv(rewardId, rank)
    self.level_rank:RemoveUpLvRewardByLv(rank)
    self.level_rank:SetRankRewardGot(rewardId)
end

-------------------------------------------------------------------
--///////////////////////////////////////////////////////////////--
--///////////////////////////////////////////////////////////////--
-------------------------------------------------------------------

function SecretArenaRankCtrl:ResetFromIdx()
	self.fromRank = 1
end

return SecretArenaRankCtrl