local PtRankView = class("PtRankView", require "src.app.common.view.UIDialogNew")

function PtRankView:ctor(ui)
	self.ui = ui

	self.lbl_title = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")
	self.lbl_season = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_season")
	self.lbl_status = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_status")
	self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
	self.btn_left = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.rank = wolf.UnitUIMgr:GetUINode(self.ui, "rank")

	self.btn_left:Hide()
	self.btn_right:Hide()

	self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
	end)
	self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
	end)

    self.super.ctor(self, DialogType.tishi)
end

function PtRankView:Start(rankInfo)
	self.rankInfo = rankInfo
	self.myRank, self.rankList = rankInfo.myRankItem, rankInfo.ranks
	self.lbl_status:SetTextStr(rankInfo.seasonOver and "world_kfgz_group_status_info_3" or "world_kfgz_group_status_info_2")
	self:UpdateUI()
	self.ui:Show()
    self.super.Start(self, self.ui, "activity_festival_activity_intro")
end

function PtRankView:Over()
	self.ui:Hide()
    self.super.Over(self)
end

function PtRankView:UpdateUI()
    local rankDataSelf = self:GetRankItem(self.myRank, true)
    --
	self.lbl_season:SetTextStr(string.format(Utils.GetString("world_kfgz_rank_info_3"), self.rankInfo.seasonUid))
	UIRank.InitUI(self.rank,
		400,
		#self.rankList,
		function(index) return self:SetRankItem(index) end,
		"world_kfgz_pt_rank_1",
		"world_kfgz_pt_rank_2",
		"world_kfgz_pt_rank_3",
		"world_kfgz_pt_rank_4",
		nil,
		nil,
		nil,
		rankDataSelf)
end

function PtRankView:SetRankItem(index)
    index = index + 1
    local rankInfo = self.rankList[index]
    return self:GetRankItem(rankInfo, false)
end

function PtRankView:GetRankItem(rankInfo, isSelf)
    local data = UIRank.CreateRankData()
    if nil ~= rankInfo then
        data.myself         = isSelf
        data.rank           = rankInfo.rank
        data.force 			= rankInfo.forceId
        data.force_pos 		= 2
        data.force_intro    = rankInfo.serverName..'-'..Utils.GetString(Utils.GetNationName(rankInfo.forceId))
        data.name           = rankInfo.serverName
        data.number         = rankInfo.score
        data.reward_data_1  = rankInfo.rewards[1] ~= nil and UIicon.BagItemInfo(rankInfo.rewards[1]) or nil
        data.reward_data_2  = rankInfo.rewards[2] ~= nil and UIicon.BagItemInfo(rankInfo.rewards[2]) or nil
    end
    return data
end

return PtRankView