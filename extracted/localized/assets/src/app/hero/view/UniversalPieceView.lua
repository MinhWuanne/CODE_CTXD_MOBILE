local UniversalPieceView = class("UniversalPieceView", require "src.app.common.view.UIDialogNew")

function UniversalPieceView:ctor(ui)
	self.ui = ui

	self.useNum = 1
	self.maxNum = 0
	self.totalUseNum = 0

	self.rich_intro = wolf.UnitUIMgr:GetUINode(self.ui, "rich_intro")
	self.icon_universal = wolf.UnitUIMgr:GetUINode(self.ui, "icon_universal")
	self.icon_hero = wolf.UnitUIMgr:GetUINode(self.ui, "icon_hero")
	self.rich_num = wolf.UnitUIMgr:GetUINode(self.ui, "rich_num")

	self.btn_add = wolf.UnitUIMgr:GetUINode(self.ui, "btn_add")
	self.btn_plus = wolf.UnitUIMgr:GetUINode(self.ui, "btn_plus")
	self.btn_more = wolf.UnitUIMgr:GetUINode(self.ui, "btn_more")

	self.btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if self.useNum < self.maxNum then
			self.useNum = self.useNum + 1
			self.rich_num:SetTextStr(Utils.GenerateHtmlStr({self.useNum..'/'..self.maxNum, "new_common", 24}))
		else
			MessageInfo.ShowMsgError("hero_universal_piece_convert_err_info_1")
		end
	end)
	self.btn_plus:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if self.useNum > 1 then
			self.useNum = self.useNum - 1
			self.rich_num:SetTextStr(Utils.GenerateHtmlStr({self.useNum..'/'..self.maxNum, "new_common", 24}))
		else
			MessageInfo.ShowMsgError("hero_universal_piece_convert_err_info_2")
		end
	end)
	self.btn_more:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if self.maxNum > 0 then
			if self.maxNum > self.useNum then
				if self.maxNum - self.useNum >= 10 then
					if self.useNum%10 ~= 0 then
						self.useNum = 10 - self.useNum%10 + self.useNum
					else
						self.useNum = self.useNum + 10
					end
				else
					self.useNum = self.maxNum
				end
			else
				self.useNum = self.maxNum
			end
			self.rich_num:SetTextStr(Utils.GenerateHtmlStr({self.useNum..'/'..self.maxNum, "new_common", 24}))
		else
			MessageInfo.ShowMsgError("hero_universal_piece_convert_err_info_1")
		end
	end)

	self.super.ctor(self, DialogType.tishi)
end

function UniversalPieceView:Start(heroVid, callback)
	self.heroVid = heroVid
	self.callback = callback

	self.upgrade_quality_data = HeroMgr.heroQualityCtrl:GetHeroQualityData(self.heroVid)
	self.universalChip = HeroMgr.heroQualityCtrl:GetUniversalPiece(self.upgrade_quality_data.generalChip.itemId)
	self.maxNum = self.universalChip.num

	self:UpdateUI()

    self.super.Start(self, self.ui, "hero_universal_piece_convert_tips")
    self.super.SetBtn(self, "hero_universal_piece_convert_confirm", function()
    	self:ConfirmConvert()
    end)
end

function UniversalPieceView:Over()
	if self.callback then
		self.callback(self.totalUseNum)
	end
    self.super.Over(self)
end

function UniversalPieceView:UpdateUI()
	if self.maxNum == 0 then
		self.rich_num:SetTextStr(Utils.GenerateHtmlStr({self.useNum..'/', "new_common", 24}, {self.maxNum, "new_red", 24}))
	else
		self.rich_num:SetTextStr(Utils.GenerateHtmlStr({self.useNum..'/'..self.maxNum, "new_common", 24}))
	end
	local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.heroVid)
	local template1 = "new_" .. Utils.GetQuality(self.universalChip.quality) .. "2"
	local template2 = "new_" .. Utils.GetQuality(heroDef.aptitude) .. "2"
	local colorChip = Utils.GetString("hero_quality_aptitude_" .. Utils.GetQuality(self.universalChip.quality))
	local colorHero = Utils.GetString("hero_quality_aptitude_" .. Utils.GetColorByAptitude(heroDef.aptitude))
	self.rich_intro:SetTextStr(string.format(Utils.GetString("hero_universal_piece_convert_title"), template1, colorChip, template2, colorHero))
	UIicon.SetItem(self.icon_universal, UIicon.SuitExpDecoData(self.universalChip))

	local chipData = nil
	for i,v in ipairs(self.upgrade_quality_data.upgrade_material) do
		if SanItemType.TYPE_CHIP == v.type then
            chipData = v
            break
        end
	end
	UIicon.SetItem(self.icon_hero, UIicon.SuitExpDecoData(chipData))
end

function UniversalPieceView:ConfirmConvert()
	if self.useNum > self.maxNum then
		MessageInfo.ShowMsgError("hero_universal_piece_convert_err_info_1")
	else
		local function Recv(evt_data)
			local recv_data = Network.RecvEvt(evt_data)
			if UserDefine.MsgRecvOK == recv_data.state then
				self.totalUseNum = self.totalUseNum + self.useNum
				HeroMgr.heroQualityCtrl:SetUniversalPiece(self.universalChip.itemId, self.useNum)
				HeroMgr.heroQualityCtrl:SetHeroPieceNum(self.heroVid, recv_data.data.transResult.num)
				self.maxNum = self.maxNum - self.useNum
				self.useNum = 1
				--
				-- self:UpdateUI()
				PageMgr.CloseView()
			end
		end
		Network.Send_A("hero@transHeroChips", {heroVid = self.heroVid, chipNum = self.useNum}, Recv)
	end
end

return UniversalPieceView