local TechnologyActiveView = class("TechnologyActiveView", require "src.app.common.view.UIDialogNew")

function TechnologyActiveView:ctor(ui)
	self.ui = ui
	self.techId, self.childId = nil, nil
	self.child_info = nil

	self.con_condition	 = wolf.UnitUIMgr:GetUINode(self.ui, "root/con_condition")
	self.tech_show_icon  = wolf.UnitUIMgr:GetUINode(self.ui, "root/tech_show_icon")
	self.panel_attr 	 = wolf.UnitUIMgr:GetUINode(self.ui, "root/panel_attr")

    self.super.ctor(self, DialogType.tishi)
end

function TechnologyActiveView:Start(techId, childId, status)
	self.techId, self.childId = techId, childId
	self.child_info = TechnologyMgr.TechnologyDataCtrl:GetTechChildInfoById(techId, childId)
    
    self.super.Start(self, self.ui, self.child_info.name)
	self:UpdateAttr()
	self:UpdateViewByStatus(status)
end

function TechnologyActiveView:Over()
	if self.ui then
		self:ReturnUserNode()
		local attr_objs = {}
		for i = 0, 2 do
			self.panel_attr:GetChildAt(i):SetTextStr(Utils.GenerateHtmlStr({"", "new_common", 30}))
			self.panel_attr:GetChildAt(i):SetLocalPos(cc.p(0, i*48))
		end
	    self.super.Over(self)
	    self.ui = nil
	else
		print("-- TechnologyActiveView:Over --")
	end
end

function TechnologyActiveView:UpdateAttr()
	-- local attr_objs = {}
	-- for i, attr in ipairs(self.child_info.currattrs) do
	-- 	if i > 3 then break end
	-- 	local attr_name = string.format(Utils.GetString("tech_tech_attr_promote"), self.child_info.intro .. attr:GetNameString())
	-- 	local attr_val  = attr:GetValueString(true)
	-- 	local html_str = Utils.GenerateHtmlStr({attr_name, "new_common", 30}, {" " .. attr_val, "new_ts2", 30})
	-- 	self.panel_attr:GetChildByName("attr_" .. i):SetTextStr(html_str)
	-- 	table.insert(attr_objs, self.panel_attr:GetChildByName("attr_" .. #self.child_info.currattrs-i+1))
	-- end
	-- UIHelper.InitItemsCenterV(attr_objs, 139, 0, 0)
	self.panel_attr:GetChildByName("attr_2"):SetTextStr(Utils.GenerateHtmlStr({self.child_info.intro, "new_common", 30}))
end

function TechnologyActiveView:ShowOver()
	GuideMgr.CheckShow()
end

function TechnologyActiveView:UpdateViewByStatus(status)
	local btn = self:GetConfirmBtn()
	self.tech_show_icon:UIActive()
	UIbtn.ActiveBtn(btn)
	self.con_condition:SetIndex(status)
	if TechnologyMgr.TechbtnStatus.Locked == status then
		local cdt_str = TechnologyMgr.TechnologyDataCtrl:GetTechChildActiveCdt(self.techId, self.childId)
    	self.con_condition:GetControlByIndex(0):SetTextStr(Utils.GenerateHtmlStr({cdt_str, "new_ts4", 24}))
		self.tech_show_icon:UIForbid()
		--
		if self.child_info.isDungeons then
	    	self:SetBtn("item_access_jump", function()
	    		PageMgr.CloseView()
	    		JumpMgr.Jump(self.child_info.access)
	    	end)
		else
	    	self:SetBtn("tech_research", function() end)
	    	UIbtn.ForbidBtn(btn)
		end
	elseif TechnologyMgr.TechbtnStatus.Study == status then
    	local tech_num = wolf.UnitUIMgr:GetUINode(self.con_condition:GetControlByIndex(1), "tech_num")
    	tech_num:SetTextStr(self.child_info.cost.num)
    	local has_num = TechnologyMgr.TechnologyDataCtrl:GetTechPoint()
    	if self.child_info.cost.num > has_num then
    		tech_num:SetTextTemplate("new_ts4")
    		self.super.SetBtn(self, "tech_show_get_tech_num", function()
                PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.tech_point, nil, self.child_info.cost.num), nil, true)
    		end)
    	elseif not self.child_info.buildingPass then
    		PageMgr.EnterScene("CapitalScene")
    	else
    		tech_num:SetTextTemplate("new_common_24")
    		self.super.SetBtn(self, "tech_research", function()
    			TechnologyMgr.Upgrade(self.techId, self.child_info, false, true)
    		end)
    	end
	elseif TechnologyMgr.TechbtnStatus.Active == status then
		self:SetBtn("tech_show_tech_close", function()
			PageMgr.CloseView()
		end)
	end
end

return TechnologyActiveView