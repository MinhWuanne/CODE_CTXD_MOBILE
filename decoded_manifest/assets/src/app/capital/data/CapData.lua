local CapData = class("CapData")

function CapData:ctor()
    self.timerCalcBuildingUpgradeKillCDCost = wolf.TimerMgr:GetInstance():CreateTimer(function() self:CalcBuildingUpgradeKillCDCosts() end, 1, false)
    self.timerCalcBuildingUpgradeKillCDCost:TimerPause()

    self.hasFreeDrawCard = false
    self.hasFreeSacrifice = false
    self.hasTownHallTask = false
    self.hasEmperorCityChallengeTime = false

    self.constructors = {}
    self.buildings = {}
end

function CapData:Dispose()
    self:ClearData()

    wolf.TimerMgr:GetInstance():RemoveTimer(self.timerCalcBuildingUpgradeKillCDCost)
    self.timerCalcBuildingUpgradeKillCDCost = nil
end

function CapData:SetData(data)
    self.buildings = {}
    for _, buildingInfo in pairs(data["buildings"]) do
        local building = (require "src.app.capital.data.CapBuilding").new(buildingInfo)
        self.buildings[building.buildingId] = building
    end

    self.constructors = {}
    local constructorCount = 0
    for _, constructorInfo in pairs(data["workForces"]) do
        constructorCount = constructorCount + 1
        local constructor = (require "src.app.capital.data.CapBuildingCtor").new(constructorInfo)
        self.constructors[constructorCount] = constructor

        if constructor.isBusy then
            self.buildings[constructor.buildingId]:SetUpgradeConstructor(constructor.constructorId)
        end
    end
    self:CalcBuildingUpgradeKillCDCosts()

    -- 添加一个未解锁的建筑队列数据
    while constructorCount < CapitalConstants.MAX_BUILDING_CONSTRUCTOR_COUNT do
        local constructor = (require "src.app.capital.data.CapBuildingCtor").new()
        constructorCount = constructorCount + 1
        constructor.constructorId = constructorCount
        constructor.isLocked = true
        constructor:SetUnlockCost(data["forceCost"])
        self.constructors[constructorCount] = constructor
    end

    self.armies = data["armys"]

    if not self.timerCalcBuildingUpgradeKillCDCost:IsActive() then
        self.timerCalcBuildingUpgradeKillCDCost:TimerStart(1)
    end
end

function CapData:ClearData()
    self.buildings = {}
    self.constructors = {}
    self.armies = {}

    if self.timerCalcBuildingUpgradeKillCDCost:IsActive() then
        self.timerCalcBuildingUpgradeKillCDCost:TimerPause()
    end
end

function CapData:CalcBuildingUpgradeKillCDCosts() 
    for _, constructor in pairs(self.constructors) do
        if constructor.isBusy then
            constructor:SetKillCDCost(CapitalConfig.CalcBuilingUpgradeKillCDCost(
                constructor.timeRemaining - (os.time() - constructor.timestamp) * 1000))
        end
    end
end

return CapData