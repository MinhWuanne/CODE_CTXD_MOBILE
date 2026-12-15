--¹ú¼ÒÅÅÐÐ
local WRankView = class("WRankView")

function WRankView:ctor(rootview)
	self.rootview = rootview
	self.boxlview = wolf.UnitUIMgr:GetUINode(rootview, "BoxList")
	self.lbrank   = wolf.UnitUIMgr:GetUINode(rootview, "div3/lbRank")
end

function WRankView:Start()
	self:RequestRank(function(result)
		local rankdata = {}
		local ranklist = result.rankList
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
		end
		if selfrank then
			self:SetRankRwd(selfrank)
		end
	end)
end

function WRankView:ShowPlayerPopMenu(info, node)
    local playerId = info.playerId or PlayerData.id
    local playerName = info.name
    ChatMgr.ShowPlayerPopup(playerId, playerName, node)
end

function WRankView:SetVisible(visible)
	self.rootview:SetVisible(visible)
	if visible then
		self:Start()
	end
end

function WRankView:RequestRank(cb)
    local function Recv(evt_data)
	    local recv_data = Network.RecvEvt(evt_data)
	    if UserDefine.MsgRecvOK == recv_data.state then
	    	if cb then cb(recv_data.data) end
	    end
	end
    Network.Send_A("nation@killRank", {pageNo = 1}, Recv)
end

function WRankView:SetRankRwd(data)
    self.lbrank:SetTextStr(data.rank)
    if data.rewards and #data.rewards > 0 then
	    wolf.UnitUIMgr:GetUINode(self.rootview, "div3/lbRwd1"):SetTextStr(data.rewards[1].num)
	    wolf.UnitUIMgr:GetUINode(self.rootview, "div3/lbRwd2"):SetTextStr(data.rewards[2].num)
	    UIicon.SetIcon(wolf.UnitUIMgr:GetUINode(self.rootview, "div3/ivIcon1"), data.rewards[1].type, nil)
	    UIicon.SetIcon(wolf.UnitUIMgr:GetUINode(self.rootview, "div3/ivIcon2"), data.rewards[2].type, nil)
	end
end

return WRankView