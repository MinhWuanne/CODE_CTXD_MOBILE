WHszcModel = class("WHszcModel")

WHszcModel.MOVE = "run"
WHszcModel.IDLE = "idle"

WHszcData = class("WHszcData")
function WHszcData:ctor(data)
	self.id 		= data.id     
	self.type   	= data.type   
	self.force  	= data.force  
	self.pic   		= data.pic    
	self.name   	= data.name   
	self.areaId     = data.areaId 
             
	self.state      = WTag.UNIT_IDLE
	self.dir        = 5
	self.time       = 0
	self.delta      = 0
end

function WHszcModel:ctor(data,ismenu)
	self.data 		= WHszcData.new(data)
	self.view 	  	= nil

	self.inscreen 	= false
	self.ismenu   	= ismenu or false
	self.timer    	= 0
	self.pos      	= nil
	self.isred    	= false       

	if ismenu then
		self.view = WHszcView.new()
		self.view:UpdateData(self.data)
	end
end

function WHszcModel:Free()
	if self.view then
		WPoolMgr.ReturnHszc(self.view) 
		self.view = nil
	end
end

function WHszcModel:PushHszcData(data)
	self.data.id 				 = data.id           
	self.data.type 				 = data.type         
	self.data.force 			 = data.force        
	self.data.state              = data.state        
	self.data.pic                = data.pic 	     
	
	if data.state == WTag.UNIT_MOVE then
		self.data.way            = WHszcModel.MOVE
		print("WAY2:service "..self.data.way)
		self.data.areaId         = data.fromAreaId
		self.data.fcity          = data.fromAreaId
		self.data.tcity          = data.toAreaId
		self.data.lmilsec        = data.leftMilsec	or 0
		self.data.tmilsec        = data.totalMilsec	or 0
		self.data.road           = WRoadMgr.GetRoad(self.fcity, self.tcity)  
		self.data.time           = self.data.tmilsec/100
		self.data.timeper        = self.data.time/(#self.data.road-1)
		self.data.delta          = 0

		self:SetHszcState(self.data.dir, WHszcModel.MOVE)
	else
		self.data.way            = WHszcModel.IDLE    
	    print("WAY1:service"..self.data.way)
		self.data.areaId         = data.areaId
	    self.data.fcity          = 0                  
		self.data.tcity          = 0                 
		self.data.lmilsec        = 0                  
		self.data.tmilsec        = 0                 
		self.data.road           = {}                
		self.data.time           = 0
		self.data.timeper        = 0
		self.data.delta          = 0

		self:SetHszcState(self.data.dir, WHszcModel.IDLE)
	end
end

function WHszcModel:SetMoveData(data)
	self.data.way               = WHszcModel.MOVE
	self.data.areaId            = data.fromAreaId
    self.data.fcity      		= data.fromAreaId
    self.data.tcity      		= data.toAreaId
    self.data.road       		= WRoadMgr.GetRoad(self.data.fcity, self.data.tcity)
    self.data.time       		= data.totalMilsec/1000
    self.data.timeper    		= self.data.time/(#self.data.road-1)
    self.data.delta      		= 0
    self.data.timer      		= 0
end

function WHszcModel:UpdatePos(pos,update)
	if self.ismenu then return end
	local pos  = pos or self:GetLocalPos()
	local rect = {x = pos.x-50, y = pos.y-80, width = 100, height = 160}

	self.pos = pos
    self.inscreen = WViewMgr.IsRectInScreen(rect)
    if self.inscreen then
        if not self.view then
    		self.view = WPoolMgr.BorrowHszc(WViewMgr.ArmyNd)
        	self.view:UpdateData(self.data)
        	self.view:UpdatePos(self.pos)
        else
        	if self.view and update then
	        	self.view:UpdatePos(self.pos)
	    	end
        end
    else
        self:Free()
    end
end

function WHszcModel:SetHeroLight(isred)
	if self.isred ~= isred then
		self.isred = isred
		if self.view then
			self.view:SetHeroLight(isred)
		end
	end
end

function WHszcModel:SetHszcPos(pos)
	self.view:UpdatePos(pos)
end

function WHszcModel:SetVisible(state)
	if self.view then
		self.view:SetVisible(state)
	end
end

function WHszcModel:SetParent(parent)
	if not self.view then return end
	return self.view:SetParent(parent)
end

function WHszcModel:GetLocalPos()
	local cityId = -1
	if self:IsMoving() == true then
		cityId = self.data.fcity
	else
		cityId = self.data.areaId
	end
	return WRoadMgr.GetCityPos(cityId)
end

function WHszcModel:SetHszcState(dir, state)
	self.data.way = state
	self.data.dir = dir
	print("WAY:   ++++++++++++++++")
	if self.view then
		self.view:SetHeroAction(self.data.dir, state)
	end
end

function WHszcModel:SetHszcIdle(areaId)
	if self.view then
		self.view:UpdatePos(WRoadMgr.GetCityPos(areaId))
	end
    self.data.time     = 0
    self.data.timeper  = 0
    self.data.dir      = 5
end

function WHszcModel:IsMoving()
	return self.data.state == WTag.UNIT_MOVE
end

function WHszcModel:UpdateTime(tp,time)
	if self.view then
		self.view:UpdateTime(tp,time)
	end
end

function WHszcModel:GetLocalRect()
	local pos = WViewMgr.GetNodePos(self.pos)
	return cc.rect(pos.x-30,pos.y-30,60,60)
end

function WHszcModel:SetIdelMsg(type)
	if self.view then
		self.view:SetIdelMsg(type)
	end
end
