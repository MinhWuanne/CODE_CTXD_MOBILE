local HeroOfficialUpgradView = class("HeroOfficialUpgradView")

function HeroOfficialUpgradView:ctor(ui)
	self.ui = ui
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.speed = 30  -- 每帧（0.03秒）移动像素

	self.panel_bg 	  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_bg")
	self.lbl_close 	  = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_close")
	self.panel_attrs  = wolf.UnitUIMgr:GetUINode(self.panel_bg, "clip/panel_attrs")
	self.lbl_official = wolf.UnitUIMgr:GetUINode(self.panel_bg, "clip/lbl_official")
	self.rich_tips 	  = wolf.UnitUIMgr:GetUINode(self.panel_bg, "clip/rich_tips")
	self.clip 		  = wolf.UnitUIMgr:GetUINode(self.panel_bg, "clip")
	self.reel_left    = wolf.UnitUIMgr:GetUINode(self.panel_bg, "reel_left")
	self.reel_right   = wolf.UnitUIMgr:GetUINode(self.panel_bg, "reel_right")

	self.modal, self.btn = Utils.AddModal(self.ui, 200)
	self.btn:Hide()
	self.lbl_close:Hide()
	self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)
end

function HeroOfficialUpgradView:Start(hero_vid)
	self.hero_vid = hero_vid
	local officialDef = HeroMgr.heroOfficialCtrl:GetOfficialDefByVid(self.hero_vid)
	local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
	local color = Utils.GetColorByAptitude(tonumber(Config.tHERO_ID[tostring(heroDef.hero_id)].aptitude))
	local html_str = Utils.GenerateOtherHtmlStr(string.format(Utils.GetString("hero_upgrade_official_tips_2"), heroDef.name),
						{temp = "new_xuanshang", size = 35},
						{temp = "new_"..color, size = 35},
						{temp = "new_xuanshang", size = 35})
	self.rich_tips:SetTextStr(html_str)
	self.lbl_official:SetTextStr(officialDef.currGuanzhi.peerageName)
	self.lbl_official:SetTextTemplate(HeroMgr.heroOfficialCtrl:GetCurrColorOfficial(self.hero_vid))
	
	self:UpdateAttrs()
	self.clip:Hide()
	self.ui:Show()
	self:RunSuccessAction()
end

function HeroOfficialUpgradView:Over()
	if self.modal then
		Utils.RemoveModal(self.modal)
		self.modal = nil
	end
	if self.timer then				
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
	end
	TipsMgr.SetTipsShowStatus(true)
	self.ui:Hide()
end

function HeroOfficialUpgradView:UpdateAttrs()
	self.panel_attrs:ClearChild()
	local _tAttrs = Utils.ReverseTable(clone(HeroMgr.heroOfficialCtrl:GetCurrAttrs(self.hero_vid)))
	local cnt = #_tAttrs
	for i, attr in ipairs(_tAttrs) do
		local attr_node = wolf.UnitUIMgr:CreateUITemplate("official_achive_attr", true)
		local lbl_attr  = wolf.UnitUIMgr:GetUINode(attr_node, "lbl_attr")
		local img_line  = wolf.UnitUIMgr:GetUINode(attr_node, "img_line")
		--
		local h = attr_node:GetSize().y
		img_line:SetVisible(i~=1)
		lbl_attr:SetTextStr(attr:GetNameString() .. attr:GetValueString())
		lbl_attr:SetTextTemplate(HeroMgr.heroOfficialCtrl:GetCurrColorOfficial(self.hero_vid))
		attr_node:SetLocalPos(cc.p(0, (3-cnt)/cnt*h*i+h*(i-1)))
		self.panel_attrs:AddChild(attr_node)
	end
end

function HeroOfficialUpgradView:RunSuccessAction()
	self.panel_bg:Hide()
	self.panel_bg:PlayShow()
	-- init
	UIHelper.SetUISize(self.clip, 0)
	self.clip:SetLocalPos(cc.p(390, 0))
	self.reel_left:SetLocalPos(cc.p(343, -42))
	self.reel_right:SetLocalPos(cc.p(343, -42))
	self.clip:Hide()
	self.lbl_close:Hide()

	local width = 0
	local speed = self.speed
	local function OnTimer()
		if width >= 769 then
			if self.timer then
		        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
		        self.timer = nil
		        self.btn:Show()
		        self.lbl_close:Show()
		        return
			end
		end
		width = width + speed
		if width > 769 then
			speed = speed - (width - 769)
			width = 769
		end
		UIHelper.SetUISize(self.clip, width)
		self.clip:SetLocalDeltaPos(cc.p(-speed/2, 0))
		self.reel_left:SetLocalDeltaPos(cc.p(-speed/2, 0))
		self.reel_right:SetLocalDeltaPos(cc.p(speed/2, 0))
	end
	local function OnShowOver()
		self.clip:Show()
		self.timer = wolf.TimerMgr:GetInstance():CreateTimer(OnTimer, 0.03, false)
		OnTimer()
	end
	self.panel_bg:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
end

return HeroOfficialUpgradView