local TabPtRank = class("TabPtRank")

function TabPtRank:ctor(ui)
	self.ui = ui

	self.requestID = nil

	self.box 		= wolf.UnitUIMgr:GetUINode(self.ui, "box")
	self.lbl_title 	= wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")
	self.btn_right 	= wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
	self.btn_left 	= wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.lbl_season = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_season")
	self.lbl_status = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_status")
	self.btn_right:SetVisible(false)
	self.btn_left:SetVisible(false)
	--
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:SetBoxItem(evt)
	end)
	--
	self.ui:Hide()
end

function TabPtRank:Start()
    local function RefreshUI(rankInfo)
    	if not rankInfo then
            print("--- server error ---")
        else
        	self.rankInfo = rankInfo
        	self.seasonUid = rankInfo.seasonUid
			self.rankList = rankInfo.ranks
			--
			self:UpdateUI()
			self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_CrossFight_Rank, RefreshUI, seasonUid)
end

function TabPtRank:Over()
	DoEvent.RemoveEvent(Evt.Evt_CrossFight_Rank, self.requestID)
	self.requestID = nil
	self.ui:Hide()
end

function TabPtRank:UpdateUI()
	self.lbl_status:SetTextStr("world_kfgz_group_status_info_"..(self.rankInfo.seasonOver and 3 or 2))
	self.lbl_season:SetTextStr(string.format(Utils.GetString("world_kfgz_rank_info_4"), self.rankInfo.seasonUid, os.date("%Y-%m-%d", Utils.TimeToGMT(self.rankInfo.startTime/1000)), os.date("%Y-%m-%d", Utils.TimeToGMT(self.rankInfo.endTime/1000))))
    self.lbl_title:SetTextStr(self.rankInfo.zoonName)
	--
	self.box:SetItemNum(#self.rankList)
    self.box:SetFirstItem(self.rankInfo.selfIdx-1)
end

function TabPtRank:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.rankList[index]
    --
    local panel_reward  = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")
    local lbl_pt 		= wolf.UnitUIMgr:GetUINode(ui, "lbl_pt")
    local lbl_server 	= wolf.UnitUIMgr:GetUINode(ui, "lbl_server")
    local icon_nation 	= wolf.UnitUIMgr:GetUINode(ui, "icon_nation")
    local lbl_rank 		= wolf.UnitUIMgr:GetUINode(ui, "lbl_rank")
    local panel_select 	= wolf.UnitUIMgr:GetUINode(ui, "panel_select")
    local img_bg        = wolf.UnitUIMgr:GetUINode(ui, "img_bg")
    --
    lbl_pt:SetTextStr(data.score)
    lbl_server:SetTextStr(data.serverName..'-'..Utils.GetString(Utils.GetNationName(tonumber(data.forceId))))
    lbl_rank:SetTextStr(data.rank)
    icon_nation:SetImageInfo(Utils.GetForceIcon(tonumber(data.forceId)))
    --
    if (tonumber(data.forceId) == PlayerData.force) and (tonumber(data.serverId) == PlayerData.serverId) then
        panel_select:SetVisible(true)
        img_bg:SetImageInfo("common_guojiarenwu_paimingtiao_lv")
    else
        panel_select:SetVisible(false)
        img_bg:SetImageInfo("common_guojiarenwu_paimingtiao_lan")
    end
    --
    local rewardCnt = #data.rewards > 2 and 2 or #data.rewards
    for i = 1, 2 do
        local child = wolf.UnitUIMgr:GetUINode(panel_reward, "reward"..i)
        child:SetVisible(i<=rewardCnt)
        if i<=rewardCnt then
            UIicon.SetItem(child, UIicon.ActivityFestivalPropData(data.rewards[i]))
        end
    end
    panel_reward:SetLocalPos(cc.p(858+(2-rewardCnt)*(72-25), 0))
end

return TabPtRank