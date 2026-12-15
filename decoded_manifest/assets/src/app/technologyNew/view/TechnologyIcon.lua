local TechnologyIcon = class("TechnologyIcon")
TechnologyIcon.smallTechnology = 1
TechnologyIcon.chest = 2
TechnologyIcon.bigTechnology = 3  -- 与功勋宝箱资源一样（加的属性不一样）attr
TechnologyIcon.honorchest = 4	  -- rewards

function TechnologyIcon:ctor()
	self.techIcon = nil
	self.child_info = nil
	self.techId = nil
	self.childId = nil
	self.tech_name = ""
	self.tech_type = TechnologyIcon.smallTechnology  -- 大科技、小科技
	self.isActivity = false						     -- 科技点是否激活
	self.func = nil
	self.index = -1

	self.btn 		 = nil
	self.img_shine   = nil
	self.panel_gears = nil
end

function TechnologyIcon:Start(tech_type)
	self.tech_type = tech_type
	--
	if TechnologyIcon.bigTechnology == self.tech_type or TechnologyIcon.honorchest == self.tech_type then
		self.techIcon = wolf.UnitUIMgr:CreateUITemplate("panel_big_tech")
	elseif TechnologyIcon.smallTechnology == self.tech_type then		
		self.techIcon = wolf.UnitUIMgr:CreateUITemplate("panel_small_tech")
	elseif TechnologyIcon.chest == self.tech_type then
		self.techIcon = wolf.UnitUIMgr:CreateUITemplate("panel_tech_chest")
	end
	--
	self.btn = wolf.UnitUIMgr:GetUINode(self.techIcon, "btn")
	self.lbl_name = wolf.UnitUIMgr:GetUINode(self.btn, "img_name/lbl_name")
	if TechnologyIcon.chest == self.tech_type then
		self.img_chest = wolf.UnitUIMgr:GetUINode(self.btn, "chest")
	else
		self.img_shine   = wolf.UnitUIMgr:GetUINode(self.btn, "img_shine")
		self.img_recv    = wolf.UnitUIMgr:GetUINode(self.btn, "img_recv")
		self.panel_gears = wolf.UnitUIMgr:GetUINode(self.btn, "panel_gears")
	end
end

function TechnologyIcon:Over()
	if self.chest_action then
		wolf.DoActionMgr:GetInstance():RemoveAction(self.chest_action)
		self.chest_action = nil
	end
end

function TechnologyIcon:SetItem(techId, childId, func , pos)
	self.techId, self.childId, self.func = techId, childId, func
	self.index = TechnologyMgr.TechnologyDataCtrl:GetTechChildIndex(self.techId, self.childId)
	self.child_info = TechnologyMgr.TechnologyDataCtrl:GetTechChildInfoByIdx(self.techId, self.index)
	-- self.isActivity = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus_2(self.techId, self.index)
	self.isActivity = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(self.techId, self.index)
	self.tech_type = self.child_info.type
	self.tech_name = self.child_info.name
    self.pos = pos
    --print( self.child_info.name )
	self:SetTechIcon(self.tech_type, self.isActivity)
	self.lbl_name:SetTextStr(self.tech_name)
	self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, self.func)
end

--kzp
function TechnologyIcon:SetTechIcon(tech_type, status)
    if TechnologyIcon.chest == tech_type then   --kzp  TechnologyIcon.chest == 2
		if self.chest_action then
			wolf.DoActionMgr:GetInstance():RemoveAction(self.chest_action)
			self.chest_action = nil
		end
		if status == TechnologyMgr.TechbtnStatus.Active then
			self.img_chest:SetImageInfo("tech_chest2")
		else
			self.img_chest:SetImageInfo("tech_chest1")
			if status == TechnologyMgr.TechbtnStatus.Study then
				if self.pos then
                    self:GetTechIconObj():SetLocalPos( self.pos )
                end
                self.chest_action = UIHelper.FloatUpAndDown(self.techIcon, 10, 1) ----图标上下抖动
			end
		end
	else
		if status == TechnologyMgr.TechbtnStatus.Active then
			self.img_shine:SetVisible(true)
			self.img_recv:SetVisible(false)
			self:PalyAction()
			self.lbl_name:SetTextTemplate("new_common")
			if tech_type == TechnologyMgr.TechType.SmallTech then  --kzp 小科技激活 显示正常颜色（亮）
				--print( "xiao keji -------------------" )
                --self:SetIconState(false)
			else
				self:SetIconState(true)
			end
			self.img_shine:SetUIState(true)
		else
			self.lbl_name:SetTextTemplate("new_common2")
			self.img_recv:SetVisible(false)
			if status == TechnologyMgr.TechbtnStatus.Study then
				if self.child_info.lv > 0 then
					self.img_shine:SetVisible(true)
					self:PalyAction()
				else
					self:BreakAction()
					self:SetTechIconTint()
                    if self.pos then
                        self:GetTechIconObj():SetLocalPos( self.pos )
                    end
				end
				self:SetIconState(true)
			elseif status == TechnologyMgr.TechbtnStatus.Full then  --kzp  小科技等级升满 图片为亮
                --print( "keji man le -------------------------" )
                self:SetIconState(true)
                --self:BreakAction()
            else
				self:BreakAction()
				self.img_shine:SetVisible(false)
				self:SetIconState(false)
                if self.pos then
                    self:GetTechIconObj():SetLocalPos( self.pos )
                end
			end
		end
	end
end

function TechnologyIcon:PalyAction()
	for i = 0, self.panel_gears:GetChildNum()-1 do
		self.panel_gears:GetChildAt(i):PlayUser(UIAct.user_0)
	  	local function ActionOver()
	  	    self.panel_gears:GetChildAt(i):PlayUser(UIAct.user_0)
	  	end
	  	self.panel_gears:GetChildAt(i):AddEventLua(Evt.Evt_Core_UI_Action_Over, ActionOver)
	end
end

function TechnologyIcon:BreakAction()
	for i = 0, self.panel_gears:GetChildNum()-1 do
		self.panel_gears:GetChildAt(i):BreakPlay()
	end
end

function TechnologyIcon:SetIconState(state)
	for i = 0, self.btn:GetChildNum()-1 do
		local child = self.btn:GetChildAt(i)
		if child then
			child:SetUIState(state)
		end
	end
end

-- 已激活科技点状态
function TechnologyIcon:SetTechActivity()
	self.child_info = TechnologyMgr.TechnologyDataCtrl:GetTechChildInfoByIdx(self.techId, self.index)
	self.isActivity = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(self.techId, self.index)
	if self.tech_type ~= TechnologyMgr.TechType.Chest then
		self.img_shine:SetVisible(true)
		self.img_recv:SetVisible(false)
		for i = 0, self.panel_gears:GetChildNum()-1 do
			self:PalyAction(self.panel_gears:GetChildAt(i))
		end
	else
		self.img_chest:SetImageInfo("tech_chest2")
		if self.chest_action then
			wolf.DoActionMgr:GetInstance():RemoveAction(self.chest_action)
			self.chest_action = nil
		end
	end
	self.lbl_name:SetTextTemplate("new_common")
	if self.tech_type == TechnologyMgr.TechType.SmallTech then
        if self.child_info.lv >= self.child_info.maxLv then  --kzp 当前科技等级大于 最大科技等级 原先是设置灰色（暗），现在修改为正常颜色（亮）
			self:SetIconState(true)
			self.img_shine:SetUIState(true)
		else
			self:SetIconState(true)
		end
	else
		self:SetIconState(true)
	end
end

-- 下一个待激活科技点状态
function TechnologyIcon:SetTechIconTint()
	if self.tech_type ~= TechnologyMgr.TechType.Chest then
		UIHelper.RunImageDB(self.img_recv)
	else
		if self.chest_action then
			wolf.DoActionMgr:GetInstance():RemoveAction(self.chest_action)
			self.chest_action = nil
		end
        if self.pos then
            self:GetTechIconObj():SetLocalPos( self.pos )
        end
		self.chest_action = UIHelper.FloatUpAndDown(self.techIcon, 10, 1) --图标上下抖动
	end
	self:SetIconState(true)
end

function TechnologyIcon:GetTechIconObj()
	return self.techIcon
end

function TechnologyIcon:GetTechIconBtnObj()
	return self.btn
end

return TechnologyIcon