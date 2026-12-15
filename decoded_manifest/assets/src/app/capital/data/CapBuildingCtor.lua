local CapBuildingCtor = class("CapBuildingCtor")

function CapBuildingCtor:ctor(data)
    if data then
        self:SetData(data)
    else
        self.constructorId = -1
        self.isLocked = true
        self.isBusy = false
    end
end

function CapBuildingCtor:SetData(data)
    self.constructorId = data["id"]
    self.isLocked = false

    if 0 ~= data["location"] then
        self.isBusy = true
        self.buildingId = data["location"]
        self.timeRemaining = data["time"]
        self.timeTotal = CapitalMgr.data.buildings[self.buildingId].upgradeData.timeTotal
        self.timestamp = os.time()
    else
        self.isBusy = false
        self.buildingId = CapitalConstants.BuildingId.NONE
    end
end

function CapBuildingCtor:SetKillCDCost(cost)
    self.killCDCost = cost
end

function CapBuildingCtor:SetUnlockCost(cost)
    self.unlockCost = cost
end

function CapBuildingCtor:Unlock()
    self.isLocked = false
    self.isBusy = false
end

function CapBuildingCtor:Lock()
    self.isLocked = true
    self.isBusy = false
end

return CapBuildingCtor