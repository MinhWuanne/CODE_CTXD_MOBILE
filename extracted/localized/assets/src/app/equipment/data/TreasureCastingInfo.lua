local TreasureCastingInfo = class("TreasureCastingInfo")

function TreasureCastingInfo:SetData(data)
	self.has = data.has
	self.forgeLevelInfo = data.forgeLevelInfo
	self.currentSerial = data.currentSerial
	self.currentLevel = data.currentLevel
	--
	self:SetForgeLevelInfo()
end

function TreasureCastingInfo:SetForgeLevelInfo()
	for _, info in ipairs(self.forgeLevelInfo) do
		local _t = string.split(info.reward, ";")
		if not info.tRewardStr then
			info.tRewardStr = {}
		end
		for _, rwd in ipairs(_t) do
			local rewardDef = require("src.app.hero.model.AttributeRewardDef").new()
			rewardDef:SetData(rwd)
			table.insert(info.tRewardStr, rewardDef)
		end
	end
end

function TreasureCastingInfo:GetForgeLevelInfo(serial)
	for _, info in ipairs(self.forgeLevelInfo) do
		if tonumber(info.serial) == serial then
			return info
		end
	end
	return nil
end

return TreasureCastingInfo