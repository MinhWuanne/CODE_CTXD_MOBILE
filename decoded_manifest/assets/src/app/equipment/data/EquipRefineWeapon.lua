local EquipRefineWeapon = class("EquipRefineWeapon")

function EquipRefineWeapon:ctor()
end

function EquipRefineWeapon:SetData(data)
	self.type = data.type
	self.id   = data.id
	self.jlLv = data.jlLv
    self.name = data.name
	self.quality = data.quality
	self.intro = data.intro

    self.reward = data.reward
    --
    self:SetRewards()
end

function EquipRefineWeapon:SetRewards()
    self.rewardList = {}
    local _tReward = string.split(self.reward, ";")
    for k, reward in ipairs(_tReward) do
        local attrDef = (require "src.app.hero.model.AttributeRewardDef").new()
        attrDef:SetData(reward)
        table.insert(self.rewardList, attrDef)
    end
end

return EquipRefineWeapon