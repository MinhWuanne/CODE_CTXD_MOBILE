local TeamData = class("TeamData")

function TeamData:SetData(data)
	self.teamId 	= data.teamId
	self.isAutoJoin = data.isAutoJoin
	self.fightPower = data.fightPower
	self.member 	= data.member
	self.isApply    = data.isApply
end

return TeamData