local KFEntranceView = class("KFEntranceView")

function KFEntranceView:ctor(ui)
	self.ui = ui

	-- KFGZEntranceMgr.KFGZ_INFO.seasonOver = true

	self.tab_idx = nil
	self.pre_fix = "src.app.kfgzEntrance.view."

	self.tabView = {}
	self.tabFile = {"TabRuleIntro", "TabPtReward", "TabDivReward"}

	self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
	self.con_kfgz  = wolf.UnitUIMgr:GetUINode(self.ui, "con_kfgz")

	local txt = {"world_kfgz_tab_txt_1", "world_kfgz_tab_txt_2", "world_kfgz_tab_txt_3"}
	local tab, _ = UITab.MakeTabHorDlg(self.panel_tab, 1334, txt)
	self.tab = tab
	self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event)
		self:SwitchTab(event)
	end)

	self.ui:Hide()
end

function KFEntranceView:Start(tab_idx)
	self.tab_idx = tab_idx or KFGZEntranceMgr.TAB_INDEX.Rule

	if KFGZEntranceMgr.KFGZ_INFO.action == "turnEnd" then
		UnLockMgr.AddLockMark(self.tab:GetTabControl(KFGZEntranceMgr.TAB_INDEX.Rule), KFGZEntranceMgr.TAB_INDEX.Rule, UnLockMgr.RT)
		self.tab_idx = KFGZEntranceMgr.TAB_INDEX.Group
	end
	if KFGZEntranceMgr.KFGZ_INFO.seasonOver then
		UnLockMgr.AddLockMark(self.tab:GetTabControl(KFGZEntranceMgr.TAB_INDEX.Group), KFGZEntranceMgr.TAB_INDEX.Group, UnLockMgr.RT)
		self.tab_idx = KFGZEntranceMgr.TAB_INDEX.Rank
	end

	self.tab:InitTab(self.tab_idx)
	self.ui:Show()
	--
	AppUser.AddPush("push@cross", "KFEntranceView", function(pushInfo) self:PushFunc(pushInfo) end)
end

function KFEntranceView:Over()
	self:SetTabViewOver()
	--
	AppUser.RemovePush("push@cross", "KFEntranceView")
end

function KFEntranceView:SwitchTab(event)
    local index = event:GetData_int()
    if (index == KFGZEntranceMgr.TAB_INDEX.Rule and KFGZEntranceMgr.KFGZ_INFO.action == "turnEnd") or
    	(index == KFGZEntranceMgr.TAB_INDEX.Group and KFGZEntranceMgr.KFGZ_INFO.seasonOver) then
		MessageInfo.ShowMsgError("world_kfgz_not_group_info")
		local lastTab = self.tab:GetLastTab()
		self.tab:SetTab(lastTab==-1 and KFGZEntranceMgr.TAB_INDEX.Rank or lastTab)
	else
	    if self.tabView[self.tab_idx+1] then
	    	self.tabView[self.tab_idx+1]:Over()
	    end
	    self.tab_idx = index
	    -- self:SetTabViewOver()
	    self.con_kfgz:SetIndex(self.tab_idx)
	    if not self.tabView[self.tab_idx+1] then
	    	local ui = self.con_kfgz:GetControlByIndex(self.tab_idx)
	    	self.tabView[self.tab_idx+1] = require(self.pre_fix..self.tabFile[self.tab_idx+1]).new(ui)
	    end
	    self.tabView[self.tab_idx+1]:Start()
		-- for i = 1, #self.tabFile do
		-- 	if i == self.tab_idx+1 then
		-- 		if not self.tabView[i] then
	 --    			local tab_panel = self.con_kfgz:GetControlByIndex(self.tab_idx)
		-- 			local tab_view = require(self.pre_fix .. self.tabFile[i]).new(tab_panel)
		-- 			self.tabView[i] = tab_view
		-- 		end
		-- 		self.tabView[i]:Start()
		-- 	else
		-- 		if self.tabView[i] then
		-- 			self.tabView[i]:Over()
		-- 		end
		-- 	end
		-- end
	end
end

function KFEntranceView:SetTabViewOver()
	for _, view in pairs(self.tabView) do
		view:Over()
	end
end

function KFEntranceView:PushFunc(pushInfo)
	print("---------------KFEntranceView:PushFunc----------------")
	print(pushInfo)
	print("---------------KFEntranceView:PushFunc----------------")
	if pushInfo.data.seasonOver then
		UnLockMgr.AddLockMark(self.tab:GetTabControl(KFGZEntranceMgr.TAB_INDEX.Rule), KFGZEntranceMgr.TAB_INDEX.Rule, UnLockMgr.RT)
		UnLockMgr.AddLockMark(self.tab:GetTabControl(KFGZEntranceMgr.TAB_INDEX.Group), KFGZEntranceMgr.TAB_INDEX.Group, UnLockMgr.RT)
	else
		UnLockMgr.RemoveLockMark(self.tab:GetTabControl(KFGZEntranceMgr.TAB_INDEX.Rule), KFGZEntranceMgr.TAB_INDEX.Rule)
		UnLockMgr.RemoveLockMark(self.tab:GetTabControl(KFGZEntranceMgr.TAB_INDEX.Group), KFGZEntranceMgr.TAB_INDEX.Group)
	end
	if pushInfo.data.action == "turnEnd" then
		UnLockMgr.AddLockMark(self.tab:GetTabControl(KFGZEntranceMgr.TAB_INDEX.Rule), KFGZEntranceMgr.TAB_INDEX.Rule, UnLockMgr.RT)
		self.tab:SetTab(KFGZEntranceMgr.TAB_INDEX.Rank)
	elseif pushInfo.data.action == "turnStart" then
		UnLockMgr.RemoveLockMark(self.tab:GetTabControl(KFGZEntranceMgr.TAB_INDEX.Rule), KFGZEntranceMgr.TAB_INDEX.Rule)
	end
end

return KFEntranceView