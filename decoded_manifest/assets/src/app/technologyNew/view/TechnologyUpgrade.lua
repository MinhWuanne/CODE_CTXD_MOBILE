local TechnologyUpgrade = class("TechnologyUpgrade", require "src.app.common.view.UIDialogNew")

function TechnologyUpgrade:ctor(ui)
	self.ui = ui
	self.techType, self.techId, self.childId = nil, nil, nil
	self.child_info = nil

	self.con_condition	 = wolf.UnitUIMgr:GetUINode(self.ui, "root/con_condition")
	self.tech_show_icon  = wolf.UnitUIMgr:GetUINode(self.ui, "root/tech_show_icon")
	self.panel_attr 	 = wolf.UnitUIMgr:GetUINode(self.ui, "root/panel_attr")
	self.panel_attr_aft  = wolf.UnitUIMgr:GetUINode(self.ui, "root/panel_attr_aft")

    self.super.ctor(self, DialogType.tishi)
end

function TechnologyUpgrade:Start(techType, techId, childId, status)
	self.techType, self.techId, self.childId = techType, techId, childId
	local child_info = TechnologyMgr.TechnologyDataCtrl:GetTechChildInfoById(techId, childId)
    self.super.Start(self, self.ui, child_info.name)
    self:UpdateUI()
	self.ui:Show()
end

function TechnologyUpgrade:Over()
	if self.ui then
		self:ReturnUserNode()
		local attr_objs = {}
		for i = 0, 3 do
			self.panel_attr:GetChildAt(i):SetTextStr(Utils.GenerateHtmlStr({"", "new_common", 30}))
			self.panel_attr:GetChildAt(i):SetLocalPos(cc.p(0, i*48))
		end
	    self.super.Over(self)
	    self.ui = nil
	else
		print("-- TechnologyUpgrade:Over --")
	end
end

function TechnologyUpgrade:UpdateUI()
	self.child_info = TechnologyMgr.TechnologyDataCtrl:GetTechChildInfoById(self.techId, self.childId)
	local idx = TechnologyMgr.TechnologyDataCtrl:GetTechChildIndex(self.techId, self.childId)
	local status = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(self.techId, idx)
	self:UpdateAttr()
	self:UpdateViewByStatus(status)
end

function TechnologyUpgrade:UpdateAttr()
	local attr_objs = {}
	local rich_lv = wolf.UnitUIMgr:GetUINode(self.panel_attr, "rich_lv")
	local str = Utils.GetString("tech_show_tech_lv") .. self.child_info.lv .. '/' .. self.child_info.maxLv
	rich_lv:SetTextStr(Utils.GenerateHtmlStr({str, "new_common", 30}))
	table.insert(attr_objs, rich_lv)
	local max_len = 0
	for i, attr in ipairs(self.child_info.currattrs) do
		if i > 3 then break end
		local attr_name = string.format(Utils.GetString("tech_tech_attr_promote"), self.child_info.intro .. Utils.GetString(attr:GetNameString()))
		local attr_val  = attr:GetValueString(true)
		local html_str = Utils.GenerateHtmlStr({attr_name, "new_common", 30}, {" " .. attr_val, "new_ts2", 30})
		local rich_attr = self.panel_attr:GetChildByName("attr_" .. i)
		rich_attr:SetTextStr(html_str)
		if max_len < rich_attr:GetRichText():GetContentSize().x then
			max_len = rich_attr:GetRichText():GetContentSize().x
		end
		table.insert(attr_objs, self.panel_attr:GetChildByName("attr_" .. i))
	end
	attr_objs = Utils.ReverseTable(attr_objs)
	UIHelper.InitItemsCenterV(attr_objs, 194, 0, 0)

	for i = 1, 3 do
		local attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_aft, "attr_" .. i)
		local lbl_attr_aft = wolf.UnitUIMgr:GetUINode(attr, "lbl_attr")
		attr:SetVisible(i<=(#self.child_info.nextattrs))
		if i <= #self.child_info.nextattrs then
			lbl_attr_aft:SetTextStr(self.child_info.nextattrs[i]:GetValueString(true))
			attr:SetLocalPos(self.panel_attr:GetChildByName("attr_" .. i):GetLocalPos())
		end
	end
	self.panel_attr_aft:SetLocalPos(cc.p(470+max_len+20, 79))
end

function TechnologyUpgrade:ShowOver()
	GuideMgr.CheckShow()
end

function TechnologyUpgrade:UpdateViewByStatus(status)
	local btn = self:GetConfirmBtn()
	self.tech_show_icon:UIActive()
	self.con_condition:SetIndex(status)
	UIbtn.ActiveBtn(btn)
	if TechnologyMgr.TechbtnStatus.Locked == status then
		local cdt_str = TechnologyMgr.TechnologyDataCtrl:GetTechChildActiveCdt(self.techId, self.childId)
    	self.con_condition:GetControlByIndex(0):SetTextStr(Utils.GenerateHtmlStr({cdt_str, "new_ts4", 24}))
		self.tech_show_icon:UIForbid()
		-- 判断是否副本未开启的原因
		if TechnologyMgr.TechType.SmallTech == self.techType then
			if self.child_info.isDungeons then
		    	self:SetBtn("item_access_jump", function()
		    		PageMgr.CloseView()
		    		JumpMgr.Jump(self.child_info.access)
		    	end)
			else
		    	self:SetBtn("tech_upgrade", function() end)
		    	UIbtn.ForbidBtn(btn)
			end
		else
    		self.super.SetBtn(self, "tech_research", function() end)
		    UIbtn.ForbidBtn(btn)
		end
	elseif TechnologyMgr.TechbtnStatus.Study == status then
    	local tech_num = wolf.UnitUIMgr:GetUINode(self.con_condition:GetControlByIndex(1), "tech_num")
    	tech_num:SetTextStr(self.child_info.cost.num)
    	local has_num = TechnologyMgr.TechnologyDataCtrl:GetTechPoint()
    	if self.child_info.cost.num > has_num then
    		tech_num:SetTextTemplate("new_ts4")
    		self:SetBtn("tech_show_get_tech_num", function()
                PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.tech_point, nil, self.child_info.cost.num), nil, true)
    		end)
    	elseif not self.child_info.buildingPass then
    		PageMgr.EnterScene("CapitalScene")
    	else
    		if TechnologyMgr.TechType.SmallTech == self.techType then
	    		tech_num:SetTextTemplate("new_common_24")
	    		self:SetBtn("tech_upgrade", function()
	    			TechnologyMgr.Upgrade(self.techId, self.child_info, false, false, function()
	    				self:UpdateUI()
	    				GuideMgr.CheckShow()
	    			end)
	    		end)
	    	else
	    		self.super.SetBtn(self, "tech_research", function()
	    			TechnologyMgr.Upgrade(self.techId, self.child_info, false, true)
	    		end)
	    	end
    	end
	elseif TechnologyMgr.TechbtnStatus.Active == status then
		self:SetBtn("tech_show_tech_close", function()
			PageMgr.CloseView()
		end)
	end
end

return TechnologyUpgrade