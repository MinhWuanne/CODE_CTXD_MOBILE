local ObtainChairotView = class("ObtainChairotView")

function ObtainChairotView:ctor()
	self.layout 		= nil
	self.root 			= nil
	self.treasure 		= nil
	self.attr 			= nil
	self.img_chairot 	= nil
	self.data 	= nil

	self.layout = Utils.GetUI("Data/Art/Layout/obtain_chairot.layout")
	wolf.UnitUIMgr:GetInstance():ShowUI(self.layout)
	UITitle.SetTitle("ObtainChairotView", "obtain_chairot.layout", 1, "", function()
		-- PageMgr.CloseView()
	end)
	UITitle.HideCoin()
	UITitle.HideTitle()
end

function ObtainChairotView:Start(id,calback)
	self.mask			= wolf.UnitUIMgr:GetUINode(self.layout, "Layout_mask")
	self.root 			= wolf.UnitUIMgr:GetUINode(self.layout, "root")
	self.treasure 		= wolf.UnitUIMgr:GetUINode(self.root, "treasure")
	self.attr 			= wolf.UnitUIMgr:GetUINode(self.root, "attr")
	self.img_chairot 	= wolf.UnitUIMgr:GetUINode(self.root, "panel_chariot_img/img_chairot")
	self.treasure_info 	= wolf.UnitUIMgr:GetUINode(self.attr, "treasure_info")
	self.attr_page		= wolf.UnitUIMgr:GetUINode(self.treasure_info, "page_attr")
	self.name 			= wolf.UnitUIMgr:GetUINode(self.treasure_info, "lbl_name")
	self.btn_quit		= wolf.UnitUIMgr:GetUINode(self.treasure_info, "btn_quit")
	self.eff 			= wolf.UnitUIMgr:GetUINode(self.root, "eff")
	self.calback 		= calback
	self.is_show 		= false
	self.root:Hide()
	self.treasure:Hide()
	self.mask:Hide()
	AudioMgr.PlaySound(AudioMgr.UISound.treasure_obtain)

	wolf.UnitUIMgr:GetUINode(self.root, "attr/treasure_info/btn_quit"):Hide()
	wolf.UnitUIMgr:GetUINode(self.root, "treasure/txt_quit"):Hide()

	local showing = false
	local function ShowOver( )
		self.is_show = true
		showing = false
		-- wolf.UnitUIMgr:GetUINode(self.root, "treasure/txt_quit"):Show()
		MainUI.DelayCal(function ( ... )
            self.mask:Hide()
        end,0.8)
        self.btn_quit:Hide()
	end
	
	local function Quit()
		if not self.is_show and not showing then
			self.mask:Show()
			showing = true
			for i=1,#self.panels do
	    		local panel = self.panels[i]
	    		panel:PlayTransform(ShowOver)
	    	end
			return
		elseif showing then
			return
		end
		PageMgr.CloseView()
	end
	self.btn_quit:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Quit)
	self.panel_idx = 1
	local index = 1
	local function TreasureAppear()		
		-- UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.eff, "l_lightning"))
		-- UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.eff, "r_lightning"))
		-- UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.treasure, "bomb"))
	end
	local function PlayEffect()
		UIHelper.RunImageDB2(wolf.UnitUIMgr:GetUINode(self.eff, "shine_" .. index))
		index = index + 1
	end
	local function ShowCloseBtn()
		wolf.UnitUIMgr:GetUINode(self.root, "attr/treasure_info/btn_quit"):Show()
		wolf.UnitUIMgr:GetUINode(self.root, "treasure/txt_quit"):Show()
	end
	self.recv_func = function ( ... )
		self:Step()
	end
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.data = recv_data.data
            self:Update()
            self.root:Show()
			DoAction.RunAction(self.root, DoActionConfig.obtainTreasrue, {}, {PlayEffect, PlayEffect, PlayRandomEff})
			MainUI.DelayCal(function ( ... )
                    self:Step()
                end,0.8,self.root)
			
		else
			Quit()
        end
	end
    Network.Send_A("chariot@getChariotByItemId", {itemId = id}, Recv)
end

function ObtainChairotView:Over()
	if self.layout then
		self.root:RemoveAllAction()
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
		self.layout = nil
	end
	if self.calback then
		self.calback()
	end
end

function ObtainChairotView:Update()
	self:UpdateAttribute()
	self:UpdateChairot()
end

function ObtainChairotView:UpdateChairot()
	ChariotConfig.UpdateHeroPic(self.img_chairot, self.data.chariotInfo.itemId)
	-- self.img_chairot:SetImageInfo(self.data.chariotInfo.pic)
end

function ObtainChairotView:UpdateAttAptitude(  )
	-- body
end

function ObtainChairotView:UpdateAttribute()
    Utils.UpdateFontColorByQuality(self.name, self.data.chariotInfo.quality, "new_", self.data.chariotInfo.name)
    -- self.icon_treasure:SetImageInfo(self.data.chariotInfo.pic)
    self.attr_page:ClearPage()

    local attr_string = self.data.attribute

    local attributes = self:GetAptitudeDatas()
    local attrs = self:TransformAttrString(attr_string)
    local skill_intro = {{intro = self.data.skillInfo.intro},title = "equip_trigger_skill"}
    self.panels = {}

    local panel = (require "src.app.obtain_chairot.DetailInfoPanel").new(attributes)
    panel:HideBg()
    self.panels[#self.panels + 1] = panel
    panel = panel:GetPanel()
    self.attr_page:AddPage(panel)
    panel:SetLocalAlpha(0)

    local panel = (require "src.app.obtain_chairot.DetailInfoPanel").new(attrs)
    self.panels[#self.panels + 1] = panel
    panel = panel:GetPanel()
    self.attr_page:AddPage(panel)
    panel:SetLocalAlpha(0)

    local panel = (require "src.app.obtain_chairot.DetailInfoPanel").new(skill_intro)
    self.panels[#self.panels + 1] = panel
    panel = panel:GetPanel()
    self.attr_page:AddPage(panel)
    panel:SetLocalAlpha(0)
end

function ObtainChairotView:GetAptitudeDatas( )
	local datas = {}
	local info = self.data.chariotInfo

	local data = {}
	data.name = "san_slg_attribute_att"
    data.value = info.attAptitude
    data.color = info.attColor
    data.mask = true
    data.pic = "common_icon_att"
    datas[#datas + 1] = data

    local data = {}
	data.name = "san_slg_attribute_def"
    data.value = info.defAptitude
    data.color = info.defColor
    data.mask = true
    data.pic = "common_icon_def"
    datas[#datas + 1] = data

    local data = {}
	data.name = "san_slg_attribute_maxHp"
    data.value = info.hpAptitude
    data.color = info.hpColor
    data.mask = true
    data.pic = "common_icon_maxHp"
    datas[#datas + 1] = data
    datas.title = "soldier_aptitude"
	return datas
end


function ObtainChairotView:TransformAttrString( string )
	local datas = {}
	local attrs = {current = {att = 0,def = 0,maxHp = 0}}
    local infos = string.split(string,";") or {}
    --common_icon_att
    --san_slg_attribute
    for i=1,#infos do
    	local data = {}
        if infos[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(infos[i])
        if attribute_def.attribute_type == "hp" then
        	attribute_def.attribute_type = "maxHp"
        end
        data.name = "san_slg_attribute_"..attribute_def.attribute_type
        data.value = attribute_def:GetValueString(true)
        data.sub_c = 3
        data.pic = "common_icon_"..attribute_def.attribute_type
        datas[#datas + 1] = data
    end
    datas.title = "equip_base_attr"
    return datas
end

function ObtainChairotView:Step( )
	if self.panel_idx > 3 then
		wolf.UnitUIMgr:GetUINode(self.root, "attr/treasure_info/btn_quit"):Show()
		return
	end
	local panel = self.panels[self.panel_idx]
	panel = panel:GetPanel()
	MainUI.Fade(panel,1,0.5,function ( ... )
        self.recv_func()
    end)
	self.panel_idx = self.panel_idx + 1
end

return ObtainChairotView