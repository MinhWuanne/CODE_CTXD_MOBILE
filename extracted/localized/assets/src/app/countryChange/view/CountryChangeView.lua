local CountryChangeView = class("CountryChangeView")

function CountryChangeView:ctor()
    self.force_list = {}
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/country_select.layout", true)

    self.ui_country = wolf.UnitUIMgr:GetUINode(self.layout, "layout_country/root")
    self.ui_select  = wolf.UnitUIMgr:GetUINode(self.layout, "layout_select/root")
    self.ui_name    = wolf.UnitUIMgr:GetUINode(self.layout, "layout_name/root")
    self.panel_btns = wolf.UnitUIMgr:GetUINode(self.ui_country, "panel_btns")

end

function CountryChangeView:Start()
    self.ui_country:Show()
    self:ShowNation()
end

function CountryChangeView:Over()
    self.ui_country:Hide()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/country_select.layout")
end

function CountryChangeView:ShowNation()
    local nationName = {"wei", "shu", "wu", "sui"}
    for i = 1, 4 do
        local btn = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_" .. nationName[i])
        if i == 4 then
            btn:Hide()
            return
        end

        local img_full = wolf.UnitUIMgr:GetUINode(btn, "img_full")
        local icon = wolf.UnitUIMgr:GetUINode(btn, "icon")

        local canChoose = true
        if i == PlayerData.force then
            canChoose = false

            local label = wolf.UnitUIMgr:GetUINode(img_full, "label")
            label:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("country_change_current"))
            label:Show()
            icon:SetUIState(false)
        end

        img_full:SetVisible(not canChoose)
        icon:SetUIState(canChoose)
        local function SelectNation()
            if canChoose then
                PageMgr.OpenView("src.app.countryChange.view.CountryChangeConfirmView", Common.Pack(i), Common.Pack(self.ui_select))
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectNation)
    end
end

function CountryChangeView:SetCountryVisible(visible)
    self.ui_country:SetVisible(visible)
end

return CountryChangeView
