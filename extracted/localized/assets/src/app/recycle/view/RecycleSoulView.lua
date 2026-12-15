local RecycleSoulView = class("RecycleSoulView", require "src.app.common.view.UIDialogNew")

function RecycleSoulView:ctor(ui)
	self.ui = ui

	self.TYPE = {PIECE = 1, SOLDIER = 2}

	self.sel_idx  = nil
    self._tSelVid = {
						[1] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 碎片
						[2] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 武将
					}
    self.callback   = nil
    self.selectCnt 	= 0
    self.tab_idx    = 0

    self.ui_piece   = nil
    self.ui_soldier = nil

	self.panel_tab 	 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
	self.panel_piece = wolf.UnitUIMgr:GetUINode(self.ui, "panel_piece")
	self.panel_hero  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero")
	self.btn_confirm = wolf.UnitUIMgr:GetUINode(self.ui, "btn_confirm")

	self.tab = UITab.MakeTabVerDlg(self.panel_tab, 192, 506, {"recycle_soul_select_chip", "recycle_soul_select_soldier"})
	self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event)
		self:SwitchTab(event)
	end)

	UIbtn.MakeBtn(self.btn_confirm, "san_slg_common_ok", function()
		PageMgr.CloseView()
		if self.callback then
			self.callback(self._tSelVid)
		end
	end)

	self.super.ctor(self, DialogType.tishi)

	self.panel_piece:Hide()
	self.panel_hero:Hide()
	self.ui:Hide()
end

function RecycleSoulView:Start(sel_index, _tSelVid, tab_idx, callback)
    self.sel_idx   = sel_index
    self.tab_idx   = tab_idx or 0
    self.callback  = callback
    self._tSelVid  = clone(_tSelVid)
    --
    self.selectCnt = self:GetSelectCnt()
    --
    self.super.Start(self, self.ui, "recycle_soul_select_chip", nil, nil, nil, function()
        self._tSel_vids = self._tOrignSel
    end)

    self.tab:InitTab(self.tab_idx)
end

function RecycleSoulView:Over()
	if self.ui_piece then
		self.ui_piece:Over()
		self.ui_piece = nil
	end
	if self.ui_soldier then
		self.ui_soldier:Over()
		self.ui_soldier = nil
	end
	if self.ui then
		self.ui:Hide()
		self.ui = nil
	end
	--
    self.super.Over(self)
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Soul_List, self.soulID)
end

-- 获得当前选择碎片或者武将的数量
function RecycleSoulView:GetSelectCnt()
    local selectCnt = 0
    for _, _tVid in ipairs(self._tSelVid) do
        for _, v in ipairs(_tVid) do
            if -1 ~= v then
                selectCnt = selectCnt + 1
            end
        end
    end
    return selectCnt
end

function RecycleSoulView:GetSoulInfo(idx, callback)
    local function RefreshUI(cnt)
        if nil == cnt then
            -- print("--- server error ---")
        else
        	if cnt == 0 then
	        	local tips = ""
	        	if idx == 1 then
	        		tips = "recycle_soul_resolve_none_chip"
	        	else
	        		tips = "recycle_soul_resolve_none_soldier"
	        	end
	            MessageInfo.ShowMsgError(tips)
        	end
        	if callback then
        		callback()
        	end
        end
    end
    self.soulID = DoEvent.RequestEvent(Evt.Evt_Recycle_Soul_List, RefreshUI, idx)
end

function RecycleSoulView:SwitchTab(event)
    local index = event:GetData_int() + 1
	self:GetSoulInfo(index, function()
		if index == self.TYPE.PIECE then
			if self.ui_soldier then
				self.ui_soldier:Over()
			end
			if not self.ui_piece then
				self.ui_piece = require("src.app.recycle.view.RecycleSelectPiece").new(self.panel_piece)
			end
			self.ui_piece:Start(self.sel_idx, self._tSelVid, function(_tVids) self:GetSelectVids(_tVids) end)
		elseif index == self.TYPE.SOLDIER then
			if self.ui_piece then
				self.ui_piece:Over()
			end
			if not self.ui_soldier then
				self.ui_soldier = require("src.app.recycle.view.RecycleSelectSoldier").new(self.panel_hero)
			end
			self.ui_soldier:Start(self.sel_idx, self._tSelVid, function(_tVids) self:GetSelectVids(_tVids) end)
		end
	end)
end

function RecycleSoulView:GetSelectVids(_tVids)
	self._tSelVid = _tVids
end

return RecycleSoulView