--世界npc部队
WNpcMgr = WNpcMgr or {}
WNpcMgr.__name = "WNpcMgr"

WNpcMgr.Time = 4000 --部队移动时间 毫秒

--小红点
WNPC = class("WNPC")
function WNPC:ctor(id,force)
	self.id    =  id
	self.delta =  0
	self.timer =  0
	self.next  =  math.random(5, 20)
	self.hide  =  false

	self.fmct  =  205
	self.toct  =  238
	self.random=  math.random(6, 10)
	self.roads =  {}
	self.force =  force

	self.data = {
		data = {
			id 					= id,
            fromAreaId 			= 0,
            toAreaId   			= WCityMgr.GetRandCity(self.force),

            leftMilsec  		= WNpcMgr.Time,
            totalMilsec     	= WNpcMgr.Time,

            currPos 			= 100,
            mainGeneralId 		= 74,
            force 				= self.force,
            way 				= WTag.WAY_IDLE,
            playerName 			= CfgMgr.GetRandPlayName(),
            mainGeneralPic 		= CfgMgr.GetRandHeroName(),
            
            state 				= 12,
            type 				= 102,
            
            mainGeneralName 	= "",
            mainGeneralTroopId  = 201,  
        }
	}
end

function WNPC:Update(delta)
	self.delta = self.delta + delta
	if self.hide then
		self.timer = self.timer + delta
	end

	if self.delta >= 4 then
		local isdrive = self:DriveNextCity()
		if isdrive and self.hide == false then
			WArmyMgr.UpdateArmysState(self.data)
		else
			-- print("死亡".."-"..self.data.data.playerName.."-"..self.timer.."--"..self.next)
			self.hide = true
			if self.timer >= self.next then
				self.data.data.force            = self.force
				self.data.data.toAreaId 		= WCityMgr.GetRandCity(self.force)
				self.data.data.playerName 		= CfgMgr.GetRandPlayName()
				self.data.data.mainGeneralPic 	= CfgMgr.GetRandHeroName()
				-- print("出兵"..self.timer.."--"..self.data.data.playerName)

				self.timer = 0
				self.hide  = false 

				self:UpdateTime()
			end
		end
		self.delta = 0
	end
end

function WNPC:UpdateTime()
	self.next  =  math.random(5, 20)
end

function WNPC:DriveNextCity()
	local function GetNextCity()
		local arealist = WCityMgr.GetAreaRoundAreas(self.data.data.fromAreaId)
		for k,cityId in pairs(arealist) do
			local wcity = WCityMgr.GetCityById(cityId)
			if wcity then
				if wcity.data.owner == self.force and WCityMgr.GetInPeaceState(cityId) and not self.roads[cityId] then
					return cityId
				end
			end
		end
		return nil
	end

	self.data.data.fromAreaId = self.data.data.toAreaId
	local cityId = GetNextCity()
	if cityId and table.GetN(self.roads) <= self.random then 
		self.data.data.toAreaId = GetNextCity()
		self.roads[self.data.data.toAreaId] = true
		return true
	end
	self.roads = {}
	return false
end

function WNPC:Free()
end

function WNpcMgr.Init()
end

function WNpcMgr.Start()
	WNpcMgr.isactive = ValueModify.GetValue(ValueModify.type.player_lv) <= 20
	if WNpcMgr.isactive then
		WNpcMgr.npclist = {
			[1] = WNPC.new(1,WTag.FOREC_WEI),
			[2] = WNPC.new(2,WTag.FOREC_SHU),
			[3] = WNPC.new(3,WTag.FOREC_WU ),
		}
	end
end

--升级推送
function WNpcMgr.CheckLevel()
	WNpcMgr.isactive = ValueModify.GetValue(ValueModify.type.player_lv) <= 20
end

function WNpcMgr.Update(delta)
	if WNpcMgr.isactive and WNpcMgr.npclist then 
		for k,wnpc in pairs(WNpcMgr.npclist) do
			wnpc:Update(delta)
		end
	end
end

function WNpcMgr.Over()
	WNpcMgr.npclist = {}
end

function WNpcMgr.Free()
	WNpcMgr.Over()
end

