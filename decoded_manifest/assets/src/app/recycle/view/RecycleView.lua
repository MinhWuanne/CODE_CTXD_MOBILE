local RecycleView = class("RecycleView")

function RecycleView:ctor(ui)
	self.ui = ui

	self.tab_idx = -1
	self.tTabView = {}

	self.panel_tab 		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
	self.panel_recycle 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_recycle")
	
	self.tTabFile = {
		"TabRecycleSolider",
		"TabRecycleSoul",
		"TabRecycleItem",
		"TabRecycleAwakeChip",
		"TabRecycleTreasure",
		"TabRecycleTreasureChip",
		"TabRecycleTreasureClear",
		"TabRecycleEquip",
		"TabRecycleChariot",
		"TabRecycleChariotChip",
		"TabRecycleHeroStar",
		"TabRecycleReinSolider",
		"TabRecycleDecoChip",
		"TabRecycleDecoReborn",
	}
	local _tUnLock = {
		-1, 			-- 武将重生
		-1,				-- 将魂分解
		-1,				-- 道具分解
		-1,				-- 觉醒分解
		-1,				-- 宝物重生
		-1,				-- 宝物分解
		-1,				-- 宝物洗练
		-1,				-- 装备分解
		UnLock.ZCYC,	-- 战车重生
		UnLock.ZCYC,	-- 战车分解
		UnLock.JXL,		-- 将星分解
		-1,				-- 武将轮回
		UnLock.TZYC,	-- 命格分解
		UnLock.TZYC,	-- 命格重生
	}
    local _tTabText = {
	    "recycle_soldier",
	    "recycle_soldier_soul",
	    "recycle_item_chip",
	    "recycle_awake_chip",
	    "recycle_treasure",
	    "recycle_treasure_chip",
	    "recycle_treasure_clear",
	    "recycle_equip",
	    "recycle_chariot",
	    "recycle_chariot_chip",
	    "recycle_jiangling",
	    "recycle_soldier_rein",
	    "recycle_deco_chip",
	    "recycle_deco_reborn",
	}
	--
	local CONST_RM_TAB = {
		["HEROSTAR"] = "JXL",
		["DecoChip"] = "MINGGE",
		["Deco"] 	 = "MINGGE",
	}
	local rmTab = {}
	for key, value in pairs(CONST_RM_TAB) do
		if not VersionMgr.IsEnable(VersionMgr.FuncEnum[value]) and RecycleMgr.SHOW_TAB[key] ~= nil then
			table.insert(rmTab, {key, RecycleMgr.SHOW_TAB[key]})
			RecycleMgr.SHOW_TAB[key] = nil
		end
	end
	table.sort(rmTab, function(a, b)
		return a[2] < b[2]
	end)
	-- for k, _tTab in ipairs(rmTab) do
	for i = #rmTab, 1, -1 do
		local _tTab = rmTab[i]
		local tabval = RecycleMgr.SHOW_TAB[_tTab[1]]
		for key, val in pairs(RecycleMgr.SHOW_TAB) do
			if tabval and tabval < val then
				RecycleMgr.SHOW_TAB[key] = RecycleMgr.SHOW_TAB[key] - 1
			end
		end
		-- self.tTabFile[_tTab[2]+1] = nil
		-- _tUnLock[_tTab[2]+1] = nil
		-- _tTabText[_tTab[2]+1] = nil
		table.remove(self.tTabFile, _tTab[2]+1)
		table.remove(_tUnLock, _tTab[2]+1)
		table.remove(_tTabText, _tTab[2]+1)
	end
	--
    self.tab, self.tbtns = UITab.MakeTabVer(self.panel_tab, 292, 678, _tTabText)
    UnLockMgr.AddTabEventLua(self.tab, _tUnLock, function(event)
        self:SwitchTab(event)
    end, UnLockMgr.RT)

	self.ui:Hide()
end

function RecycleView:Start(tab_idx)
	self.tab_idx = tab_idx or RecycleMgr.SHOW_TAB.SOLIDER

	self.tab:InitTab(self.tab_idx)
	self.ui:Show()
end

function RecycleView:Over()
	self:SetViewOver()
	self.tTabView = {}
	self.ui:Hide()
end

function RecycleView:SwitchTab(event)
    local index = event:GetData_int()
    self.tab_idx = index
    --
    self:SetViewOver()
    local prePath = "src.app.recycle.view."
    for i, file in ipairs(self.tTabFile) do
    	if self.tab_idx+1 == i then
		    if not self.tTabView[i] then
		    	self.tTabView[i] = require(prePath..file).new(self.panel_recycle,self.ui)
		    end
		    self.tTabView[i]:Start()
		end
	end
end

function RecycleView:SetViewOver()
	for _, view in pairs(self.tTabView) do
		view:Over()
	end
end

function RecycleView:RecycleCallFunc()
	if self.tTabView[self.tab_idx+1] then
		self.tTabView[self.tab_idx+1]:SetUI(false)
	end
end

return RecycleView