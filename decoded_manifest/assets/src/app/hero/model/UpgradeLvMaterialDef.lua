-- ÉýµÈ
local UpgradeLvMaterialDef = class("UpgradeLvMaterialDef")

function UpgradeLvMaterialDef:SetData(material_info)
    self.material = material_info.needItem
    
    self.has_num = material_info.hasNum
    self.price = material_info.cost
    self.need_lv = material_info.needLv or 0
    
    if nil == self.exp_reward then
        self.exp_reward = (require "src.app.hero.model.AttributeRewardDef").new()
    end
    self.exp_reward:SetData(material_info.reward)
end

return UpgradeLvMaterialDef