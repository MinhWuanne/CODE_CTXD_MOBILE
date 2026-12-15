local SecretArenaView = class("SecretArenaView")

function SecretArenaView:ctor(ui)
	self.ui = ui

	self.infoID = nil
	self.heroCnt = 6
	self.refreshCnt = 0
	self.info = {}
	--
	self.panel_times = wolf.UnitUIMgr:GetUINode(self.ui, "panel_times")
	self.panel_hero  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero")
	self.panel_btns  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns")
	self.btn_switch  = wolf.UnitUIMgr:GetUINode(self.panel_btns, "panel_switch/btn_switch")
	self.btn_rank    = wolf.UnitUIMgr:GetUINode(self.panel_btns, "panel_rank/btn_rank")
	self.img_red     = wolf.UnitUIMgr:GetUINode(self.panel_btns, "panel_rank/img_red")
	self.btn_king    = wolf.UnitUIMgr:GetUINode(self.panel_btns, "panel_king/btn_king")
	self.btn_rule	 = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_rule")
	self.btn_add 	 = wolf.UnitUIMgr:GetUINode(self.panel_times, "btn_add")
	self.lbl_times 	 = wolf.UnitUIMgr:GetUINode(self.panel_times, "lbl_times")
    self.box_player  = wolf.UnitUIMgr:GetUINode(self.ui, "box_player")
	--
	self.btn_switch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:RefreshHeros()
	end)
	self.btn_rank:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.OpenView("src.app.secretArena.view.SecretArenaRankView", Common.Pack(nil), Common.Pack(SecretArenaMgr.ui_rank))
	end)
	self.btn_king:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.OpenView("src.app.secretArena.view.SecretArenaChallengeKing", Common.Pack(nil), Common.Pack(SecretArenaMgr.ui_king))
	end)
	self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local first, second = UIHelper.GetRule("secretArena_challenge_rule_", 5)
		PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
	end)
	self.btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.OpenView("src.app.secretArena.view.SecretArenaBuyTimes", Common.Pack(self.info.cost.num), Common.Pack(SecretArenaMgr.ui_times))
	end)
    self.box_player:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetBoxItem(event)
    end)
	self.ui:Hide()
end

function SecretArenaView:Start()
    local function RefreshUI(info)
    	if not info then
            print("--- server error ---")
        else
        	self.info = SecretArenaMgr.secretArenaCtrl:GetSecretArenaData()
        	self.refreshCnt = #self.info.list
        	--
        	self:SetRankRewardRed()
        	self:UpdateUI()
			self.ui:Show()
			--
        	if (SecretArenaMgr.myRank ~= -1 and self.info.myRank < SecretArenaMgr.myRank) or
        		(SecretArenaMgr.myRank == 0 and self.info.myRank > 0) then
        		TipsMgr.ShowMsgRemind("secretArena_info_15")
        	end
        	SecretArenaMgr.myRank = self.info.myRank
        	SecretArenaMgr.ui_title:Show()
        end
    end
    self.infoID = DoEvent.RequestEvent(Evt.Evt_SecretArena_Info, RefreshUI)
end

function SecretArenaView:Over()
	DoEvent.RemoveEvent(Evt.Evt_SecretArena_Info, self.infoID)
end

function SecretArenaView:UpdateUI()
	self:UpdateChallengeTimes()
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "panel_king"):SetVisible(self.info.challengeKing)
	--
	self.totalRankList, self.myIdx = SecretArenaMgr.secretArenaCtrl:GetTotalRankList()
	self.box_player:SetItemNum(#self.totalRankList)
	self.box_player:SetFirstItem(self.myIdx-1)
	--
	self:UpdateHeros()
end

function SecretArenaView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.totalRankList[index]
    --
    local icon = wolf.UnitUIMgr:GetUINode(ui, "icon")
    local rich_intro = wolf.UnitUIMgr:GetUINode(ui, "rich_intro")
    local bg = wolf.UnitUIMgr:GetUINode(ui, "bg")
    icon:SetImageInfo(Utils.GetNationIconHW(data.forceId))
    if PlayerData.serverId == data.serverId and PlayerData.uniqueId == data.playerUid then
    	if data.rank == 0 then
    		rich_intro:SetTextStr(string.format(Utils.GetString("secretArena_info_17"), Utils.GetString("feat_no_rank")))
    	else
    		rich_intro:SetTextStr(string.format(Utils.GetString("secretArena_info_17"), data.rank))
    	end
    	bg:SetImageInfo("tanchuang_xinxi_title_bg")
    else
    	rich_intro:SetTextStr(string.format(Utils.GetString("secretArena_info_13"), data.serverName .. data.playerName, data.rank))
    	bg:SetImageInfo("")
    end
end

function SecretArenaView:UpdateChallengeTimes()
	self.info = SecretArenaMgr.secretArenaCtrl:GetSecretArenaData()
	self.lbl_times:SetTextStr(self.info.times .. "/" .. self.info.maxTimes)
end

function SecretArenaView:UpdateHeros()
	for i = 1, self.heroCnt do
		wolf.UnitUIMgr:GetUINode(self.panel_hero, "panel_" .. i):SetVisible(i <= self.refreshCnt)
		if i <= self.refreshCnt then
			self:UpdateOneHero(i)
		end
	end
end

function SecretArenaView:UpdateOneHero(idx)
	local panel_hero 	= wolf.UnitUIMgr:GetUINode(self.panel_hero, "panel_" .. idx)
	local btn_fast 		= wolf.UnitUIMgr:GetUINode(panel_hero, "btn_fast")
	local btn_challenge = wolf.UnitUIMgr:GetUINode(panel_hero, "btn_challenge")
	local lbl_name 		= wolf.UnitUIMgr:GetUINode(panel_hero, "lbl_name")
	local rich_fp 		= wolf.UnitUIMgr:GetUINode(panel_hero, "rich_fp")
	local rich_rank 	= wolf.UnitUIMgr:GetUINode(panel_hero, "rich_rank")
	local img_hero 		= wolf.UnitUIMgr:GetUINode(panel_hero, "img_hero")
	--
	local data = self.info.list[idx]
	if not data then return end
	lbl_name:SetTextStr(data.playerName)
	rich_fp:SetTextStr(string.format(Utils.GetString("kindom_battle_dialogbox_info_26"), Utils.NumberFormat(data.fightPower)))
	rich_rank:SetTextStr(string.format(Utils.GetString("secretArena_info_11"), idx == 1 and "new_red" or "new_zhanli", data.rank))
	img_hero:SetImageFileInfo(string.format("Data/Art/Action/role/hero_big/%s.action", data.pic))
	img_hero:SetImageInfo("idle_5")
	--
	UIbtn.MakeBtn(btn_fast, "emperor_bat_challenge_quick", function()
		SecretArenaMgr.StartBattle(data.playerUid, data.rank, SecretArenaMgr.FIGHT_TYPE.QUICK, false, function()
		end)
	end)
	UIbtn.MakeBtn(btn_challenge, "emperor_bat_challenge", function()
		SecretArenaMgr.ShowBattleView(data.playerUid, data.rank, false)
	end)
end

--消失的动画
function SecretArenaView:PlayRivialHide()
    for i = 1, self.heroCnt do
		local panel_hero 	= wolf.UnitUIMgr:GetUINode(self.panel_hero, "panel_" .. i)
		local lbl_name 		= wolf.UnitUIMgr:GetUINode(panel_hero, "lbl_name")
		local rich_fp 		= wolf.UnitUIMgr:GetUINode(panel_hero, "rich_fp")
		local img_hero 		= wolf.UnitUIMgr:GetUINode(panel_hero, "img_hero")
        rich_fp:Hide()
        lbl_name:Hide()
        img_hero:PlayHide()
        local function HideAnimOver()
            img_hero:Hide()
            --准备数据
            self:UpdateHeros()
			self.totalRankList = SecretArenaMgr.secretArenaCtrl:GetTotalRankList()
			self.box_player:RefreshItem()
            self:PlayRivialShow()
        end 
        img_hero:AddEventLua(Evt.Evt_Core_UI_Hide_Over, HideAnimOver)
    end
end

function SecretArenaView:PlayRivialShow()
    for i = 1, self.heroCnt do
		local panel_hero 	= wolf.UnitUIMgr:GetUINode(self.panel_hero, "panel_" .. i)
		local lbl_name 		= wolf.UnitUIMgr:GetUINode(panel_hero, "lbl_name")
		local rich_fp 		= wolf.UnitUIMgr:GetUINode(panel_hero, "rich_fp")
		local img_fp 		= wolf.UnitUIMgr:GetUINode(panel_hero, "img_fp")
		local img_hero 		= wolf.UnitUIMgr:GetUINode(panel_hero, "img_hero")
        rich_fp:Hide()
        lbl_name:Hide()
        img_fp:Hide()
        img_hero:Hide()
        img_hero:PlayShow()
        local function ShowAnimOver()
            rich_fp:Show()
            lbl_name:Show()
            img_fp:Show()
            img_hero:Show()
        end 
        img_hero:AddEventLua(Evt.Evt_Core_UI_Show_Over, ShowAnimOver)
    end
end

function SecretArenaView:RefreshHeros()
	SecretArenaMgr.RefreshColisem(function(data)
		self.info = data
		wolf.UnitUIMgr:GetUINode(self.panel_btns, "panel_king"):SetVisible(self.info.challengeKing)
		self:PlayRivialHide()
	end)
end

function SecretArenaView:SetRankRewardRed()
	self.img_red:SetVisible(SecretArenaMgr.HASRED or false)
end

return SecretArenaView