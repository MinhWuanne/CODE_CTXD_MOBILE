CapitalMgr = tableEx("CapitalMgr", CapitalMgr, PCore.ACTIVE.HIDE)

require "src.app.capital.CapitalConstants"
require "src.app.capital.CapitalConfig"

function CapitalMgr.Init()
    CapitalMgr.moveable = true
    CapitalMgr.data = (require "src.app.capital.data.CapData").new()
end

function CapitalMgr.Free()
    CapitalMgr.data:Dispose()
    CapitalMgr.data = nil
end

function CapitalMgr.Start(buildingId)
    if CapitalMgr.isStarted then return end

    CapitalMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/capital.layout")

    MainUI.Start(MainUI.CAPITAL)

    CapitalMgr.stageUI = (require "src.app.capital.view.CapStageUI").new()
    CapitalMgr.stageUI:Start()

    CapitalMgr.stage = (require "src.app.capital.view.CapStage").new()
    CapitalMgr.stage:Start()

    if nil == CapitalMgr.buildingUIs then
       CapitalMgr.PreCreateBuildingUIs_()
    end

    local function InitViews()
        CapitalMgr.stage:CreateBuildings()
        CapitalMgr.stage:PlayEnter()
        CapitalMgr.stageUI:RefreshConstructors()
        CapitalMgr.SetRedPointState()

        if buildingId and buildingId ~= CapitalConstants.BuildingId.NONE then
            CapitalMgr._CloseBuildingViews()
            CapitalMgr.stage:MoveToBuilding(buildingId)
        end
        
        UICloudMgr.Show()
    end

    UICloudMgr.PreSet(CapitalMgr.layout) 
    CapitalMgr.GetCapitalInfo(InitViews)

    --开启升级页面状态
    UpgradeMgr.SetLevelUpState(true)
    FunctionNewMgr.SetLevelUpState(true)

    local random = math.random(1, 2)
    if 1 == random then
        CapitalMgr.sound = AudioMgr.AmbienceSound.River
    elseif 2 == random then
        CapitalMgr.sound = AudioMgr.AmbienceSound.People
    elseif 3 == random then
        CapitalMgr.sound = AudioMgr.AmbienceSound.Birds
    end

    AudioMgr.PlaySound(CapitalMgr.sound)

    MainUI.SetMainBtnState(true)

    AppUser.AddTouch("CapitalMgr", 
        CapitalMgr.TouchPress, 
        CapitalMgr.TouchRelease, 
        CapitalMgr.TouchMove)

    AppUser.AddUpdate("CapitalMgr", CapitalMgr.Update)

    CapitalMgr.isStarted = true
end

function CapitalMgr.Over()
    if not CapitalMgr.isStarted then return end

    AppUser.RemoveTouch("CapitalMgr")

    AppUser.RemoveUpdate("CapitalMgr")

    --关闭升级页面状态
    UpgradeMgr.SetLevelUpState(false)
    FunctionNewMgr.SetLevelUpState(false)

    AudioMgr.StopSound(CapitalMgr.sound)
    CapitalMgr.sound = nil

    if CapitalMgr.buildingViewCur then
        CapitalMgr.CloseBuildingView()
    end
    CapitalMgr._CloseBuildingViews()

    CapitalMgr.stageUI:Over()
    CapitalMgr.stageUI = nil

    CapitalMgr.stage:Over()
    CapitalMgr.stage = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI(CapitalMgr.layout)
    CapitalMgr.layout = nil

    if CapitalMgr.layoutLazy then
        wolf.UnitUIMgr:GetInstance():RemoveUI(CapitalMgr.layoutLazy)
        CapitalMgr.layoutLazy = nil
    end

    StoryMgr.Close()

    MainUI.Over(MainUI.CAPITAL)

    CapitalMgr.isStarted = false
end

function CapitalMgr.Show()
     if  CapitalMgr.layout then
         CapitalMgr.layout:Show()
    end
end

function CapitalMgr.Hide()
    if  CapitalMgr.layout then
         CapitalMgr.layout:Hide()
    end
end

function CapitalMgr.Intent(buildingId)
    if buildingId and buildingId ~= CapitalConstants.BuildingId.NONE then
        CapitalMgr._CloseBuildingViews()
        CapitalMgr.stage:MoveToBuilding(buildingId)
    end

    CapitalMgr.SetRedPointState()

    MainUI.Intent()
    MissionBar.CheckShowSoftGuide()
end

------------------------------------------------------------

function CapitalMgr.GetBuildingItem(buildingId)
    return CapitalMgr.stage:GetBuildingItem(buildingId)
end

function CapitalMgr.MoveToBuilding(buildingId, showOperation, duration, callback)
    CapitalMgr.stage:MoveToBuilding(buildingId, showOperation, duration, callback)
end

------------------------------------------------------------

function CapitalMgr.GetLazyLayoutName()
    return "capital_lazy.layout"
end

function CapitalMgr.LoadLazyLayout()
    if nil == CapitalMgr.layoutLazy then
        CapitalMgr.layoutLazy = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/capital_lazy.layout")
    end
    wolf.UnitUIMgr:GetInstance():ToTop(CapitalMgr.layoutLazy)

    return CapitalMgr.layoutLazy
end

------------------------------------------------------------

function CapitalMgr._CloseBuildingViews()
    PageMgr.CloseStackView("CapBuildingDetails")
    PageMgr.CloseStackView("CapBuildingUpgrade")
end

function CapitalMgr.TouchPress(x, y)
    CapitalMgr.stage:TouchPress(x, y)
end

function CapitalMgr.TouchRelease(x, y)
    CapitalMgr.stage:TouchRelease(x, y)
end

function CapitalMgr.TouchMove(x, y)
    CapitalMgr.stage:TouchMove(x, y)
end

function CapitalMgr.Update(delta)
    if not CapitalMgr.moveable then return end
    CapitalMgr.stage:Update(delta)
end

------------------------------------------------------------

function CapitalMgr.HasFreeConstructor()
    for _, constructor in pairs(CapitalMgr.data.constructors) do
        if not constructor.isLocked and not constructor.isBusy then
            return true
        end
    end

    return false
end

------------------------------------------------------------

function CapitalMgr.GetCapitalInfo(callback, callbackWhenNotStarted)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            CapitalMgr.data:SetData(recv_data.data)

            if callback then
                if CapitalMgr.isStarted or callbackWhenNotStarted then
                    callback()
                end
            end
        end
    end

    Network.Send_A("building@enterCapital", {}, Recv)
end

function CapitalMgr.GetBuildingInfo(buildingId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local building = CapitalMgr.data.buildings[buildingId]
            building.canUpgrade = recv_data.data["canUpgrade"]
            building:SetUpgradeData(recv_data.data["upStat"])
            building:SetIntro(recv_data.data["intro"], nil)
            building:SetUpgradeConditionData(recv_data.data["conditions"])
            if recv_data.data["outputList"] and #recv_data.data["outputList"] > 0 then
                building:SetLv_OutputData(recv_data.data["outputList"])
            end
            if recv_data.data["unlocks"] and #recv_data.data["unlocks"] > 0 then
                building:SetUnlockData(recv_data.data["unlocks"])
            end

            if CapitalMgr.isStarted and callback then
                callback(buildingId)
            end
        end
    end

    Network.Send_A("building@getBuildingInfo", {position = buildingId}, Recv)
end

function CapitalMgr.UnlockBuilding(buildingId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if CapitalMgr.isStarted and callback then
                callback(buildingId)
            end
        end
    end

    Network.Send_A("building@upBuilding", {position = buildingId}, Recv)
end

function CapitalMgr.UpgradeBuilding(buildingId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if CapitalMgr.isStarted and callback then
                callback(buildingId)
                if tonumber(buildingId) == 1 then
                    local lv = CapitalMgr.data.buildings[buildingId].lv
                    TrackerMgr.CalCustomTrackFunc("SendMainCityUpLevel",lv)
                end
            end
        end
    end

    Network.Send_A("building@upBuilding", {position = buildingId}, Recv)
end

function CapitalMgr.UpgradeBuildingNoCD(buildingId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if tonumber(buildingId) == 1 then
                TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueUpgradeMainHome)
            end
            if tonumber(buildingId) == 7 then
                TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueUpgradeNormalHome)
            end
            if CapitalMgr.isStarted and callback then
                callback(buildingId)
            end
        end
    end

    local building = CapitalMgr.data.buildings[buildingId]
    local cost = CapitalConfig.CalcBuilingUpgradeKillCDCost(building.upgradeData.timeTotal)
    CostLimitMgr.CostDiamond(CostLimitMgr.Type.BuildingAcceleration, cost, function()
        Network.Send_A("building@upBuildingImme", {position = buildingId}, Recv)
    end)
end

function CapitalMgr.FinishBuildingUpgrade(buildingId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if CapitalMgr.isStarted and callback then
                callback(buildingId)
            end
        end
    end

    local constructor = CapitalMgr.data.constructors[CapitalMgr.data.buildings[buildingId].constructorId]
    CostLimitMgr.CostDiamond(CostLimitMgr.Type.BuildingAcceleration, constructor.killCDCost, function()
        Network.Send_B("building@accWork", {position = buildingId, reduceTime = 0}, Recv)
    end)
end

function CapitalMgr.CancelBuildingUpgrade(buildingId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if CapitalMgr.isStarted and callback then
                callback(buildingId)
            end
        end
    end

    Network.Send_A("building@cancelWork", {position = buildingId}, Recv)
end

function CapitalMgr.BuyBuildingConstructor(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            for constructorId, constructor in pairs(CapitalMgr.data.constructors) do
                if constructor.isLocked then
                     constructor:Unlock()
                     break
                end
            end

            if CapitalMgr.isStarted then
                CapitalMgr.stageUI:RefreshConstructors()

                MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("capital_building_constructor_bought"))

                for id, _ in pairs(CapitalMgr.data.buildings) do
                    local buildingItem = CapitalMgr.stage:GetBuildingItem(id)
                    buildingItem:UpdateState(false, false, false)
                end

                if callback then
                    callback()
                end
            end
        end
    end

    local function DoBuy()
        Network.Send_A("building@buyWorkForce", {}, Recv)
    end

    local msg_data = Common.DialogBox_Str(
        "capital_building_constructor_buy_confirm", 
        Common.DialogBox_pic(ResourceSign.diamond, CapitalMgr.data.constructors[#CapitalMgr.data.constructors].unlockCost))
    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("buy_tips", msg_data, nil, nil, function()
            Network.Send_A("building@buyWorkForce", {}, Recv)
        end))
end

function CapitalMgr.ReapBuindingRes(buildingId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local building = CapitalMgr.data.buildings[buildingId]
            building:SetOutputData(recv_data.data["info"]["outputDto"])

            if CapitalMgr.isStarted and callback then
                callback(buildingId, recv_data.data["gain"])
            end

            CapitalMgr.stage:RefreshBuildingOperation(buildingId)
        end
    end

    Network.Send_A("building@reapBuilding", {position = buildingId}, Recv)
end

------------------------------------------------------------

function CapitalMgr.RecvBuildingConstructorExpiredData(data)
    if #CapitalMgr.data.constructors > 0 then
        local buildingConstructor = CapitalMgr.data.constructors[#CapitalMgr.data.constructors]
        
        buildingConstructor:Lock()
        buildingConstructor:SetUnlockCost(data["forceCost"])

        if CapitalMgr.isStarted then 
            CapitalMgr.stageUI:RefreshConstructors()
        end
    end
end

function CapitalMgr.RecvBuildingConstructorOpenedPermanentData(data)
    if #CapitalMgr.data.constructors > 0 then
        local buildingConstructor = CapitalMgr.data.constructors[#CapitalMgr.data.constructors]
        
        if buildingConstructor.isLocked then
            buildingConstructor:Unlock()

            if CapitalMgr.isStarted then 
                CapitalMgr.stageUI:RefreshConstructors()
            end
        end
    end
end

function CapitalMgr.RecvBuildingNewData(data)
    local function Refresh()
        for id, _ in pairs(CapitalMgr.data.buildings) do
            local buildingItem = CapitalMgr.stage:GetBuildingItem(id)
            if nil ~= buildingItem then
                buildingItem:UpdateState(false, false, false)
            end
        end
    end

    CapitalMgr.GetCapitalInfo(Refresh)
end

function CapitalMgr.RecvBuildingUpgradedData(data)
    local function RefreshViews()
        if CapitalMgr.buildingDetailsView then
            CapitalMgr.buildingDetailsView:Refresh()
        end
        if CapitalMgr.buildingUpgradeView then
            CapitalMgr.buildingUpgradeView:Refresh()
        end
        CapitalMgr.stage:RefreshBuildingOperation(data["position"])
        CapitalMgr.stageUI:RefreshConstructors()
    end

    if "START" == data["type"] then
        local building = CapitalMgr.data.buildings[data["position"]]
        local constructor = CapitalMgr.data.constructors[data["forceId"]]

        building.state = CapitalConstants.BuildingState.UPGRADING
        building.constructorId = constructor.constructorId
        building.canUpgrade = false

        constructor.isBusy = true
        constructor.buildingId = building.buildingId
        constructor.timeRemaining = data["remainTime"]
        constructor.timestamp = os.time()
        constructor.timeTotal = data["totalTime"]

        CapitalMgr.data:CalcBuildingUpgradeKillCDCosts()

        if CapitalMgr.isStarted then
            local buildingItem
            for id, _ in pairs(CapitalMgr.data.buildings) do
                buildingItem = CapitalMgr.stage:GetBuildingItem(id)
                buildingItem:UpdateState(false, id == data["position"], false)
            end

            RefreshViews()
        end

    elseif "CANCEL" == data["type"] then
        local building = CapitalMgr.data.buildings[data["position"]]
        local constructor = CapitalMgr.data.constructors[data["forceId"]]

        building.state = CapitalConstants.BuildingState.IDLE
        building.constructorId = -1
        building.canUpgrade = true

        constructor.isBusy = false
        constructor.buildingId = CapitalConstants.BuildingId.NONE
        constructor.timeRemaining = 0
        constructor.timeTotal = 0

        CapitalMgr.data:CalcBuildingUpgradeKillCDCosts()

        if CapitalMgr.isStarted then
            local buildingItem
            for id, _ in pairs(CapitalMgr.data.buildings) do
                buildingItem = CapitalMgr.stage:GetBuildingItem(id)
                buildingItem:UpdateState(false, false, false)
            end

            RefreshViews()
        end

    elseif "FINISH" == data["type"] then
        local function Refresh()
            local buildingId = data["position"]
            local building = CapitalMgr.data.buildings[buildingId]

            local isUnlocked = false
            local isUpgraded = false

            if 1 == building.lv then
                isUnlocked = true
            else
                isUpgraded = true
            end

            for id, _ in pairs(CapitalMgr.data.buildings) do
                local buildingItem = CapitalMgr.stage:GetBuildingItem(id)
                if nil ~= buildingItem then
                    if id == buildingId then
                        buildingItem:UpdateState(isUnlocked, false, isUpgraded)
                    else
                        buildingItem:UpdateState(false, false, false)
                    end
                end
            end
            
            RefreshViews()
            CapitalMgr.SetRedPointState()
        end
        CapitalMgr.GetCapitalInfo(Refresh)
    end
end

function CapitalMgr.RecvFreeDrawCardData(data)
    CapitalMgr.data.hasFreeDrawCard = data["hasFreeTimes"]

    if CapitalMgr.isStarted then
        local tavern = CapitalMgr.stage:GetBuildingItem(CapitalConstants.BuildingId.TAVERN)
        if tavern then
            tavern:SetHighlight(CapitalMgr.data.hasFreeDrawCard)
        end
    end
end

function CapitalMgr.RecvFreeSacrificeData(data)
    CapitalMgr.data.hasFreeSacrifice = data["hasFreeTimes"]

    if CapitalMgr.isStarted then
        local altar = CapitalMgr.stage:GetBuildingItem(CapitalConstants.BuildingId.ALTAR)
        if altar then
            altar:SetHighlight(CapitalMgr.data.hasFreeSacrifice)
        end
    end
end

function CapitalMgr.RecvFreeSacrificeAnotherData(data)
    CapitalMgr.data.hasFreeAnotherSacrifice = data["hasFreeTimes"]
    if CapitalMgr.isStarted then
        local altar = CapitalMgr.stage:GetBuildingItem(CapitalConstants.BuildingId.ALTAR_ANOTHER)
        if altar then
            altar:SetHighlight(CapitalMgr.data.hasFreeAnotherSacrifice)
        end
    end
end

function CapitalMgr.RecvTownHallTaskData(data)
    CapitalMgr.data.hasTownHallTask = data["hasTaskNum"]

    if CapitalMgr.isStarted then
        local townHall = CapitalMgr.stage:GetBuildingItem(CapitalConstants.BuildingId.TOWNHALL)
        if townHall then
            townHall:SetHighlight(CapitalMgr.data.hasTownHallTask)
        end
    end
end

function CapitalMgr.RecvEmperorCityChallengeTimeData(data)
    CapitalMgr.data.hasEmperorCityChallengeTime = data["hasChallengeTime"]

    if CapitalMgr.isStarted then
        local gate = CapitalMgr.stage:GetBuildingItem(CapitalConstants.BuildingId.GATE)
        if gate then
            gate:SetHighlight(CapitalMgr.data.hasEmperorCityChallengeTime)
        end
    end
end

--设置地图是否可以移动
function CapitalMgr.SetMapMovable(state)
    CapitalMgr.moveable = state
end

--设置建筑红点state(1.科技 2.酒馆 3.皇城 4.议政厅)
function CapitalMgr.SetRedPointState()
    if nil == CapitalMgr.stage then return end
    for k,buildId in pairs(RedPointZhuCheng) do
        local buildItem = CapitalMgr.stage:GetBuildingItem(buildId)
        if nil ~= buildItem then
            buildItem:SetState(RedPointMgr.GetBuildState(buildId))
        end
    end
end

function CapitalMgr.GetBuildingOperationBtn(btnName)
    if CapitalMgr.stage.buildingOperationWidget then
        return CapitalMgr.stage.buildingOperationWidget:GetBuildingOperationBtn(btnName)
    end

    return nil
end

function CapitalMgr.GetBuildingUI(buildingId)
    return CapitalMgr.buildingUIs[buildingId]
end

function CapitalMgr.PreLoadNum()
    return 2
end

function CapitalMgr.PreLoad(first)
    if first then
        CapitalMgr.preLoadStep = 0
    
    else
        if 0 == CapitalMgr.preLoadStep then
            wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/Frame/buildings.plist")
        
        elseif 1 == CapitalMgr.preLoadStep then
            CapitalMgr.buildingUIs = {}
            for buildingId, config in pairs(CapitalConfig.buildings) do
                if config.ui then
                    CapitalMgr.buildingUIs[buildingId] = wolf.UnitUIMgr:CreateUITemplate(config.ui)
                    CapitalMgr.buildingUIs[buildingId]:NotReleaseByParent()
                end
            end
        end

        CapitalMgr.preLoadStep = CapitalMgr.preLoadStep + 1
    end

    return CapitalMgr.preLoadStep
end

function CapitalMgr.PreLoadFree()
    for buildingId, ui in pairs(CapitalMgr.buildingUIs) do
        ui:UnActive()
    end
    CapitalMgr.buildingUIs = nil

    wolf.FrameMgr:GetInstance():RemoveFile("Data/Art/Frame/buildings.plist")
end