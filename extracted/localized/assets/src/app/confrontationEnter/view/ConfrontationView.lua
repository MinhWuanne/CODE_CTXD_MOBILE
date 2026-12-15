local ConfrontationView =  class("ConfrontationView", require "src.app.common.view.UIDialogNew")

function ConfrontationView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/confrontation.layout")
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_tab = wolf.UnitUIMgr:GetUINode(layout, "panel_tab")
    local tab_txt = {"cross_nation_confrontation_engage","cross_nation_confrontation_info","cross_nation_confrontation_battle","cross_nation_confrontation_rank"}
    self.tab  = UITab.MakeTabHorDlg(panel_tab, 1300, tab_txt)
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
            local idx = event:GetData_int()
            self:SwitchView(idx)
    end)
    self.con = wolf.UnitUIMgr:GetUINode(layout, "con")
    self.con:Hide()
    self.tab_idx = -1
end

function ConfrontationView:InitTab( idx )
    self.tab:InitTab(idx - 1)
end

function ConfrontationView:Start( idx )
    self.con:Show()
end

function ConfrontationView:Over( )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end


function ConfrontationView:SwitchView( idx )
    if self.tab_idx == idx then
        return
    end
    self.con:SetIndex(idx)
    self.tab_idx = idx
    ConfrontationEnterMgr.LoadConfrontationInfo( idx + 1 )
end

function ConfrontationView:GetPanel( idx )
    if not idx then
        return self.con:GetCurControl()
    end
    return self.con:GetControlByIndex(idx)
end

return ConfrontationView