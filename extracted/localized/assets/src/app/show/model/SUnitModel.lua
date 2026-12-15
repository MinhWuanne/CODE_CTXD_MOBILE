--单个兵单元:包含英雄和小兵
SUnitModel = class("SUnitModel")

SUnitView = class("SUnitView")

function SUnitView:ctor()
	self.unit = display.newAction()
	self.unit:NotReleaseByParent()
	self.unit:SetAnchorPoint(cc.p(0.5, 0.5))
end

function SUnitView:Play(data)
    local function GetUnitAction(dir)
        local sc = 0.7
        if data.pic == "qingqibing" then
            sc = 0.6
        end
          --东北
        if dir == 1 then
            self.unit:SetLocalScale(cc.p(sc,sc))
            return "run_1"
        end
        --西北
        if dir == 3 then
            self.unit:SetLocalScale(cc.p(-sc,sc))
            return "run_1"
        end
        --西南
        if dir == 5 then
            self.unit:SetLocalScale(cc.p(sc,sc))
            return "run_5"
        end
        --西北
        if dir == 7 then
            self.unit:SetLocalScale(cc.p(-sc,sc))
            return "run_5"
        end    
    end

    self.unit:SetFileInfo(WResMgr.GetHeroActionFile(data.pic))
    self.unit:SetAction(GetUnitAction(data.dir))
    self.unit:Play()
end

function SUnitView:SetLocalPos(pos)
	self.unit:SetLocalPos(pos)
end


function SUnitView:AddChild(node)
    self.unit:AddChild(node)
end

function SUnitView:DoMoveAction(time,pos)
    local action = wolf.DoSequence:Create(wolf.DoDelayTime:Create(0.5), wolf.DoMoveBy:Create(time, pos))
    action:AddEventLua(Evt.Evt_Core_DoAction_Over, function() 
        self:Free()
    end)
    self.unit:RunAction(action)
end

function SUnitView:SetParent(parent)
    if parent then
        parent:AddChild(self.unit)
    end
end

function SUnitView:Free()
    if self.unit then
        self.unit:Stop()
        self.unit:LeaveParent()
        self.unit:UnActive()
        self.unit = nil
    end
end

function SUnitModel:ctor(pic,dir)
	self.view 		= SUnitView.new()
	self.data 		= {}
	self.data.pic 	= pic
	self.data.dir 	= dir
end

function SUnitModel:Free()
    if self.view then
        self.view:Free()
    end
end

function SUnitModel:SetPostion(pos)
	if self.view then
		self.view:SetLocalPos(pos)
	end
end

function SUnitModel:SetParent(parent)
    if self.view then
        self.view:SetParent(parent)
    end
end

function SUnitModel:Play()
	if self.view then
		self.view:Play(self.data)
	end
end

function SUnitModel:DoMoveAction(time,pos)
    if self.view then
        self.view:DoMoveAction(time,pos)
    end
end

function SUnitModel:AddChild(node)
    if self.view then
        self.view:AddChild(node)
    end
end



