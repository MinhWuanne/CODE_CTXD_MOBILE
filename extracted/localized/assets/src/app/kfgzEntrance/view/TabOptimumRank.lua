local TabOptimumRank = class("TabOptimumRank")

function TabOptimumRank:ctor(ui)
	self.ui = ui

	self.requestID = nil
	self.rankInfo = nil
	self.seasonUid = nil

	self.panel_title  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")
	self.panel_bottom = wolf.UnitUIMgr:GetUINode(self.ui, "panel_bottom")

	self.btn_reward = wolf.UnitUIMgr:GetUINode(self.panel_title, "btn_reward")
	self.btn_left 	= wolf.UnitUIMgr:GetUINode(self.panel_title, "btn_left")
	self.btn_right 	= wolf.UnitUIMgr:GetUINode(self.panel_title, "btn_right")
	self.btn_left:SetVisible(false)
	self.btn_right:SetVisible(false)

	self.btn_reward:Hide()
	
	self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SwitchRank("LEFT")
	end)
	self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SwitchRank("RIGHT")
	end)
	-- UIbtn.MakeBtn(self.btn_reward, "world_kfgz_pt_rank_reward", function()
	-- 	PageMgr.OpenView("src.app.kfgzEntrance.view.PtRankView", Common.Pack(self.rankInfo), Common.Pack(KFGZEntranceMgr.ui_rank))
	-- end)

	self.ui:Hide()
end

function TabOptimumRank:Start()
	self:RequestInfo(0)
end

function TabOptimumRank:Over()
	DoEvent.RemoveEvent(Evt.Evt_CrossFight_Rank, self.requestID)
	self.ui:Hide()
end

function TabOptimumRank:RequestInfo(seasonUid)
    local function RefreshUI(rankInfo)
    	if not rankInfo then
            print("--- server error ---")
        else
        	self.rankInfo = rankInfo
        	self.seasonUid = rankInfo.seasonUid
			--
			self:UpdateUI()
			self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_CrossFight_Rank, RefreshUI, seasonUid)
end

function TabOptimumRank:UpdateUI()
	if self.seasonUid <= 1 then
		self.btn_left:SetUIState(false)
	end
	wolf.UnitUIMgr:GetUINode(self.ui, "img_recv"):SetVisible(self.rankInfo.seasonOver)
	--
	self:UpdateRank()
	self:UpdateTitle()
	self:UpdateBottom()
end

function TabOptimumRank:UpdateRank()
	for i = 1, 3 do
		local rank = wolf.UnitUIMgr:GetUINode(self.ui, "rank_"..i)
		local lbl_point  = wolf.UnitUIMgr:GetUINode(rank, "lbl_point")
		local lbl_name 	 = wolf.UnitUIMgr:GetUINode(rank, "lbl_name")
		local img_nation = wolf.UnitUIMgr:GetUINode(rank, "img_nation")
		local bg 		 = wolf.UnitUIMgr:GetUINode(rank, "bg")
		--
		local info = self.rankInfo.ranks[i]
		local _t = {[1] = "lan", [2] = "hong", [3] = "lv"}
		if info then
			lbl_point:SetTextStr(string.format(Utils.GetString("world_kfgz_rank_info_1"), info.score))
			lbl_name:SetTextStr(info.serverId .. Utils.GetString(Utils.GetString(Utils.GetAreaName2(tonumber(info.forceId)))))
			img_nation:SetImageInfo("img_force_"..info.forceId)
			wolf.UnitUIMgr:GetUINode(bg, "left"):SetImageInfo(string.format("common_bg_%s_shubian", _t[tonumber(info.forceId)]))
			wolf.UnitUIMgr:GetUINode(bg, "right"):SetImageInfo(string.format("common_bg_%s_shubian", _t[tonumber(info.forceId)]))
			wolf.UnitUIMgr:GetUINode(bg, "fg"):SetImageInfo(string.format("common_bg_%s_fenge", _t[tonumber(info.forceId)]))
			wolf.UnitUIMgr:GetUINode(bg, "bg"):SetImageInfo(string.format("common_bg_%s", _t[tonumber(info.forceId)]))
		end
	end
end

function TabOptimumRank:UpdateTitle()
	local lbl_status = wolf.UnitUIMgr:GetUINode(self.panel_title, "lbl_status")
	local lbl_season = wolf.UnitUIMgr:GetUINode(self.panel_title, "lbl_season")
	local lbl_name 	 = wolf.UnitUIMgr:GetUINode(self.panel_title, "lbl_name")
	--
	lbl_status:SetTextStr(self.rankInfo.seasonOver and "world_kfgz_group_status_info_3" or "world_kfgz_group_status_info_2")
	lbl_season:SetTextStr(string.format(Utils.GetString("world_kfgz_rank_info_3"), self.rankInfo.seasonUid))
	lbl_name:SetTextStr(self.rankInfo.zoonName)
end

function TabOptimumRank:UpdateBottom()
	local lbl_rank = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "lbl_rank")
	local panel_reward = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "panel_reward")
	--
	lbl_rank:SetTextStr(string.format(Utils.GetString("world_kfgz_rank_info_2"), self.rankInfo.myRankItem.score, self.rankInfo.myRankItem.rank))
	local idx = 1
	for i = 4, 1, -1 do
		local item = wolf.UnitUIMgr:GetUINode(panel_reward, tostring(i))
		local reward = self.rankInfo.myRankItem.rewards[idx]
		item:SetVisible(reward~=nil)
		if reward then
	 		UIicon.SetItem(item, UIicon.RwdData3ItemData(reward))
	 	end
	 	idx = idx + 1
	end
end

function TabOptimumRank:SwitchRank(dir)
	local cur_season = self.seasonUid
	if "LEFT" == dir then
		if cur_season > 1 then
			cur_season = cur_season - 1
		end
	elseif "RIGHT" == dir then
		cur_season = cur_season + 1
	end
	self:RequestInfo(cur_season)
end

return TabOptimumRank