local SkillDef = class("SkillDef")

SkillDef.name = ""
SkillDef.intro = ""

function SkillDef:SetData(skill_info)
    self.name = skill_info.skillName or skill_info.name or ""
    self.intro = skill_info.intro or ""
    self.pic = skill_info.pic or ""
    self.star = skill_info.star or 1
    self.lv = skill_info.lv or 1
    self.type = skill_info.type or 0
    self.id = skill_info.id or 0
    self.canUpgrade = skill_info.canUpgrade or false
    self.cost = skill_info.cost or {}
    self.activity = skill_info.activity or false
    self.activeLevel = skill_info.activeLv or 0
    self.isJuexing = skill_info.isJuexing or 0
    self.quality = (skill_info.isJuexing==1) and 5 or 0
end

return SkillDef