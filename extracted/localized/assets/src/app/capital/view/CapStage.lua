local CapStage = class("CapStage")

function CapStage:ctor()
    self.root = wolf.UnitUIMgr:GetUINode(CapitalMgr.layout, "Layout_capital_scene/Image_stage_container")
    self.rootScale = self.root:GetWorldScale()
    self.layerBuilding = wolf.UnitUIMgr:GetUINode(self.root, "Panel_building")
    self.layerBuildingUI = wolf.UnitUIMgr:GetUINode(self.root, "Panel_building_ui")

    self.mask = wolf.UnitUIMgr:GetUINode(CapitalMgr.layout, "Layout_mask/Panel_mask")
    self.mask.btn = wolf.UnitUIMgr:GetUINode(self.mask, "btn")
    self.mask.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        UITitle.CloseTitle()
    end)
    self.mask:Hide()

    self.buildingItems = {}

    self.buildingIdFocused = CapitalConstants.BuildingId.NONE

    self.stageWidth = self.root:GetRect().w
    self.stageHeight = self.root:GetRect().h
    self.stageScale = self.root:GetWorldScale()
end

function CapStage:Start()
    local function callback(type, pos)
        if TouchType.Touch_Push == type then
            self:OnStagePress_(pos)
        elseif TouchType.Touch_Release == type then
            self:OnStageClick_(pos)
        end
    end

    TouchMgr.SetContainer(self.root, callback)

    MainUI.Hide(false)
    CapitalMgr.stageUI:Hide(false)

    if GuideMgr.IsFirstToCapital() then
        local palacePos = self:GetBuildingPosition(CapitalConstants.BuildingId.PALACE)
        local targetPos = cc.pSub(cc.p(wolf.SystemData:GetDefaultScreenW() / 2, wolf.SystemData:GetDefaultScreenH() / 2), palacePos)
        TouchMgr.LimitMovePos(targetPos)

        local scaleW = wolf.SystemData:GetScreenW() / self.stageWidth / wolf.SystemData:GetScaleMin()
        local scaleH = wolf.SystemData:GetScreenH() / self.stageHeight / wolf.SystemData:GetScaleMin()
        local scale, x
        if scaleW > scaleH then
            scale = scaleW
            x = 0
        else
            scale = scaleH
            x = (wolf.SystemData:GetScreenW() / wolf.SystemData:GetScaleMin() - self.stageWidth * scale)
        end

        self.root:SetLocalScale(cc.p(scale, scale))
        self.root:SetLocalPos(cc.p(x, 0))
    
    else
        local altarPos = self:GetBuildingPosition(CapitalConstants.BuildingId.ALTAR)
        local targetPos = cc.pSub(cc.p(wolf.SystemData:GetDefaultScreenW() / 2, wolf.SystemData:GetDefaultScreenH() / 2), altarPos)
        TouchMgr.LimitMovePos(targetPos)

        self.root:SetLocalPos(targetPos)
    end
end

function CapStage:Over()
    if self.buildingOperationWidget then
        self.buildingOperationWidget:Over(false)
        self.buildingOperationWidget = nil
    end

    self:DisposeBuildings_()

    TouchMgr.Over()
end

-----------------------------------------------

function CapStage:PlayEnter()
    local function OnAnimationOver()
        GuideMgr.CheckShow()

        MainUI.Show(true)
        CapitalMgr.stageUI:Show(true)

        TouchMgr.Start()
    end

    if GuideMgr.IsFirstToCapital() then
        local palacePos = self:GetBuildingPosition(CapitalConstants.BuildingId.PALACE)
        local targetPos = cc.pSub(cc.p(wolf.SystemData:GetDefaultScreenW() / 2, wolf.SystemData:GetDefaultScreenH() / 2), palacePos)
        TouchMgr.LimitMovePos(targetPos)
        local duration = 2.5
        local moveTo = wolf.DoMoveTo:Create(duration, targetPos)
        local scaleTo = wolf.DoScaleTo:Create(duration, 1)
        local spawn = wolf.DoSpawn:Create(moveTo, scaleTo)
        local ease = wolf.DoEaseInOut:Create(spawn, 2)
        ease:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
            StoryMgr.Show(10171, OnAnimationOver)
        end)
        
        self.root:RunAction(ease)

    else
        OnAnimationOver()
    end
end

-----------------------------------------------

function CapStage:TouchPress(x, y)
    TouchMgr.TouchPress(x, y)
end

function CapStage:TouchRelease(x, y)
    TouchMgr.TouchRelease(x, y)
end

function CapStage:TouchMove(x, y)
    TouchMgr.TouchMove(x, y)
end

function CapStage:Update(delta)
    TouchMgr.Update(delta)
end

-----------------------------------------------

function CapStage:CreateBuildings()
    for buildingId, _ in pairs(CapitalMgr.data.buildings) do
        local buildingItem
        if CapitalConstants.BuildingId.DRILL_GROUND == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.DrillGround").new(buildingId)
        elseif CapitalConstants.BuildingId.QUESTION == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.Question").new(buildingId)
        elseif CapitalConstants.BuildingId.ALTAR == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.Altar").new(buildingId)
        elseif CapitalConstants.BuildingId.COUNTRY_HALL == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.CountryHall").new(buildingId)
        elseif CapitalConstants.BuildingId.TAVERN == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.Tavern").new(buildingId)
        elseif CapitalConstants.BuildingId.TOWNHALL == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.TownHall").new(buildingId)
        elseif CapitalConstants.BuildingId.SMITHY == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.Smithy").new(buildingId)
        elseif CapitalConstants.BuildingId.INSTITUTE == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.Institute").new(buildingId)
        elseif CapitalConstants.BuildingId.EMPEROR_CITY == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.EmperorCity").new(buildingId)
        elseif CapitalConstants.BuildingId.BLACKMARKET == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.BlackMarket").new(buildingId)
        elseif CapitalConstants.BuildingId.SHOP == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.Shop").new(buildingId)
        elseif CapitalConstants.BuildingId.GEM_WORKSHOP == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.GemWorkshop").new(buildingId)
        elseif CapitalConstants.BuildingId.RANKING_LIST == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.RankingList").new(buildingId)
        elseif CapitalConstants.BuildingId.HILL == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.Hill").new(buildingId)
        elseif CapitalConstants.BuildingId.GOLDEN_HEROS_TOWER == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.GoldenHerosTower").new(buildingId)
        elseif CapitalConstants.BuildingId.ALTAR_ANOTHER == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.AltarAnother").new(buildingId)
        elseif CapitalConstants.BuildingId.HERO_STARS_TEMPLE == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.HeroStarsTemple").new(buildingId)
        elseif CapitalConstants.BuildingId.FARM == buildingId
            or (buildingId >= CapitalConstants.BuildingId.HOUSE_1 and buildingId <= CapitalConstants.BuildingId.HOUSE_4)
            or (buildingId >= CapitalConstants.BuildingId.TRAINING_GROUND_1 and buildingId <= CapitalConstants.BuildingId.TRAINING_GROUND_4)
            or (buildingId >= CapitalConstants.BuildingId.LOGGING_CAMP_1 and buildingId <= CapitalConstants.BuildingId.LOGGING_CAMP_4)
        then
            buildingItem = (require "src.app.capital.view.buildings.CapResBuildingItem").new(buildingId)
        elseif CapitalConstants.BuildingId.FINAL_GOD_HEROS_TOWER == buildingId then
            buildingItem = (require "src.app.capital.view.buildings.FinalGodHerosTower").new(buildingId)
        else
            buildingItem = (require "src.app.capital.view.buildings.CapBuildingItem").new(buildingId)
        end

        buildingItem:UpdateState(false, false, false)
        self.buildingItems[buildingId] = buildingItem

        if buildingItem.buildingNode then
            self.layerBuilding:AddChild(buildingItem.buildingNode)
        end
        if buildingItem.uiNode then
            self.layerBuildingUI:AddChild(buildingItem.uiNode)
        end
    end

    UIHelper.SortChildrenByY(self.layerBuilding)
    UIHelper.SortChildrenByY(self.layerBuildingUI)  
end

function CapStage:DisposeBuildings_()
    for buildingId, buildingItem in pairs(self.buildingItems) do
        buildingItem:Dispose()
    end
    self.buildingItems = {}
end

-----------------------------------------------

function CapStage:GetBuildingItem(buildingId, rightMode)
    return self.buildingItems[buildingId]
end

function CapStage:FocusBuilding(buildingId, rightMode)
    if CapitalConstants.BuildingId.NONE ~= self.buildingIdFocused then return end

    self.posBeforeFocus = self.root:GetLocalPos()

    local duration = 0.4
    local scaleTo = 1.5

    local scaleCur = self.root:GetLocalScale().x
    self.root:SetLocalScale(cc.p(scaleTo, scaleTo))

    local focus = wolf.UnitUIMgr:GetUINode(self.mask, "Panel_focus")
    local point = wolf.UnitUIMgr:GetUINode(focus, "building_pos")

    if rightMode then
        focus:SetLocalPos(cc.p(wolf.SystemData:GetDefaultScreenW() - 112 - focus:GetSize().x, 148))
    else
        focus:SetLocalPos(cc.p(112, 148))
    end


    local pos = self.root:PosWorld2Local(point:PosParent2World(point:GetLocalPos()))

    local posDelta = cc.pMul(cc.pSub(pos, self:GetBuildingPosition(buildingId)), scaleTo)
    self.root:SetLocalScale(cc.p(scaleCur, scaleCur))

    if nil ~= self.actionRoot then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.actionRoot)
        self.actionRoot = nil
    end

    local function ClearActionRef()
        self.actionRoot = nil
    end

    local moveAction = wolf.DoMoveBy:Create(duration, posDelta)
    local scaleAction = wolf.DoScaleTo:Create(duration, scaleTo)
    local easeMoveAction = wolf.DoEaseInOut:Create(moveAction, 2)
    local easeScaleAction = wolf.DoEaseInOut:Create(scaleAction, 2)

    self.actionRoot = wolf.DoSpawn:Create(easeMoveAction, easeScaleAction)

    self.actionRoot:AddEventLua(Evt.Evt_Core_DoAction_Over, ClearActionRef)
    self.root:RunAction(self.actionRoot)

    self.mask:PlayShow()

    self.buildingIdFocused = buildingId

    PageMgr.SetMgrStartArags("CapitalMgr", Common.Pack(self.buildingIdFocused))
end

function CapStage:UnFocusBuilding()
    if CapitalConstants.BuildingId.NONE == self.buildingIdFocused then return end

    local duration = 0.4

    if nil ~= self.actionRoot then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.actionRoot)
        self.actionRoot = nil
    end

    local function ClearActionRef()
        self.actionRoot = nil
    end

    local moveAction = wolf.DoMoveTo:Create(duration, self.posBeforeFocus)
    local scaleAction = wolf.DoScaleTo:Create(duration, 1)
    local easeMoveAction = wolf.DoEaseInOut:Create(moveAction, 2)
    local easeScaleAction = wolf.DoEaseInOut:Create(scaleAction, 2)

    self.actionRoot = wolf.DoSpawn:Create(easeMoveAction, easeScaleAction)

    self.actionRoot:AddEventLua(Evt.Evt_Core_DoAction_Over, ClearActionRef)
    self.root:RunAction(self.actionRoot)

    self.posBeforeFocus = nil

    self.mask:PlayHide()

    self.buildingIdFocused = CapitalConstants.BuildingId.NONE

    PageMgr.SetMgrStartArags("CapitalMgr", Common.Pack(self.buildingIdFocused))
end

function CapStage:GetBuildingNode(buildingId)
    return wolf.UnitUIMgr:GetUINode(self.root, tostring(buildingId))
end

function CapStage:GetBuildingRect(buildingId)
    local rectNode = wolf.UnitUIMgr:GetUINode(self.root, tostring(buildingId) .. "_rect")
    local rect = rectNode:GetRect()
    local pos = rectNode:GetLocalPos()
    rect.x = pos.x
    rect.y = pos.y
    return rect
end

function CapStage:GetBuildingPosition(buildingId)
    local rectNode = wolf.UnitUIMgr:GetUINode(self.root, tostring(buildingId) .. "_rect")
    local pos = rectNode:GetLocalPos()
    pos.x = pos.x + rectNode:GetSize().x / 2
    pos.y = pos.y + rectNode:GetSize().y / 2
    return pos
end

function CapStage:MoveToBuilding(buildingId, showOperation, duration, callback)
    if nil == duration then duration = 0.4 end

    local buildingPos = self:GetBuildingPosition(buildingId)
    local centerPos = cc.p(wolf.SystemData:GetScreenW() / wolf.SystemData:GetScaleMin() / 2, wolf.SystemData:GetScreenH() / wolf.SystemData:GetScaleMin() / 2)
    local targetPos = cc.pSub(centerPos, buildingPos)

    TouchMgr.LimitMovePos(targetPos)

    if CapitalConstants.BuildingId.NONE ~= self.buildingIdFocused then
        self.posBeforeFocus = targetPos
        self:UnFocusBuilding()

    else
        if self.actionRoot then
            wolf.DoActionMgr:GetInstance():RemoveAction(self.actionRoot)
            self.actionRoot = nil
        end

        local function ClearActionRef()
            self.actionRoot = nil
            if callback then callback() end
        end
        
        local moveAction = wolf.DoMoveTo:Create(duration, targetPos)
        local scaleAction = wolf.DoScaleTo:Create(duration, 1)
        local easeMoveAction = wolf.DoEaseInOut:Create(moveAction, 2)
        local easeScaleAction = wolf.DoEaseInOut:Create(scaleAction, 2)

        self.actionRoot = wolf.DoSpawn:Create(easeMoveAction, easeScaleAction)

        self.actionRoot:AddEventLua(Evt.Evt_Core_DoAction_Over, ClearActionRef)
        self.root:RunAction(self.actionRoot)
    end

    if showOperation then
        if self.showOperationDelayAction then
            wolf.DoActionMgr:GetInstance():RemoveAction(self.showOperationDelayAction)
            self.showOperationDelayAction = nil
        end

        local function DoShowOperation()
            self:ShowBuildingOperation(buildingId)
            self.showOperationDelayAction = nil
        end

        self.showOperationDelayAction = wolf.DoDelayTime:Create(duration / 2)
        self.showOperationDelayAction:AddEventLua(Evt.Evt_Core_DoAction_Over, DoShowOperation)
        self.root:RunAction(self.showOperationDelayAction)
    end
end

function CapStage:RefreshBuildingOperation(buildingId)
    if self.buildingOperationWidget and self.buildingOperationWidget:GetBuildingId() == buildingId then
        self.buildingOperationWidget:Refresh()
    end
end

-----------------------------------------------

function CapStage:GetBuildingItemWithPos_(pos)
    for buildingId, buildingItem in pairs(self.buildingItems) do
        if  CapitalMgr.data.buildings[buildingId].visible and
            pos.x > buildingItem.rect.x and
            pos.x < buildingItem.rect.x + buildingItem.rect.w and
            pos.y > buildingItem.rect.y and
            pos.y < buildingItem.rect.y + buildingItem.rect.h
        then
            return buildingItem
        end
    end
    return nil
end

function CapStage:OnStagePress_(pos)
    local buildingItem = self:GetBuildingItemWithPos_(pos)

    if buildingItem then
        buildingItem:OnPress()
    end
end

function CapStage:OnStageClick_(pos)
    local buildingItem = self:GetBuildingItemWithPos_(pos)

    if buildingItem then
        if self:IsBuildingNearOrOutOfBorder_(buildingItem.buildingId) then
            self:MoveToBuilding(buildingItem.buildingId)
        end

        if CapitalConstants.BuildingState.LOCKED ~= CapitalMgr.data.buildings[buildingItem.buildingId].state then
            buildingItem:OnClick()
        else
            buildingItem:OnClickOfLocked()
        end
    
    else
        if self.buildingOperationWidget and self.buildingOperationWidget:IsStarted() then
            self.buildingOperationWidget:Over()
        end
    end
end

-----------------------------------------------

function CapStage:ShowBuildingOperation(buildingId)
    if not self.buildingOperationWidget then
        self.buildingOperationWidget = (require "src.app.capital.view.CapBuildingOperation").new()
    end
    if not self.buildingOperationWidget:IsStarted() then
        self.buildingOperationWidget:Start(buildingId)
    else
        self.buildingOperationWidget:ChangeBuilding(buildingId)
    end
end

function CapStage:IsBuildingNearOrOutOfBorder_(buildingId)
    local pos = self:GetBuildingPosition(buildingId)
    local posRelativeToBorder = cc.pAdd(cc.p(pos.x / self.root:GetLocalScale().x, pos.y / self.root:GetLocalScale().y), self.root:GetLocalPos())

    local BORDER_W = 200
    local BORDER_H = 200
    if  posRelativeToBorder.x >= BORDER_W and posRelativeToBorder.x <= wolf.SystemData:GetScreenW() / wolf.SystemData:GetScaleMin() - BORDER_W and
        posRelativeToBorder.y >= BORDER_H and posRelativeToBorder.y <= wolf.SystemData:GetScreenH() / wolf.SystemData:GetScaleMin() - BORDER_H
    then
        return false
    end

    return true
end

function CapStage:GetBuildingRectWithClickFunc(buildingId)
    local rectNode = wolf.UnitUIMgr:GetUINode(self.root, tostring(buildingId) .. "_rect")
    local rect = rectNode:GetAABBRect()
    local building = self:GetBuildingItem(buildingId)
    local func = function() building:OnClick() end
    return rect, func
end

return CapStage