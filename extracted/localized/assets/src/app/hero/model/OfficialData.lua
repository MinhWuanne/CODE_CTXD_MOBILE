local OfficialData = class("OfficialData")

function OfficialData:SetData(data)
	self.currProcess = data.currProcess or 0
	self.upLvTips    = data.upLvTips or ""
	self.currStep    = data.currStep or 0
	self.sumProcess  = data.sumProcess or 0
	self.hasNum 	 = data.achievement.num or 0
	self.eachCost    = data.eachCost or 1
	self.pic 		 = data.peeragePic
	self.restraint   = data.restraint or 0
	self.effect 	 = data.effect or 0
	--
	self.currGuanzhi = data.currGuanzhi or {}
	self.nextGuanzhi = data.nextGuanzhi.peerageLv and data.nextGuanzhi or {}
	self.costs 		 = data.achievement or {}
	--
	if 0 == #self.currGuanzhi.rewards then
		local _tRewards = {}
		local _tAttr = string.split(self.nextGuanzhi.rewards, ";")
		for _, attr in ipairs(_tAttr) do 
			local _t = string.split(attr, ",")
			_t[#_t] = 0
			table.insert(_tRewards, table.concat(_t, ","))
		end
		self.currGuanzhi.rewards = table.concat(_tRewards, ";")
	end
	self.currAttrs   = self:SetAttrs(self.currGuanzhi.rewards)
	self.nextAttrs   = self:SetAttrs(self.nextGuanzhi.rewards)
end

function OfficialData:SetAttrs(attributes)
	local rewards = {}
	if attributes then
		local _tAttr = string.split(attributes, ";")
		for _, attr in ipairs(_tAttr) do
			local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
			attrDef:SetData(attr)
			table.insert(rewards, attrDef)
		end
	end
	return rewards
end

--
function OfficialData:GetCurrAttrs()
	return self.currAttrs
end

function OfficialData:GetNextAttrs()
	return self.nextAttrs
end

function OfficialData:GetCostItems()
	return self.costs
end

function OfficialData:IsTopLevel()
	return self.nextGuanzhi.peerageLv == nil
end

function OfficialData:IsShowEffect()
	return self.effect ~= 0
end

return OfficialData