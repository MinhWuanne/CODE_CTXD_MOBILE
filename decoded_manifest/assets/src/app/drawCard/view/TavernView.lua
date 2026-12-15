local TavernView = class("TavernView", require "src.app.common.view.UIDialogNew")

function TavernView:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.ui = wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_tavern/Panel_tavern")
    self.ui:Hide()

    self.tabNation = wolf.UnitUIMgr:GetUINode(self.ui, "tab_nation")
    self.tabNation:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event) self:_SwitchNation(event:GetData_int() + 1) end)

    self.boxHeros = wolf.UnitUIMgr:GetUINode(self.ui, "Box_heros")
    self.boxHeros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:_SetHeroItem(event) end)
end

function TavernView:Start()
    self.super.Start(self, self.ui)
    self:SetTitle("draw_card_tavern_tavern")

    self.nation = nil
    self.heros = {}

    self:_ResetUI()
end

function TavernView:Over()
    self:ReturnUserNode()
    self.super.Over(self)
end

function TavernView:_ResetUI()
    self.boxHeros:SetItemNum(0)
    self.tabNation:InitTab(0)
end

function TavernView:_UpdateUI()
    self.boxHeros:SetItemNum(#self.heros[self.nation])
end

function TavernView:_SwitchNation(nation)
    if nation ~= self.nation then
        self.nation = nation

        DoEvent.RequestEvent(Evt.Evt_Draw_Card_Tavern_Get_Info, function(heros)
            if  nation == self.nation then
                self.heros[self.nation] = heros
                self:_UpdateUI()
            end
        end, {["nation"] = self.nation})
    end
end

function TavernView:_SetHeroItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()
    local data = self.heros[self.nation][index + 1]

    UIicon.SetItem(ui, UIicon.TavernHeroData(self.heros[self.nation][index + 1]), function()
        local chipDef = nil
        if not data.hasHero then
            chipDef = {cur = data.chipNum ,max = data.chipMax}
        end
        
        DrawCardMgr.layout:Hide()
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(self.heros[self.nation][index + 1].champ_id, function()
            DrawCardMgr.layout:Show()
        end, nil,nil,nil,chipDef))
    end)
end

return TavernView