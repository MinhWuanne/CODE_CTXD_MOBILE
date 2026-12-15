--規格:
--1个Hero+3*5骑兵+4*2的步兵			
--1个状态:Idel
SArmyModel = class("SArmyModel")

SArmyView = class("SArmyView")
function SArmyView:ctor(data)
	self.node = display.newNode()
    self.node:NotReleaseByParent()
	self.unitlist = {}

    self.ivbg = display.newScale9()
    self.ivbg:SetFileInfo("Data/Art/UI_new/ui_city.plist")
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetContentSize(cc.p(120,25))
    self.ivbg:SetAnchorPoint(cc.p(0.5,0.5))

    self.name = display.newText()
    self.name:SetAnchorPoint(cc.p(0.5,0))

    local attr = self.name:GetTextData()
    attr:SetFontTemplate("new_talk2")
    attr:SetText(Utils.GetString(data.name))
    attr:SetFontSize(22)
    self.name:SetText(attr)
    self.ivbg:AddChild(self.name)

	local function GetFormation(unittype,rtt)
		local formation = table.deepCopy(ShowCfg.GetArmyFormation(unittype))
		local rotation = math.rad(rtt)
		local mat_rotation = {math.cos(rotation), -math.sin(rotation), math.sin(rotation), math.cos(rotation)}

		local scaleX = 0.7
		local scaleY = 0.5
		local mat_scale = {scaleX, 0, 0, scaleY}
		for m = 1, #formation do
			local x = (mat_rotation[1] * formation[m].x + mat_rotation[2] * formation[m].y)
			local y = (mat_rotation[3] * formation[m].x + mat_rotation[4] * formation[m].y)
			formation[m].x = x
			formation[m].y = y

			x = (mat_scale[1] * formation[m].x + mat_scale[2] * formation[m].y)
			y = (mat_scale[3] * formation[m].x + mat_scale[4] * formation[m].y)
			formation[m].x = x
			formation[m].y = y
		end
		return formation
	end

	local fm = GetFormation(data.tp,data.rad)
    local hero = SUnitModel.new(data.pic1,data.dir)
    hero:SetPostion(fm[1])
    hero:SetParent(self.node)
    hero:Play()
    table.insert(self.unitlist,hero)
    
	for m = 2, #fm do
		local unit = nil
		if m <= 15 then
			unit = SUnitModel.new(data.pic2,data.dir)
		else
			unit = SUnitModel.new(data.pic3,data.dir)
		end
		unit:SetPostion(fm[m])
		unit:SetParent(self.node)
		unit:Play()
		table.insert(self.unitlist,unit)
    end

    UIHelper.SortChildrenByY(self.node)
	SMapMgr.mapview1.rdview:AddChildAt(self.node,1)

	self.ivbg:SetLocalPos(data.npos)
	self.node:AddChild(self.ivbg)
end


function SArmyView:DoMoveAction(time,pos)
    local action = wolf.DoSequence:Create(wolf.DoDelayTime:Create(0.5), wolf.DoMoveBy:Create(time, pos))
    action:AddEventLua(Evt.Evt_Core_DoAction_Over, function() 
        self:Free()
    end)
    self.node:RunAction(action)
end

function SArmyView:Free()
    if self.unitlist then
    	local cnt = table.GetN(self.unitlist)
    	for i=cnt,1,-1 do
    		self.unitlist[i]:Free()
    	end
    	self.unitlist = {}
    end

    if self.node then
    	self.node:LeaveParent()
        self.node:UnActive()
    	self.node = nil
    end
end


function SArmyView:SetPostion(pos)
	self.node:SetLocalPos(pos)
end

function SArmyModel:ctor(data)
	self.data 	  = data
	self.view     = SArmyView.new(data)
end

function SArmyModel:SetPostion(pos)
	if self.view then
		self.view:SetPostion(pos)
	end
end

function SArmyModel:DoMoveAction(time,pos,index)
	if self.view then
		self.view:DoMoveAction(time,pos)
	end
	if index == 2 then
		self:PlayShow()
	end
end

function SArmyModel:PlayShow()
     local effect = display.newDragonBones()
    effect:SetFileInfo("Data/Art/DragonBones/shan_xian/shan_xian.xml")
    effect:SetResData("export/shan_xian/shan_xian")
    local function Over(evt_data)
        effect:Stop()
        effect:LeaveParent()
        effect:UnActive()
        effect = nil
    end
    effect:SetLocalPos(cc.p(15,90))
    effect:AddEventLua(Evt.Evt_Core_DB_COMPLETE, Over)
    effect:Play()
    self.view.node:AddChild(effect)
end

function SArmyModel:PlayDismiss()
    local effect = display.newAction()
    effect:SetFileInfo("Data/Art/Action/capital/effect.action")
    effect:SetAction("Action_upgraded")
    effect:Play()
    effect:SetLocalPos(cc.p(0,140))
    effect:AddEventLua(Evt.Evt_Core_Action_Over, function ()
        effect:Stop()
        effect:LeaveParent()
        effect:UnActive()
        effect = nil
    end)
    SMapMgr.mapview1.rtview:AddChild(effect)
end

function SArmyModel:Free()
    if self.view ~= nil then
        self.view:Free()
    end
end