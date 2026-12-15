local CapBuilding = class("CapBuilding")

function CapBuilding:ctor(info)
    self.buildingId = info["position"]
    self.name = info["name"]
    self.lv = info["lv"]
    self.isLvMax = info["lvMax"]
    self.canUpgrade = info["canUpgrade"]
    self.visible = true

    if  (CapitalConstants.BuildingId.HERO_STARS_TEMPLE == self.buildingId and not VersionMgr.IsEnable(VersionMgr.FuncEnum.JXL)) or
        (CapitalConstants.BuildingId.GOLDEN_HEROS_TOWER == self.buildingId and not VersionMgr.IsEnable(VersionMgr.FuncEnum.JJXT)) or
        (CapitalConstants.BuildingId.QUESTION == self.buildingId and not VersionMgr.IsEnable(VersionMgr.FuncEnum.YYDT))
    then
        info["locked"] = 2
    end

    if 0 ~= info["locked"] then
        self.state = CapitalConstants.BuildingState.LOCKED
        if 1 == info["locked"] then
            self.visible = true
        elseif 2 == info["locked"] then
            self.visible = false
        end
    else
        self.visible = true
        if info["upStat"] then
            self:SetUpgradeData(info["upStat"])
        else
            self.upgradeData = nil
            self.state = CapitalConstants.BuildingState.NORMAL
        end

        if info["outputDto"] then
            self:SetOutputData(info["outputDto"])
        else
            self.outputData = nil
        end
    end
end

function CapBuilding:SetIntro(intro, extraIntro)
    self.intro = intro
    self.extraIntro = extraIntro
end

function CapBuilding:SetUnlockData(unlockInfo)
    self.unlockData = {}
    self.unlockData.unlocks = {}
    if CapitalConstants.BuildingId.PALACE == self.buildingId then
        self.unlockData.lvName = "capital_palace_unlock_lv_name"
    else
        self.unlockData.lvName = self.name
    end
    self.unlockData.lvCur = unlockInfo[1]["curLv"]

    for _, info in pairs(unlockInfo) do
        table.insert(self.unlockData.unlocks, {
            lv = info["lv"],
            unlockName = info["name"]
        })
    end
end

function CapBuilding:SetUpgradeData(upgradeInfo)
    self.upgradeData = {}
    self.upgradeData.timeTotal = upgradeInfo["upgradeTime"]
    if upgradeInfo["isUpgrading"] then
        self.upgradeData.timestamp = os.time()
        self.state = CapitalConstants.BuildingState.UPGRADING
    else
        self.state = CapitalConstants.BuildingState.NORMAL
    end
end

function CapBuilding:SetOutputData(outputInfo)
    self.outputData = {}
    self.outputData.item = outputInfo["outputItem"]
    self.outputData.current = {}
    if "" ~= outputInfo["current"]["outputIntro"] and "" ~= outputInfo["current"]["stackIntro"] then
        self.outputData.current.production = tonumber(outputInfo["current"]["outputIntro"])
        self.outputData.current.volume = tonumber(outputInfo["current"]["stackIntro"])
    else
        self.outputData.current.interval = outputInfo["current"]["interval"]
        self.outputData.current.output = outputInfo["current"]["output"]
        self.outputData.current.stack = outputInfo["current"]["stack"]
    end
    if outputInfo["next"] then
        self.outputData.next = {}
        if "" ~= outputInfo["next"]["outputIntro"] and "" ~= outputInfo["next"]["stackIntro"] then
            self.outputData.next.production = tonumber(outputInfo["next"]["outputIntro"])
            self.outputData.next.volume = tonumber(outputInfo["next"]["stackIntro"])
        else
            self.outputData.next.interval = outputInfo["next"]["interval"]
            self.outputData.next.output = outputInfo["next"]["output"]
            self.outputData.next.stack = outputInfo["next"]["stack"]
        end
    end
    
    self.outputData.canReap = outputInfo["canReap"]

    self.outputData.lastReapTime = outputInfo["lastReapTime"]
    self.outputData.timestamp = os.time()
end

function CapBuilding:SetLv_OutputData(lv_outputInfo)
    self.lv_outputData = {}
    for lv, info in pairs(lv_outputInfo) do
        self.lv_outputData[lv] = {}
        if "" ~= info["outputIntro"] and "" ~= info["stackIntro"] then
            self.lv_outputData[lv].production = info["outputIntro"]
            self.lv_outputData[lv].volume = info["stackIntro"]
        else
            self.lv_outputData[lv].interval = info["interval"]
            self.lv_outputData[lv].output = info["output"]
            self.lv_outputData[lv].stack = info["stack"]
        end
    end
end

function CapBuilding:SetUpgradeConditionData(conditionsInfo)
    self.upgradeConditions = {}
    for _, data in pairs(conditionsInfo) do
        local condition = (require "src.app.capital.data.CapBuildingUpgradeCondition").new(data)
        table.insert(self.upgradeConditions, condition)
    end
end

function CapBuilding:SetUpgradeConstructor(constructorId)
    self.constructorId = constructorId
end

function CapBuilding:CanUpgradeNow()
    if not self.canUpgrade then return false end

    for _, condition in pairs(self.upgradeConditions) do
        if not condition.isMeet then
            return false
        end
    end

    return true
end

return CapBuilding