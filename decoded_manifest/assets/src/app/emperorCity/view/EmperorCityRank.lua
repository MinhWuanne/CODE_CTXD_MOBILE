local EmperorCityRank = class("EmperorCityRank", require("src.app.common.view.UIDialogNew"))

-- 排名
function EmperorCityRank:ctor()
    self.super.ctor(self, DialogType.tishi)

    -- rank
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/emperor_city_rank.layout", true)
    wolf.UnitUIMgr:GetInstance():ToTop(self.ui)
    self.rank = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_rank/Panel_rank")
    self.rank:Show()

    -- rankbox
    self.rank_box = wolf.UnitUIMgr:GetUINode(self.rank, "common_rank_self")
end

function EmperorCityRank:Start(rank_self, rank_list)
    self.rank_self = rank_self
    self.rank_list = rank_list

    self.super.Start(self, self.rank, "emperor_rank_name", true, true, false)

    self:ShowRank()
end

function EmperorCityRank:Over()
    DownloadMgr.DeleteAllDownload("UIRank")

    self.rank:Hide()

    self.super.Over(self)
end

--rank
function EmperorCityRank:ShowRank()
    local rankDataSelf = self:GetRankItem(self.rank_self, false, true)

    UIRank.InitUI(self.rank_box, 480, #self.rank_list, function(index) return self:SetRankItem(index) end,
        "emperor_rank_col1", "emperor_rank_col2", 
        "emperor_rank_col3", "emperor_rank_col4", nil, nil, nil, rankDataSelf)
end

function EmperorCityRank:ShowPlayerPopMenu(info, node)
    local playerId = info.playerId or PlayerData.id
    local playerName = info.name
    ChatMgr.ShowPlayerPopup(playerId, playerName, node)
end

function EmperorCityRank:SetRankItem(index)
    index = index + 1
    local rankInfo = self.rank_list[index]

    return self:GetRankItem(rankInfo, index ~= 1, false)
end

function EmperorCityRank:GetRankItem(rankInfo, showOfficialName, isSelf)
    --官位
    local officialLevel = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_" .. rankInfo.officialLevel)
    local officialName  = nil
    if true == showOfficialName then
        officialName = rankInfo.officialName
    end

    local data = UIRank.CreateRankData()
    if nil ~= rankInfo then
        data.myself         = isSelf
        data.officer        = officialLevel
        data.officer_name   = officialName
        data.icon_data      = UIicon.RolePics(rankInfo)
        data.icon_data.mode = 1
        data.icon_data.id   = rankInfo.playerId or PlayerData.id
        data.name           = rankInfo.name
        data.level          = rankInfo.level
        data.number         = rankInfo.fightPower
        data.reward_data_1  = rankInfo.pay[1] ~= nil and UIicon.BoxRwd2ItemData(rankInfo.pay[1]) or nil
        data.reward_data_2  = rankInfo.pay[2] ~= nil and UIicon.BoxRwd2ItemData(rankInfo.pay[2]) or nil
        data.playerId       = rankInfo.playerId or PlayerData.id
        data.icon_fun       = function(idx, node) self:ShowPlayerPopMenu(rankInfo, node) end
    end
    return data
end

return EmperorCityRank