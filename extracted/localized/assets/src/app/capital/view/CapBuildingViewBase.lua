local CapBuildingViewBase = class("CapBuildingViewBase")

function CapBuildingViewBase:ctor()
    self.buildingId = CapitalConstants.BuildingId.NONE
    self.root = nil
    self.rightMode = false
end

function CapBuildingViewBase:Start(buildingId)
    self.buildingId = buildingId

    MainUI.Hide(true)

    self.rightMode = CapitalConfig.buildings[buildingId].right_mode
    CapitalMgr.stage:FocusBuilding(buildingId, self.rightMode)

    assert(self.root)
    self.uiPoses = {}
    for i = 1, self.root:GetChildNum() do
        table.insert(self.uiPoses, {self.root:GetChildAt(i - 1), self.root:GetChildAt(i - 1):GetLocalPos()})
    end

    for _, uiPos in pairs(self.uiPoses) do
        if self.rightMode then
            uiPos[1]:SetLocalPos(cc.p(wolf.SystemData:GetDefaultScreenW() - uiPos[1]:GetSize().x - uiPos[2].x, uiPos[2].y))
        end
    end
end

function CapBuildingViewBase:Over()
    self.buildingId = CapitalConstants.BuildingId.NONE

    CapitalMgr.stage:UnFocusBuilding()
    MainUI.Show(true)

    if self.rightMode then
        for _, uiPos in pairs(self.uiPoses) do
            uiPos[1]:SetLocalPos(uiPos[2])
        end
    end
end

function CapBuildingViewBase:Refresh()
    
end

return CapBuildingViewBase