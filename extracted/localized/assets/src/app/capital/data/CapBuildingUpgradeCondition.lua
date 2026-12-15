local CapBuildingUpgradeCondition = class("CapBuildingUpgradeCondition")

function CapBuildingUpgradeCondition:ctor(data)
    self.type = data["type"]
    self.isMeet = data["satisfied"]
    self.name = data["name"]
    self.id = data["id"]
    self.needNum = data["needNum"]

    if CapitalConstants.BuildingUpgradeConditionType.RESOURCE == self.type then
        self.item = data["itemDo"]
    end
end

function CapBuildingUpgradeCondition:Desc()
    if not self.desc then
        if CapitalConstants.BuildingUpgradeConditionType.RESOURCE == self.type then
            self.desc = Utils.GetResName(self.name) .. " " .. self.needNum
        elseif CapitalConstants.BuildingUpgradeConditionType.LV == self.type then
            self.desc = string.format(wolf.TranslateMgr:GetInstance():GetText("capital_building_upgrade_condition_lv"), self.needNum)
        elseif CapitalConstants.BuildingUpgradeConditionType.BUILDING == self.type then
            local building = CapitalMgr.data.buildings[self.id]
            self.desc =  string.format(wolf.TranslateMgr:GetInstance():GetText("capital_building_upgrade_condition_building"), building.name, self.needNum)
        elseif CapitalConstants.BuildingUpgradeConditionType.CONSTRUCTOR == self.type then
            local constructor = CapitalMgr.data.constructors[self.id]
            if not constructor.isBusy then
                self.desc = wolf.TranslateMgr:GetInstance():GetText("capital_building_upgrade_condition_constructor_meet")
            else
                local building = CapitalMgr.data.buildings[constructor.buildingId]
                self.desc = building.name .. wolf.TranslateMgr:GetInstance():GetText("capital_building_upgrade_condition_constructor_not_meet")
            end
        end
    end

    return self.desc
end

return CapBuildingUpgradeCondition