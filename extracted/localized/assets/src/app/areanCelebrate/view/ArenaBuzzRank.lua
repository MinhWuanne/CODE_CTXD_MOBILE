local ArenaBuzzRank = class("ArenaBuzzRank", require "src.app.common.view.UIDialogNew")

function ArenaBuzzRank:ctor(ui)
    self.ui = ui

    self.rank = wolf.UnitUIMgr:GetUINode(self.ui, "rank")

    self.super.ctor(self, DialogType.tishi)
end

function ArenaBuzzRank:Start(rankInfo)
    -- self:UpdateUI()
    PlayerRankMgr.SetCross(PlayerHeroInfoType.CROSS_ARENA)
    PlayerRankMgr.ShowRankInOtherMgr(2001, self)
    self.ui:Show()
    self.super.Start(self, self.ui, "arenaCelebrate_buzz_rank_title")
end

function ArenaBuzzRank:Over()
    self.ui:Hide()
    self.super.Over(self)
end

function ArenaBuzzRank:Show(rank_info)
    UIRank.InitUI(self.rank,
        475,
        #rank_info,
        PlayerRankMgr.GetDatasByIdx, 
        "arenaCelebrate_buzz_rank_info_1",
        "arenaCelebrate_buzz_rank_info_2",
        "arenaCelebrate_buzz_rank_info_3",
        "arenaCelebrate_buzz_rank_info_4",
        nil,
        PlayerRankMgr.CheckDatas,
        nil,
        rank_info.self)
end

function ArenaBuzzRank:SetRankNum( num, top_data, scroll )
    UIRank.InitUI(self.rank,
        475,
        num,
        PlayerRankMgr.GetDatasByIdx,
        "arenaCelebrate_buzz_rank_info_1",
        "arenaCelebrate_buzz_rank_info_2",
        "arenaCelebrate_buzz_rank_info_3",
        "arenaCelebrate_buzz_rank_info_4",
        nil,
        PlayerRankMgr.CheckDatas,
        nil,
        top_data)
    if scroll then
        local box = wolf.UnitUIMgr:GetUINode(self.rank,"rank")
        box:SetCurScroll(scroll)
    end
end

function ArenaBuzzRank:SetChangeNum(dis)
end




function ArenaBuzzRank:UpdateUI()
    local rankDataSelf = self:GetRankItem(self.myRank, true)
    --
    UIRank.InitUI(self.rank,
        525,
        #self.rankList,
        function(index) return self:SetRankItem(index) end,
        "arenaCelebrate_buzz_rank_info_1",
        "arenaCelebrate_buzz_rank_info_2",
        "arenaCelebrate_buzz_rank_info_3",
        "arenaCelebrate_buzz_rank_info_4",
        nil,
        nil,
        nil,
        rankDataSelf)
end

function ArenaBuzzRank:SetRankItem(index)
    index = index + 1
    local rankInfo = self.rankList[index]
    return self:GetRankItem(rankInfo, false)
end

function ArenaBuzzRank:GetRankItem(rankInfo, isSelf)
    local data = UIRank.CreateRankData()
    if nil ~= rankInfo then
        data.myself         = isSelf
        data.rank           = rankInfo.rank
        data.force          = rankInfo.forceId
        data.force_pos      = 2
        data.force_intro    = rankInfo.serverName..'-'..Utils.GetString(Utils.GetNationName(rankInfo.forceId))
        data.name           = rankInfo.serverName
        data.number         = rankInfo.score
        data.reward_data_1  = rankInfo.rewards[1] ~= nil and UIicon.BagItemInfo(rankInfo.rewards[1]) or nil
        data.reward_data_2  = rankInfo.rewards[2] ~= nil and UIicon.BagItemInfo(rankInfo.rewards[2]) or nil
    end
    return data
end

return ArenaBuzzRank