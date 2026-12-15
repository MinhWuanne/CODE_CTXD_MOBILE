local ArenaView = class("ArenaView")

function ArenaView:ctor(ui)
	self.ui = ui

	self.tab_idx = -1
	self.isRegist = false
	self.matchStage = 0
	self.arenaType = 0
	self.isCross = false
	self.tabView = {}
	self.tabFile = {"TabSignView", "TabRankView", "TabFinalsView"}

	self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
	self.con_panel = wolf.UnitUIMgr:GetUINode(self.ui, "con_panel")
end

function ArenaView:Start(arenaType, isRegist, matchStage)
	self.arenaType = arenaType
	self.isCross = (ArenaMgr.ARENA_TYPE.Cross == arenaType) and true or false
	if not self.tabs then
		local tab_txt = {"arena_fight_signup", "arena_fight_pt_race"}
		if self.isCross then
			tab_txt = {"arena_fight_signup", "arena_fight_pt_race", "arena_fight_finials_race"}
		end
		self.tabs = UITab.MakeTabHorDlg(self.panel_tab, 1334, tab_txt)
		self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt) self:SwitchTab(evt) end)
	end
	local function Callback(isRegist, matchStage)
		self.tab_idx = isRegist and ArenaMgr.TAB_INDEX.Rank or ArenaMgr.TAB_INDEX.Sign
		if isRegist then
			if not matchStage then
				self.tab_idx = ArenaMgr.TAB_INDEX.Rank				
			elseif matchStage and 0 == matchStage then
				self.tab_idx = ArenaMgr.TAB_INDEX.Rank
			else
				self.tab_idx = ArenaMgr.TAB_INDEX.Finals
			end
		else
			self.tab_idx = ArenaMgr.TAB_INDEX.Sign
		end
		self.isRegist = isRegist
		self.matchStage = matchStage

		if not self.isRegist then
			UnLockMgr.AddLockMark(self.tabs:GetTabControl(ArenaMgr.TAB_INDEX.Rank), ArenaMgr.TAB_INDEX.Rank, UnLockMgr.RT)
			if self.isCross then
				UnLockMgr.AddLockMark(self.tabs:GetTabControl(ArenaMgr.TAB_INDEX.Finals), ArenaMgr.TAB_INDEX.Finals, UnLockMgr.RT)
			end
		end
		PageMgr.SetMgrStartArags("ArenaMgr", Common.Pack(self.arenaType, self.isRegist, self.matchStage))
		self.tabs:InitTab(self.tab_idx)
		self.ui:Show()
	end
	if nil == isRegist or nil == matchStage then
		ArenaMgr.IsRegist(self.arenaType, Callback)
	else
		Callback(isRegist, matchStage)
	end
	--
    AppUser.AddPush("push@preArenaBattle", "ArenaView", function(pushData) self:PushFunc(pushData, "PREVIEWBATTLE") end)
	--
	TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ArenaEnter)
	if self.isCross then
		CrossShot.Activity( 1 )
	end
end

function ArenaView:Over()
	for _, view in pairs(self.tabView) do
		view:Over()
	end
	self.tabView = {}
    AppUser.RemovePush("push@preArenaBattle", "ArenaView")
    if self.isCross then
		CrossShot.Hide()
	end
end

function ArenaView:SwitchTab(evt)
    local idx = evt:GetData_int()
	if (idx == ArenaMgr.TAB_INDEX.Rank or idx == ArenaMgr.TAB_INDEX.Finals) and not self.isRegist then
		MessageInfo.ShowMsgError("arena_fight_not_regist")
		local lastTab = self.tabs:GetLastTab()
		self.tabs:SetTab(lastTab==-1 and ArenaMgr.TAB_INDEX.Sign or lastTab)
	else
	    self.tab_idx = idx
	    self.con_panel:SetIndex(self.tab_idx)
		local tab_panel = self.con_panel:GetControlByIndex(self.tab_idx)
		local prePath = "src.app.arena.view."
		for i = 1, #self.tabFile do
			if i == self.tab_idx+1 then
				if not self.tabView[i] then
					local tab_view = require(prePath .. self.tabFile[i]).new(tab_panel)
					self.tabView[i] = tab_view
				end
				self.tabView[i]:Start(self.isRegist, self.isCross)
			else
				if self.tabView[i] then
					self.tabView[i]:Over()
				end
			end
		end
	end
end

function ArenaView:GetArenaState()
	if not self.isRegist then
		return ArenaMgr.TAB_INDEX.Sign
	else
		if not self.matchStage then
			return ArenaMgr.TAB_INDEX.Rank
		else
			if self.matchStage == 0 then
				return ArenaMgr.TAB_INDEX.Rank
			else
				return ArenaMgr.TAB_INDEX.Finals
			end
		end
	end
end

function ArenaView:UnLockMark()
	self.isRegist = true
	PageMgr.SetMgrStartArags("ArenaMgr", Common.Pack(self.arenaType, true, self.matchStage))
	UnLockMgr.RemoveLockMark(self.tabs:GetTabControl(ArenaMgr.TAB_INDEX.Rank), ArenaMgr.TAB_INDEX.Rank)
	if self.isCross then
		UnLockMgr.RemoveLockMark(self.tabs:GetTabControl(ArenaMgr.TAB_INDEX.Finals), ArenaMgr.TAB_INDEX.Finals)
	end
	self.tabs:SetTab(ArenaMgr.TAB_INDEX.Rank)
end

function ArenaView:PushFunc(pushData, tag)
	if self.isCross then
		if "PREVIEWBATTLE" == tag then
			local function Callback(previewBattleData)
        		if previewBattleData.isTurn then
        			ArenaMgr.arenaInfoCtrl:ResetArenaInfo()
        			if self.tab_idx == ArenaMgr.TAB_INDEX.Rank then
        				self.tabView[self.tab_idx+1]:Start(self.isRegist, self.isCross)
        			end
        		else
		    		local battleArrayData = {}
		    		battleArrayData.battleType = BattleConstants.BattleType.CrossArena
		    		PageMgr.CloseStackViews()
					PageMgr.OpenMgr("BattleUIMgr", Common.Pack(battleArrayData, nil, previewBattleData))
				end
			end
			BattleUIMgr.PreviewBattle(BattleConstants.BattleType.CrossArena, nil, Callback)
		elseif "WATCHBATTLE" == tag then
		end
	end
end

return ArenaView