local DrillGround = class("DrillGround", require "src.app.capital.view.buildings.CapBuildingItem")

function DrillGround:ctor(buildingId)
    self.super.ctor(self, buildingId)

    self.heroDialogNode = wolf.UnitUIMgr:CreateUITemplate("capital_building_ui_drill_ground")
    self.heroDialogNode.lblContent = wolf.UnitUIMgr:GetUINode(self.heroDialogNode, "dialog/text")
    self.heroDialogNode.uiHeroPic = wolf.UnitUIMgr:GetUINode(self.heroDialogNode, "heroPic")

    CapitalMgr.stage.layerBuildingUI:AddChild(self.heroDialogNode)
    self.heroDialogNode:Hide()

    self.showDialogTimer = wolf.TimerMgr:GetInstance():CreateTimer(function()
        self:ShowDialog()
    end, 20, false)
    self.hideDialogTimer = nil
end

function DrillGround:Dispose()
    if self.showDialogTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.showDialogTimer)
        self.showDialogTimer = nil
    end

    if self.hideDialogTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.hideDialogTimer)
        self.hideDialogTimer = nil
    end

    self.heroDialogNode:UnActive()
    self.heroDialogNode = nil

    self.super.Dispose(self)
end

function DrillGround:UpdateState()
    self.buildingNode:ClearChild()

    self.heros = {}
    
    local x
    local y
    local rotation = math.rad(135)
    local mat_rotation = {math.cos(rotation), -math.sin(rotation), math.sin(rotation), math.cos(rotation)}
    local scaleX = 0.6
    local scaleY = 0.3
    local mat_scale = {scaleX, 0, 0, scaleY}

    local troopPoses = {
        cc.p(-300, 300),    cc.p(0, 300),   cc.p(300, 300),
        cc.p(-300, 0),      cc.p(0, 0),     cc.p(300, 0),
        cc.p(-300, -300),   cc.p(0, -300),  cc.p(300, -300)
    }
    for _, pos in pairs(troopPoses) do
        x = mat_rotation[1] * pos.x + mat_rotation[2] * pos.y
        y = mat_rotation[3] * pos.x + mat_rotation[4] * pos.y
        pos.x = x
        pos.y = y
        x = mat_scale[1] * pos.x + mat_scale[2] * pos.y
        y = mat_scale[3] * pos.x + mat_scale[4] * pos.y
        pos.x = x
        pos.y = y
    end

    for i, army in pairs(CapitalMgr.data.armies) do
        for j, troop in pairs(army) do
            if nil ~= troop.heroPic then
                local troopNode = display.newNode()
                
                local formation = table.deepCopy(BattleConfig.GetTroopFormation(troop.soldierId, nil, BattleConstants.Side.ATT))
                for m = 1, #formation do
                    x = (mat_rotation[1] * formation[m].x + mat_rotation[2] * formation[m].y)
                    y = (mat_rotation[3] * formation[m].x + mat_rotation[4] * formation[m].y)
                    formation[m].x = x
                    formation[m].y = y
                    x = (mat_scale[1] * formation[m].x + mat_scale[2] * formation[m].y)
                    y = (mat_scale[3] * formation[m].x + mat_scale[4] * formation[m].y)
                    formation[m].x = x
                    formation[m].y = y
                end

                local hero = display.newAction()
                troopNode:AddChild(hero)
                if false == hero:SetFileInfo("Data/Art/Action/role/hero_world/" .. troop.heroPic .. ".action") then
                    hero:SetFileInfo("Data/Art/Action/role/hero/machao.action")
                end
                hero:SetAction("idle_5")
                hero:SetLocalPos(formation[1])
                hero:SetLocalScale(0.8)
                hero:Play()

                table.insert(self.heros, {hero, troop})

                for m = 2, #formation do
                    local soldier = display.newAction()
                    troopNode:AddChild(soldier)
                    if false == soldier:SetFileInfo("Data/Art/Action/role/soldier/" .. troop.soldierAction .. ".action") then
                        soldier:SetFileInfo("Data/Art/Action/role/soldier/gongjianbing.action")
                    end
                    soldier:SetAction("idle_5")
                    soldier:SetLocalPos(formation[m])
                    soldier:SetLocalScale(0.5)
                    soldier:Play()
                end

                troopNode:SetLocalPos(troopPoses[(i - 1) * 3 + j])

                UIHelper.SortChildrenByY(troopNode)

                self.buildingNode:AddChild(troopNode)
            end
        end
    end

    UIHelper.SortChildrenByY(self.buildingNode)
end

function DrillGround:ShowDialog()
    if self.hideDialogTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.hideDialogTimer)
        self.hideDialogTimer = nil
    end

    if #self.heros > 0 then
        self.hideDialogTimer = wolf.TimerMgr:GetInstance():CreateTimer(function()
            self:HideDialog()
        end, 8, true)

        local idx = math.random(1, #self.heros)
        self.heroDialogNode:SetWorldPos(cc.pAdd(self.heros[idx][1]:GetWorldPos(), cc.p(0, 100 * wolf.SystemData:GetScaleY())))

        local heroPic = UIicon.CreateItemData()
        heroPic.mode = 1
        heroPic.type = 9
        heroPic.quality = self.heros[idx][2].aptitude
        heroPic.pic = self.heros[idx][2].heroPic
        heroPic.btn = true
        UIicon.SetItem(self.heroDialogNode.uiHeroPic, heroPic, function()
            self:HideDialog()
        end)

        local content = wolf.TranslateMgr:GetInstance():GetText(self.heros[idx][2].heroPic .. "_" .. math.random(1, 3))
        self.heroDialogNode.lblContent:SetTextStr(Utils.GenerateHtmlStr({content, "new_common2_24"}))

        self.heroDialogNode:Show()
    end
end

function DrillGround:HideDialog()
    self.heroDialogNode:Hide()

    if self.hideDialogTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.hideDialogTimer)
        self.hideDialogTimer = nil
    end
end

return DrillGround