-- ÉýÆ· ÉýÐÇ
local UpgradeConditionDef = class("UpgradeConditionDef")

function UpgradeConditionDef:ctor()
    self.can_load = true
end

function UpgradeConditionDef:SetData(condition_info)
    self.material = condition_info.needItem

    self.has_num = condition_info.hasNum
    self.load_num = condition_info.loadNum

    if nil ~= condition_info.reward then
        if nil == self.attribute_reward then
            self.attribute_reward = (require "src.app.hero.model.AttributeRewardDef").new()
        end
        self.attribute_reward:SetData(condition_info.reward)
    else
        self.attribute_reward = nil
    end
end

return UpgradeConditionDef
