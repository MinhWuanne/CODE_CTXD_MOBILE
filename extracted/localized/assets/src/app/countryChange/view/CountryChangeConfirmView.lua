local CountryChangeConfirmView = class("CountryChangeConfirmView")

function CountryChangeConfirmView:ctor(ui)
	self.ui = ui

	self.forceId = nil

    self.con_select   = wolf.UnitUIMgr:GetUINode(self.ui, "con_select")
    self.panel_nation = wolf.UnitUIMgr:GetUINode(self.ui, "panel_nation")
    self.nation_mask  = wolf.UnitUIMgr:GetUINode(self.ui, "nation_mask")
    --
    for i = 1, 3 do
    	wolf.UnitUIMgr:GetUINode(self.panel_nation, "img_"..Utils.GetForceName(i)):Hide()
    end
    CountryChangeMgr.view:SetCountryVisible(false)
    self.ui:Hide()
end

function CountryChangeConfirmView:Start(forceId)
	self.forceId = forceId
	--
    self.con_select:SetIndex(forceId-1)
    wolf.UnitUIMgr:GetUINode(self.panel_nation, "img_"..Utils.GetForceName(self.forceId)):Show()
    local btn_confirm = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(forceId-1), "panel_nation/btn_confirm")
    local btn_cancel = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(forceId-1), "panel_nation/btn_cancel")
    local img_hero = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(forceId-1), "img_hero")
    local _tConfig = {
        {
            champid = 52,
            flipX = false,
            off = cc.p(890, 68)
        },
        {
            champid = 47,
            flipX = false,
            off = cc.p(800, 18)
        },
        {
            champid = 57,
            flipX = true,
            off = cc.p(70, 28)
        }
    }
    UICreature.Set("CountryChangeConfirmView", img_hero, false, _tConfig[forceId].champid, HeroConfig.TARGET.Creature, _tConfig[forceId].flipX, _tConfig[forceId].off, false)

    UIbtn.MakeBtn(btn_confirm, "san_slg_common_ok", function ()
        CountryChangeMgr.SetRoleForceId(self.forceId)
    end)
    UIbtn.MakeBtn(btn_cancel, "san_slg_common_back", function()
    	PageMgr.CloseStackView("CountryChangeConfirmView")
    end)
    --
    self.ui:Show()
end

function CountryChangeConfirmView:Over()
    CountryChangeMgr.isSelView = false
    CountryChangeMgr.view:SetCountryVisible(true)
	self.ui:Hide()
end

return CountryChangeConfirmView