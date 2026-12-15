local TabPlayerHeroEquip = class("TabPlayerHeroEquip")

function TabPlayerHeroEquip:ctor(ui)
	self.ui = ui

	self.heroInfo = nil

    self.OFFICIAL_CONFIG = {
        [1] = {1},
        [2] = {2, 3, 4, 5, 6},
        [3] = {7, 8, 9, 10, 11},
        [4] = {12, 13, 14, 15, 16},
        [5] = {17, 18, 19, 20, 21},
        [6] = {22, 23},
    }

	self.img_hero = wolf.UnitUIMgr:GetUINode(self.ui, "img_hero")
	self.img_type = wolf.UnitUIMgr:GetUINode(self.ui, "img_type")
	self.rich_name = wolf.UnitUIMgr:GetUINode(self.ui, "rich_name")
	self.lbl_force = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_force")
	self.panel_equips = wolf.UnitUIMgr:GetUINode(self.ui, "panel_equips")
	self.panel_attrs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
	self.lbl_official = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_official")
    --
	self.heroDatas = Config.GetDataWithId("hero", "champ_id")
	--
	self.ui:Hide()
end

function TabPlayerHeroEquip:Start(armyCtrl, armyTab, heroIdx, panel_gem_info)
	self.armyCtrl = armyCtrl
	self.armyTab = armyTab
	self.heroIdx = heroIdx
	self.panel_gem_info = panel_gem_info
	self.armyInfo = self.armyCtrl:GetArmyInfo()
	self.heroInfo = self.armyCtrl:GetHeroInfo(self.armyTab, self.heroIdx)
	self:UpdateUI()
	--
	self.ui:Show()
end

function TabPlayerHeroEquip:Over()
	self.ui:Hide()
end

function TabPlayerHeroEquip:UpdateUI()
	self.img_type:SetImageInfo(Utils.GetHeroArms(tonumber(self.heroDatas[tostring(self.heroInfo.champId)].role), "icon_bingzhong_"))
	self.lbl_force:SetTextStr(string.format(Utils.GetString("player_info_rank_power_title"), Utils.NumberFormat(self.heroInfo.heroFightPower)))
    local qualLv = "+"..(self.heroInfo.qualLv - 1)
    if self.heroInfo.qualLv < 2 then
        qualLv = ""
    end
    local strLv = " "..string.format(Utils.GetString("hero_avatar_lv"), Utils.GetValueStr(self.heroInfo.heroLv or 1))
    local template = "new_"..Utils.GetColorByAptitude(tonumber(self.heroDatas[tostring(self.heroInfo.champId)].aptitude))
    local htmlStr = Utils.GenerateHtmlStr({self.heroInfo.name..qualLv, template, 24}, {strLv, "new_common2_24", 24})
	self.rich_name:SetTextStr(htmlStr)
	Utils.SetHeroFrameAction(self.img_hero, self.heroInfo.pic)
	self:UpdateEquips()
	self:UpdateAttr()
	--
	local function GetOfficialQuality(official_lv)
		for quality, _tLv in ipairs(self.OFFICIAL_CONFIG) do
			if false ~= table.indexof(_tLv, official_lv) then
				return quality
			end
		end
	end
    local peerageLv = self.heroInfo.peerageLv or 1
    local peerageName = self.heroInfo.peerageName or ""
    self.lbl_official:SetTextStr(string.format(Utils.GetString("hero_upgrade_official_name"), peerageLv, peerageName))
    self.lbl_official:SetTextTemplate("new_"..Utils.GetQuality(GetOfficialQuality(peerageLv) or 1))
end

function TabPlayerHeroEquip:UpdateEquips()
	local equipByPos = {}
	if self.heroInfo.equipObjs then
		for idx, eq in ipairs(self.heroInfo.equipObjs) do
			if eq then
				local p = tonumber(eq.pos) or idx
				equipByPos[p] = eq
			end
		end
	end
	for i = 1, 6 do
		local icon = wolf.UnitUIMgr:GetUINode(self.panel_equips, tostring(i))
		local eqData = equipByPos[i]
		if eqData then
			icon:Show()
			local equipItem = require("src.app.equipment.view.CommonItemWithPlus").new(icon)
			local function SelectFunc()
				if eqData then
					if (i == 5 or i == 6)then
		                local function Recv(evt_data)
		                    local recv_data = Network.RecvEvt(evt_data)
		                    if UserDefine.MsgRecvOK == recv_data.state then
		                        if 5 == i then
		                            TipsMgr.ShowTreasureTip(recv_data.data, icon, "left", 0, true, 1)
		                        else
		                            TipsMgr.ShowTreasureTip(recv_data.data, icon, "right", 0, true, 1)
		                        end
		                    else
		                    end
		                end
		                Network.Send_A("treasure@getCrossTreasureInfo", {vid = eqData.bagVid, uniqueId = self.armyInfo.uniqueId, serverId = self.armyInfo.serverId}, Recv)
		            else
						-- self.infoTab:InitTab(1)

						if eqData.canSetGemstone == 1 then
	    					PageMgr.OpenView("src.app.playerHeroInfo.EquipmentGemInfoView", {self.armyCtrl.extraParam[1], self.heroInfo.heroVid ,i}, {self.panel_gem_info})
						else
				    		MessageInfo.ShowMsgError("gem_info_4")
						end
					end
				end
			end
			eqData.star = 0
			equipItem:Start(UIicon.PlayerInfoEquip(eqData), false, SelectFunc)
			if i >= 1 and i <= 4 then
				local function CreateUserNode(node)
					local lvStr = string.format(Utils.GetString("equipment_refine_lv"), eqData.jlLv or 0)
					if not node then
						node = UIHelper.CreateUIRichText2(120, {lvStr, "new_zhanli2", 24})
						node:GetRichText():SetHorAligment(2)
						node:SetAnchorPoint(cc.p(1, 1))
						node:SetLocalPos(cc.p(120, 120))
					else
						local htmlStr = Utils.GenerateHtmlStr({lvStr, "new_zhanli2", 24})
						node:SetTextStr(htmlStr)
					end
					return node
				end
				equipItem:SetUserNodeOnBtn(CreateUserNode, "EquipmentRefine")
			end
		else
			icon:Hide()
		end
	end
end

function TabPlayerHeroEquip:UpdateAttr()
	for _, name in ipairs({"att", "def", "hp"}) do
		local child = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "icon_"..name)
		local lbl_val = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_"..name)
		lbl_val:SetTextStr(self.heroInfo[name])
		if name == "hp" then
			name = "maxHp"
		end
		Utils.CreateHeroAttrNode(child, name)
	end
end

return TabPlayerHeroEquip