local TabPlayerHeroSuit = class("TabPlayerHeroSuit")

function TabPlayerHeroSuit:ctor(ui)
	self.ui = ui

	self.armyCtrl = nil
	self.heroVid = nil
	self.decoIconList = {}

	self.img_hero = wolf.UnitUIMgr:GetUINode(self.ui, "clip/img_hero")
	self.panel_suits = wolf.UnitUIMgr:GetUINode(self.ui, "panel_suits")
	--
	self.ui:Hide()
end

function TabPlayerHeroSuit:Start(armyCtrl, heroVid, champId)
	self.armyCtrl = armyCtrl
	self.heroVid = heroVid
	self.champId = champId

    EventMgr.AddListener(Evt.Evt_Player_Army_Info, self.UpdateUI, self)
	self.armyCtrl:GetPlayerInfo(2, self.heroVid)
end

function TabPlayerHeroSuit:Over()
	for _, decoItem in pairs(self.decoIconList) do
		decoItem:Over()
	end
	self.decoIconList = {}
    EventMgr.RemoveListener(Evt.Evt_Player_Army_Info, self.UpdateUI)
    self.ui:Hide()
end

function TabPlayerHeroSuit:UpdateUI(tabIdx)
	if 2 == tabIdx then
		self.decoList = self.armyCtrl:GetDecoList()
	    self.img_hero:SetImageInfo(HeroConfig.GetName(self.champId, HeroConfig.TARGET.CircleCard))
	    self.img_hero:SetLocalPos(HeroConfig.GetPos(self.champId, HeroConfig.TARGET.CircleCard))
	    --
	    self:UpdateSuits()
	    self.ui:Show()
	end
end

function TabPlayerHeroSuit:UpdateSuits()
    for i = 1, 6 do
        self:UpdateDeco(i)
    end
end

function TabPlayerHeroSuit:UpdateDeco(idx)
	local decoInfo = self.decoList[idx]
	--
    local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_suits, tostring(idx))
    local function ClickFunc()
    	if idx >= 1 and idx <= 3 then
    		TipsMgr.ShowTreasureTip(decoInfo, icon_deco, "left", 0, true, 3)
    	else
    		TipsMgr.ShowTreasureTip(decoInfo, icon_deco, "right", 0, true, 3)
    	end
    end
    if not self.decoIconList[idx] then
        self.decoIconList[idx] = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
    end
    self.decoIconList[idx]:Start(decoInfo, idx, not decoInfo and 1 or 3, nil, ClickFunc)
end

return TabPlayerHeroSuit