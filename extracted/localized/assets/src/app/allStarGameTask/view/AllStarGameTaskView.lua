local AllStarGameTaskView = class("AllStarGameTaskView")

function AllStarGameTaskView:ctor(ui)
	self.ui = ui

	self.tab_idx = 0
    self.rpName = {"tbtn_task", "tbtn_edict", "tbtn_rank"}
	self.tab_txt = {"world_ui_renwuxinxi", "world_ui_zhaolingjiangli", "world_ui_paimingjiangli"}
	self._tTabFile	= {"AllStarGameInfoView", "EdictRewardView", "RankRewardView"}
    self._tTabPanel = {}
    self._tTabView  = {}
    --
	self.panel_tab   = wolf.UnitUIMgr:GetUINode(self.ui, "tab")
	self.panel_task  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_task")
    self.panel_edict = wolf.UnitUIMgr:GetUINode(self.ui, "panel_edict")
	self.panel_rank  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rank")
    table.insert(self._tTabPanel, self.panel_task)
    table.insert(self._tTabPanel, self.panel_edict)
    table.insert(self._tTabPanel, self.panel_rank)
    self.panel_task:Hide()
    self.panel_rank:Hide()
    self.panel_edict:Hide()
    --
	self.tab, self.tbtns = UITab.MakeTabVer(self.panel_tab, 236, 680, self.tab_txt)
    self:CreateTabRp()
    --
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt) self:SwitchTab(evt) end)
end

function AllStarGameTaskView:Start(tab_idx)
	self.tab_idx = tab_idx or 0
    self:UpdateTabButtonRed()
	self.tab:InitTab(self.tab_idx)
end

function AllStarGameTaskView:Over()
    self:HideTabView()
	self.ui:Hide()
end

function AllStarGameTaskView:HideTabView()
    for _, view in pairs(self._tTabView) do
        view:Over()
    end
end

function AllStarGameTaskView:SwitchTab(evt)
    local idx = evt:GetData_int() + 1
    self.tab_idx = idx - 1
    self:HideTabView()
    self:UpdateTabView()
end

function AllStarGameTaskView:UpdateTabView()
    local prefix = "src.app.allStarGameTask.view."
    if not self._tTabView[self.tab_idx+1] then
        local view = require(prefix .. self._tTabFile[self.tab_idx+1]).new(self._tTabPanel[self.tab_idx+1])
        self._tTabView[self.tab_idx+1] = view
    end
    self._tTabView[self.tab_idx+1]:Start()
end

function AllStarGameTaskView:UpdateTabButtonRed()
    local datas = WNTaskMgr.GetRedPointDatas() or {}
    local keys = {"task","edict"}
    for i=1, 2 do
        self:SetRpVisibleByIdx(i-1, datas[keys[i]])
    end
end

-- 创建页签红点
function AllStarGameTaskView:CreateTabRp()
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
function AllStarGameTaskView:SetRpVisibleByIdx(tab_idx, visible)
    local tbtn = self.tbtns[tab_idx+1]
    if tbtn then
        local rp = tbtn:GetChildByName(self.rpName[tab_idx+1]):SetVisible(visible)
    end
end

-- 设置页签红点
function AllStarGameTaskView:SetTabRp()
    for i = 0, 2 do
        if AllStarGameTaskMgr.SHOW_TAB.NationTask == i then
        elseif AllStarGameTaskMgr.SHOW_TAB.EdictReward == i then
        elseif AllStarGameTaskMgr.SHOW_TAB.RankReward == i then
        end
        self:SetRpVisibleByIdx(i, visible)
    end
end

-- 提供給外部接口（推送）
function AllStarGameTaskView:UpdateEdictView(data)
    if self.tab_idx == AllStarGameTaskMgr.SHOW_TAB.EdictReward then
        self._tTabView[self.tab_idx+1]:UpdateView(data)
    end
end

return AllStarGameTaskView