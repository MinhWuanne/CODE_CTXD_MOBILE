local CountrySelectView = class("CountrySelectView")

function CountrySelectView:ctor()
    self.force_list = {}
    self.cur_forceId = 4
    self.playerId = 0
    self.storyover = false
    --
    self.userNameView = nil

    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/country_select.layout", true)

    self.ui_country = wolf.UnitUIMgr:GetUINode(self.layout, "layout_country/root")
    self.ui_select  = wolf.UnitUIMgr:GetUINode(self.layout, "layout_select/root")
    self.ui_name    = wolf.UnitUIMgr:GetUINode(self.layout, "layout_name/root")
    self.panel_btns = wolf.UnitUIMgr:GetUINode(self.ui_country, "panel_btns")
    
    self.ui_country:Hide()
end

function CountrySelectView:Start()
    self:UpdateNationStatus()
    self.ui_country:Show()
end

function CountrySelectView:Over()
    if self.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end
    if self.userNameView then
        self.userNameView:Over()
        self.userNameView = nil
    end
    self.ui_country:Hide()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/country_select.layout")
end

function CountrySelectView:UpdateNationStatus()
    self.force_list = CountrySelectMgr.force_list

    for _, fd in ipairs(self.force_list) do
        local canChoose = fd.canChoose
        local forceId = fd.forceId
        local nation = Utils.GetNationType(forceId)
        local btn = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_" .. nation)
        local pos = btn:GetLocalPos()
        wolf.UnitUIMgr:GetUINode(btn, "img_full"):SetVisible(not canChoose)
        wolf.UnitUIMgr:GetUINode(btn, "icon"):SetUIState(canChoose)
        local function SelectNation()
            if not canChoose then
                MessageInfo.ShowMsgError("country_select_full")
            else
                self:SelectNation(forceId, false)
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectNation)
    end

    local randomReward = CountrySelectMgr.random_reward
    local randomForce = CountrySelectMgr.random_force
    local btn_sui = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_sui")
    local lbl_reward = wolf.UnitUIMgr:GetUINode(btn_sui, "bg/lbl_num")
    lbl_reward:SetTextStr(randomReward[1].num)
    local function SelectRandom()
        self:SelectNation(randomForce, true)
    end
    btn_sui:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectRandom)
end

function CountrySelectView:SelectNation(forceId, isRandom)
    PageMgr.OpenView("src.app.countrySelect.view.CountryConfirmView", Common.Pack(forceId, isRandom), Common.Pack(self.ui_select))
end

function CountrySelectView:SetCountryVisible(visible)
    self.ui_country:SetVisible(visible)
end

return CountrySelectView
