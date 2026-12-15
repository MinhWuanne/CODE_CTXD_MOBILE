local AttributeRewardDef = class("AttributeRewardDef")

function AttributeRewardDef:SetData(reward_info)
    assert(nil ~= reward_info)
    print("AttributeRewardDef:SetData  " .. reward_info)
    if "" ~= reward_info then
        local list = string.split(reward_info, ",")
        if "dynamic" == list[1] then
            self.dynamic_type = list[2]
            self.dynamic_value = list[3]
            self.attribute_type = list[4]
            self.add_type = tonumber(list[5])
            self.add_value = tonumber(list[6])
        elseif "runtime" == list[1] then
            self.runtime_type = list[2]
            -- self.runtime_value = list[3]
            self.attribute_type = list[3]
            self.add_type = tonumber(list[4])
            self.add_value = tonumber(list[5])
        else
            self.attribute_type = list[1]
            self.add_type = tonumber(list[2])
            self.add_value = tonumber(list[3])
            -- local pos1 = 1
            -- print("*****************************")
            -- print(reward_info)
            -- local pos2 = string.find(reward_info, ",", pos1)
            -- self.attribute_type = string.sub(reward_info, pos1, pos2 - 1)
            -- pos1 = pos2 + 1
            -- pos2 = string.find(reward_info, ",", pos1)
            -- self.add_type = tonumber(string.sub(reward_info, pos1, pos2 - 1))
            -- pos1 = pos2 + 1
            -- self.add_value = tonumber(string.sub(reward_info, pos1))    -- %显示的需要除以10 比如1表示0.1%
        end
    end
end

--是否拼接一个加号
function AttributeRewardDef:GetValueString(removeAddStr)
    if nil == self.attribute_type then return "" end

    local string = ""

    if nil == removeAddStr then
        string = " +"
    end

    if 0 == self.add_type
        or "crit" == self.attribute_type
        or "antiCrit" == self.attribute_type
        or "hit" == self.attribute_type
        or "dodge" == self.attribute_type
        or "extraDamage" == self.attribute_type
        or "reduceDamage" == self.attribute_type
        or "multiAtt" == self.attribute_type
        or "ctrlDoge" == self.attribute_type
        or "ctrlHit" == self.attribute_type
        or "stlSpReduce" == self.attribute_type
        or "stlSpExtra" == self.attribute_type
        or "effectReduce" == self.attribute_type
        or "effectExtra" == self.attribute_type
        or "guard" == self.attribute_type
        or "peerless" == self.attribute_type
        or "reduceUltiSkillDamage" == self.attribute_type
        or "ultimateCrit" == self.attribute_type
        or "skillReduceDamage"  == self.attribute_type
        or "evade"  == self.attribute_type
        or "slowSp"  == self.attribute_type
        or "gemExtraDamage"  == self.attribute_type
    then
        string = string .. tostring(self.add_value / 10) .. "%"
    else
        string = string .. tostring(self.add_value)
    end

    return string
end

function AttributeRewardDef:GetNameString()
    if nil == self.attribute_type then return "" end

    if not self.dynamic_type and not self.runtime_type then
        return wolf.TranslateMgr:GetInstance():GetText("san_slg_attribute_" .. self.attribute_type)
    elseif self.dynamic_type then
        local target = ""
        if "nation" == self.dynamic_type then
            target = Utils.GetString(Utils.GetNationName_2(tonumber(self.dynamic_value)))
        elseif "sex" == self.dynamic_type then
            target = Utils.GetString("san_slg_sex_" .. self.dynamic_value)
        elseif "role" == self.dynamic_type then
            target = Utils.GetString("new_hero_type_" .. self.dynamic_value)
        end
        return string.format(Utils.GetString("san_slg_attribute_target"), target, Utils.GetString("san_slg_attribute_" .. self.attribute_type))
    elseif self.runtime_type then
        local pre_fix = ""
        local target = Utils.GetString("san_slg_runtime_attr_" .. self.runtime_type)
        if false == table.indexof({"phantom", "npc", "pincer", "closeIn"}, self.runtime_type) then
            pre_fix = "san_slg_runtime_attr_intro_1"
        else
            pre_fix = "san_slg_runtime_attr_intro_2"
        end
        --[[
        if "defendCity" == self.runtime_type then
            -- 守城
            pre_fix = "san_slg_runtime_attr_intro_1"
        elseif "attackCity" == self.runtime_type then
            -- 攻城
            pre_fix = "san_slg_runtime_attr_intro_1"
        elseif "duel" == self.runtime_type then
            -- 单挑
            pre_fix = "san_slg_runtime_attr_intro_1"
        elseif "terrain2" == self.runtime_type then
            -- 山地
            pre_fix = "san_slg_runtime_attr_intro_1"
        elseif "terrain3" == self.runtime_type then
            -- 水域
            pre_fix = "san_slg_runtime_attr_intro_1"
        elseif "terrain4" == self.runtime_type then
            -- 平原
            pre_fix = "san_slg_runtime_attr_intro_1"
        elseif "phantom" == self.runtime_type then
            -- 幻影
            pre_fix = "san_slg_runtime_attr_intro_2"
        elseif "npc" == self.runtime_type then
            -- npc
            pre_fix = "san_slg_runtime_attr_intro_2"
        elseif "pincer" == self.runtime_type then
            -- 夹击
            pre_fix = "san_slg_runtime_attr_intro_2"
        elseif "closeIn" == self.runtime_type then
            -- 包围
            pre_fix = "san_slg_runtime_attr_intro_2"
        end
        ]]--
        return string.format(Utils.GetString(pre_fix), target, Utils.GetString("san_slg_attribute_" .. self.attribute_type))
    end
end

return AttributeRewardDef