local BookDetailView = class("BookDetailView", require "src.app.common.view.UIDialogNew")

function BookDetailView:ctor(ui)
	self.ui = ui

	self.MAXCNT = 4
	self.curIdx = nil
	self.serverId = nil
	self.serverInfo = nil
	
	self.btn_left = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
	self.btn_book = wolf.UnitUIMgr:GetUINode(self.ui, "btn_book")
	self.panel_info = wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")
	self.lbl_fp = wolf.UnitUIMgr:GetUINode(self.ui, "panel_fp/lbl_fp")
	--
	UIbtn.MakeBtn(self.btn_book, "kfyz_entrance_info_11", function()
		self:BookServer()
	end)
	self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SwitchDir("LEFT")
	end)
	self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SwitchDir("RIGHT")
	end)
	--
    self.super.ctor(self, DialogType.tishi)
end

function BookDetailView:Start(serverId, cnt)
	self.MAXCNT = cnt
	self.serverInfo, self.curIdx = KfyzEntranceMgr.stateCtrl:GetServerInfo(serverId)
	self:UpdateUI()
    self.super.Start(self, self.ui, "kfyz_entrance_info_12")
end

function BookDetailView:Over()
    self.super.Over(self)
end

function BookDetailView:UpdateUI()
	self.serverId = self.serverInfo.serverId
	self.btn_left:SetUIState(self.curIdx > 1)
	self.btn_right:SetUIState(self.curIdx < self.MAXCNT)
	self.lbl_fp:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_9"), self.serverInfo.sumFp))
	for i = 1, 3 do
		local panel_capital = wolf.UnitUIMgr:GetUINode(self.panel_info, tostring(i))
		wolf.UnitUIMgr:GetUINode(panel_capital, "img_benguo"):Hide()
		wolf.UnitUIMgr:GetUINode(panel_capital, "name"):SetTextStr(Utils.GenerateHtmlStr({Utils.GetNationCapital(i), "new_ts1", 24}))
		wolf.UnitUIMgr:GetUINode(self.panel_info, "lbl_fp"..i):SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_10"), self.serverInfo.fpList[i]))
	end
end

function BookDetailView:SwitchDir(dir)
	if "LEFT" == dir then
		if self.curIdx > 1 then
			self.curIdx = self.curIdx - 1
		end
	elseif "RIGHT" == dir then
		if self.curIdx < self.MAXCNT then
			self.curIdx = self.curIdx + 1
		end
	end
	self.serverInfo = KfyzEntranceMgr.stateCtrl:GetServerInfoByIdx(self.curIdx)
	self:UpdateUI()
end

function BookDetailView:BookServer()
	local function Callback()
		KfyzEntranceMgr.SetIntentFlag(true)
		PageMgr.CloseView()
	end
	KfyzEntranceMgr.BookServer(self.serverId, Callback)
end

return BookDetailView