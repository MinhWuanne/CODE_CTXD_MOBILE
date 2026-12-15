local KfyzResultView = class("KfyzResultView")

function KfyzResultView:ctor(ui)
	self.ui = ui

	self.tab_idx = 0
    self.rpName = {"tbtn_task", "tbtn_edict", "tbtn_rank"}
	self.tab_txt = {"world_ui_renwuxinxi", "world_ui_zhaolingjiangli", "world_ui_paimingjiangli"}
	self._tTabFile	= {"TabKfyzTask", "TabKfyzEdict", "TabKfyzRank"}
	self._tTabLayout = {"kfyz_task", "nt_edict", "nt_rank"}
    self._tTabPanel = {}
    self._tTabView  = {}
    --
	self.panel_tab   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    --
	self.tab, self.tbtns = UITab.MakeTabVer(self.panel_tab, 236, 680, self.tab_txt)
    self:CreateTabRp()
    --
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt) self:SwitchTab(evt) end)
end

function KfyzResultView:Start(tab_idx)
	self.tab_idx = tab_idx or 0
    self:UpdateTabButtonRed()
	self.tab:InitTab(self.tab_idx)
    --
    self.ui:Show()
end

function KfyzResultView:Over()
    self:HideTabView()
	self.ui:Hide()
	for _, layout in ipairs(self._tTabLayout) do
		wolf.UnitUIMgr:GetInstance():RemoveUI(string.format("Data/Art/Layout/%s.layout", layout))
	end
	self._tTabLayout = {}
end

function KfyzResultView:HideTabView()
    for _, view in pairs(self._tTabView) do
        view:Over()
    end
end

function KfyzResultView:SwitchTab(evt)
    local idx = evt:GetData_int() + 1
    self.tab_idx = idx - 1
    self:HideTabView()
    self:UpdateTabView()
end

function KfyzResultView:UpdateTabView()
    local prefix = "src.app.kfyzTask.view."
    if not self._tTabView[self.tab_idx+1] then
		local tab_panel = self:GetTabLayout(self.tab_idx)
        local view = require(prefix .. self._tTabFile[self.tab_idx+1]).new(tab_panel)
        self._tTabView[self.tab_idx+1] = view
    end
    self._tTabView[self.tab_idx+1]:Start()
end

function KfyzResultView:GetTabLayout(tab_idx)
	local str_format = "Data/Art/Layout/%s.layout"
	local layout = wolf.UnitUIMgr:GetInstance():GetUI(string.format(str_format, self._tTabLayout[tab_idx+1]))
	return wolf.UnitUIMgr:GetUINode(layout, "layout/root")
end

function KfyzResultView:UpdateTabButtonRed()
    local datas = WNTaskMgr.GetRedPointDatas() or {}
    local keys = {"task","edict"}
    for i=1, 2 do
        self:SetRpVisibleByIdx(i-1, datas[keys[i]])
    end
end

-- 创建页签红点
function KfyzResultView:CreateTabRp()
    for k, tbtn in ipairs(self.tbtns) do
        local rp = display.newFrame()
        rp:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
        rp:SetAnchorPoint(cc.p(0.5, 0.5))
        rp:SetFrame("common_ts_1")
        tbtn:AddChild(rp)
        rp:SetLocalPos(cc.p(15, tbtn:GetSize().y-15))
        rp:SetNodeName(self.rpName[k])
        rp:Hide()
    end
end

-- 设置红的显示
function KfyzResultView:SetRpVisibleByIdx(tab_idx, visible)
    local tbtn = self.tbtns[tab_idx+1]
    if tbtn then
        local rp = tbtn:GetChildByName(self.rpName[tab_idx+1]):SetVisible(visible)
    end
end

-- 设置页签红点
function KfyzResultView:SetTabRp()
    for i = 0, 2 do
        if KfgzTaskMgr.SHOW_TAB.NationTask == i then
        elseif KfgzTaskMgr.SHOW_TAB.EdictReward == i then
        elseif KfgzTaskMgr.SHOW_TAB.RankReward == i then
        end
        self:SetRpVisibleByIdx(i, visible)
    end
end

-- 提供給外部接口（推送）
function KfyzResultView:UpdateEdictView(data)
    if self.tab_idx == KfgzTaskMgr.SHOW_TAB.EdictReward then
        self._tTabView[self.tab_idx+1]:UpdateView(data)
    end
end

return KfyzResultView