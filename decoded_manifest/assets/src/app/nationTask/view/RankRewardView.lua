local RankRewardView = class("RankRewardView")

function RankRewardView:ctor(ui)
	self.ui = ui
	self.boxlview = wolf.UnitUIMgr:GetUINode(self.ui, "BoxList")
	self.lbrank   = wolf.UnitUIMgr:GetUINode(self.ui, "div3/lbRank")
	self.ui:Hide()
end

function RankRewardView:Start()
	self.boxlview:Hide()
	self:RequestRank(function(result)
		local rankdata = {}
		local ranklist = result.rankList or {}
		local selfrank = result.myRank
		local function GetItemData(index)
			local info = ranklist[index+1]
			local data = rankdata[index+1]
			if not data then
				data = UIRank.CreateRankData()
				rankdata[index+1]   = data
				info.pic            = info.playerPic
				data.icon_data      = UIicon.RolePics(info)
				data.myself         = info.rank == selfrank.rank
				data.rank           = info.rank
				data.name           = info.playerName
				data.level          = info.playerLv
				data.number         = info.harm
				data.reward_data_1  = info.rewards[1] ~= nil and UIicon.BoxRwd2ItemData(info.rewards[1]) or nil
				data.reward_data_2  = info.rewards[2] ~= nil and UIicon.BoxRwd2ItemData(info.rewards[2]) or nil
		        data.playerId       = info.playerId or PlayerData.id
		        data.icon_fun       = function(idx, node) self:ShowPlayerPopMenu(info, node) end
			end
			return data
		end
		if ranklist and table.GetN(ranklist) > 0 then
			UIRank.InitUI(self.boxlview, 480, #ranklist, GetItemData, 
            "emperor_rank_col1", "emperor_rank_col2", "world_ui_shadishu", "emperor_rank_col4")
            self.boxlview:Show()
		end
		if selfrank then
			self:SetRankRwd(selfrank)
		end
		self.ui:Show()
	end)
end

function RankRewardView:Over()
	DownloadMgr.DeleteAllDownload("UIRank")
	self.ui:Hide()
end

function RankRewardView:ShowPlayerPopMenu(info, node)
    local playerId = info.playerId or PlayerData.id
    local playerName = info.name
    ChatMgr.ShowPlayerPopup(playerId, playerName, node)
end

function RankRewardView:RequestRank(cb)
    local function Recv(evt_data)
	    local recv_data = Network.RecvEvt(evt_data)
	    if UserDefine.MsgRecvOK == recv_data.state then
	    	if cb then cb(recv_data.data) end
	    end
	end
	local request = "nation@killRank"
	if WGroupMgr.IsInCFT() then
		request = "ovo@"..request
	end
    Network.Send_A(request, {pageNo = 1}, Recv)
end

function RankRewardView:SetRankRwd(data)
    self.lbrank:SetTextStr(data.rank)
    if data.rewards and #data.rewards > 0 then
	    wolf.UnitUIMgr:GetUINode(self.ui, "div3/lbRwd1"):SetTextStr(data.rewards[1].num)
	    wolf.UnitUIMgr:GetUINode(self.ui, "div3/lbRwd2"):SetTextStr(data.rewards[2].num)
	    UIicon.SetIcon(wolf.UnitUIMgr:GetUINode(self.ui, "div3/ivIcon1"), data.rewards[1].type, nil)
	    UIicon.SetIcon(wolf.UnitUIMgr:GetUINode(self.ui, "div3/ivIcon2"), data.rewards[2].type, nil)
	end
end

return RankRewardView