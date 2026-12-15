local FormationDef = class("FormationDef")

function FormationDef:SetData(army_id, formation_info)
    self.army_id = army_id
    if nil ~= formation_info then
        self.type = formation_info.type
        self.is_open = true
        self.formation = formation_info.formation
    else
        self.is_open = false
        self.condition = ""
    end
    self.chariotDto = formation_info.chariotDto
    self.changed = false
end

function FormationDef:GetFormationString()
    local str = ""
    for _, hero_vid in pairs(self.formation) do
        if HeroMgr.HERO_VID_NONE ~= hero_vid then
            str = str .. tostring(hero_vid)
        end
        str  = str .. ","
    end
    str = string.sub(str, 1, string.len(str) - 1)
    print(str)

    return str
end

return FormationDef