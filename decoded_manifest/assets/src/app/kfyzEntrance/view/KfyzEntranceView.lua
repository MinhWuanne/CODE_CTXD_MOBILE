local KfyzEntranceView = class("KfyzEntranceView")

function KfyzEntranceView:ctor(ui)
	self.ui = ui
	--
	self.currStage = nil -- 当前阶段
	self._tTabFile = {"TabBookView", "TabFightView"}
	self._tTabView = {}
	--
	self.panel_tab  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
	self.con_stage  = wolf.UnitUIMgr:GetUINode(self.ui, "con_stage")
	self.tab 		= wolf.UnitUIMgr:GetUINode(self.panel_tab, "tab")
	self.stage_time = wolf.UnitUIMgr:GetUINode(self.panel_tab, "stage_time")
	self.btn_rule   = wolf.UnitUIMgr:GetUINode(self.panel_tab, "btn_rule")
	--
	self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local first, second = UIHelper.GetRule("kfyz_entrance_rule_", 12)
		PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
	end)
	self.tab:SetTouchable(false)
	for i = 0, self.tab:GetChildNum()-1 do
		self.tab:GetChildAt(i):SetTouchable(false)
	end
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt)
    	self:SwitchTab(evt)
    end)
    --
    self.ui:Hide()
end

function KfyzEntranceView:Start()
	self:RequestInfo()
	--
	AppUser.AddPush("yz@push@gwState", "KfyzEntranceView", function(pushInfo)
		self:PushFunc(pushInfo)
	end)
end

function KfyzEntranceView:Over()
	DoEvent.RemoveEvent(Evt.Evt_Kfyz_State_Info, self.requestId)
	--
	AppUser.RemovePush("yz@push@gwState", "KfyzEntranceView")
end

function KfyzEntranceView:Intent()
	if KfyzEntranceMgr.needIntent then
		self:RequestInfo()
		KfyzEntranceMgr.SetIntentFlag(false)
	end
end

function KfyzEntranceView:RequestInfo()
    local function RefreshUI(stateInfo)
    	if not stateInfo then
            print("--- server error ---")
        else
        	self.stateInfo = stateInfo
        	self.currStage = self.stateInfo.yzState-1
        	self:UpdateStageTime()
        	self.tab:InitTab(self.stateInfo.yzState-1)
			--
			self.ui:Show()
        end
    end
    self.requestId = DoEvent.RequestEvent(Evt.Evt_Kfyz_State_Info, RefreshUI)
end

function KfyzEntranceView:SwitchTab(evt)
    local idx = evt:GetData_int()
    local con_idx = 0
    if 0 == idx or 1 == idx then
    	con_idx = 0
    elseif 2 == idx or 3 == idx then
    	con_idx = 1
    end
	self.con_stage:SetIndex(con_idx)
	--
    local prefix = "src.app.kfyzEntrance.view."
    for i, file in ipairs(self._tTabFile) do
    	if i == con_idx + 1 then
		    if not self._tTabView[i] then
				local tab_panel = self.con_stage:GetControlByIndex(con_idx)
		        local view = require(prefix .. file).new(tab_panel)
		        self._tTabView[i] = view
		    end
		    self._tTabView[i]:Start()
		else
			if self._tTabView[i] then
				self._tTabView[i]:Over()
			end
		end
	end
    self.currStage = idx
end

function KfyzEntranceView:UpdateStageTime()
	local time = {
		self.stateInfo.turn.subscribeDate1,
		self.stateInfo.turn.subscribeDate2,
		self.stateInfo.turn.subscribeEnd,
		self.stateInfo.turn.taskStart,
		self.stateInfo.turn.taskEnd,
	}
	for i = 1, 5 do
		local lbl_time = wolf.UnitUIMgr:GetUINode(self.stage_time, "time"..i)
		lbl_time:SetTextStr(os.date("%m-%d %H:%M", Utils.TimeToGMT(time[i]/1000)))
	end
end

function KfyzEntranceView:PushFunc(pushInfo)
	if pushInfo.data.yzObject.yzState >=1 and pushInfo.data.yzObject.yzState < 5 then
		self:RequestInfo()
	end
end

return KfyzEntranceView