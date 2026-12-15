local HeroDef = class("HeroDef")

function HeroDef:SetData(hero_info)
    self.type = 9

    local root_info = hero_info
    if hero_info.heroInfo then
        hero_info = hero_info.heroInfo
    end
    self.hero_id = hero_info.heroId or hero_info.itemId or hero_info.id or hero_info.champId or -1
    self.hero_vid = hero_info.vid or hero_info.heroVid or HeroMgr.HERO_VID_NONE
    self.champ_id = hero_info.champId or -1
    self.name = hero_info.name or ""
    self.star = hero_info.star or 0
    self.quality = hero_info.aptitude or hero_info.quality or 1
    self.aptitude = hero_info.aptitude or 1
    self.nation = hero_info.nation or 1
    self.pic = hero_info.pic or ""
    self.soldier_id = hero_info.soldierId or hero_info.soldier or -1
    self.intro = hero_info.intro or ""
    self.soldier_intro = hero_info.soldierIntro or ""
    self.nickname      = hero_info.nickname
    self.fight_power = hero_info.fightPower or 0
    self.att = hero_info.att or 0
    self.def = hero_info.def or 0
    self.hp_max = hero_info.maxHp or 0
    self.sp_max = hero_info.maxSp or 0
    self.isJuexing = hero_info.isJuexing or 0

    self.hit = hero_info.hit or 0
    self.reduceDamage = hero_info.reduceDamage or 0
    self.antiCrit = hero_info.antiCrit or 0
    self.dodge = hero_info.dodge or 0
    self.extraDamage = hero_info.extraDamage or 0
    self.multiAtt = hero_info.multiAtt or 0
    self.crit = hero_info.crit or 0
    self.reduceUltiSkillDamage = hero_info.reduceUltiSkillDamage
    self.skillExtraDamage = hero_info.skillExtraDamage
    self.ordinarySkillProbability = hero_info.ordinarySkillProbability
    self.reliveSp = hero_info.reliveSp
    self.ultimateSkillLv = hero_info.ultimateSkillLv
    self.stlSpReduce = hero_info.stlSpReduce or 0
    self.stlSpExtra = hero_info.stlSpExtra or 0
    self.effectReduce = hero_info.effectReduce or 0
    self.skillReduceDamage = hero_info.skillReduceDamage or 0
    self.effectExtra = hero_info.effectExtra or 0
    self.ctrlHit = hero_info.ctrlHit or 0
    self.ctrlDoge = hero_info.ctrlDoge or 0
    self.extraUltiSkillDamage = hero_info.extraUltiSkillDamage

    self.quality_lv = hero_info.qualLv or 1
    self.quality_sub_lv = Utils.CalcSubQualityLv(self.quality_lv) or 0
    self.army_id = hero_info.armyId or HeroMgr.ARMY_ID_NONE
    self.lv = hero_info.lv or 0
    self.exp = hero_info.exp or 0
    self.exp_max = hero_info.maxExp or 0
    self.pos = hero_info.pos or 0
    self.role = hero_info.role or 1
    self.hasHero = hero_info.hasHero
    self.batch = hero_info.batch or 1
    self.skill_array = {}
    self.links = root_info.links or {}    --缘分
    if root_info.skillList then
        for _, skill_info in pairs(root_info.skillList) do
            self:AddSkill(skill_info)
        end
    end

    self.terrain_type = hero_info.terrainType or SanTerrain.NONE
    self.terrain_value = hero_info.terrainVal or 0
    self.recruit       = hero_info.recruit
    self.canUpQuality = hero_info.canUpQuality or false
    self.canUpStar = hero_info.canUpStar or false
    self.doSomething = hero_info.doSomething

    self.exclusiveLimit = hero_info.exclusiveLimit or 0 --神兵限制
    
    self:ResetHeroQuality()
end

function HeroDef:AddSkill(skill_info)
    if nil == skill_info then return end
    local skill_def = (require "src.app.drawCard.data.SkillDef").new()
    skill_def:SetData(skill_info)
    table.insert(self.skill_array, skill_def)
end

function HeroDef:ResetHeroQuality()
    self.quality = tonumber(Config.tHERO_ID[tostring(self.hero_id)].aptitude)
    self.aptitude = tonumber(Config.tHERO_ID[tostring(self.hero_id)].aptitude)
end

return HeroDef