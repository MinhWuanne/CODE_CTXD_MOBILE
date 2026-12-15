CityBattleUI = CityBattleUI or {}

function CityBattleUI.Start(layout)
    CityBattleUI.layout = layout

    CityBattleUI.lblCityName =  wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_top/info/city_name")
    CityBattleUI.containerAttNum = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_top/container_att_num")
    CityBattleUI.containerDefNum = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_top/container_def_num")

    CityBattleUI.pnlAttTip = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_top/att_tip")
    CityBattleUI.pnlDefTip = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_top/def_tip")
    CityBattleUI.pnlAttTip:Hide()
    CityBattleUI.pnlDefTip:Hide()

    CityBattleUI.hideBattleTipDelayCalls = {}

    CityBattleUI.pnlPeace = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_peace/Panel_peace")

    CityBattleUI.panelQueueAtt = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_army_queue_att/army_queue_att")
    CityBattleUI.panelQueueDef = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_army_queue_def/army_queue_def")
    CityBattleUI.queueAttUI = (require "src.app.battleMacro.specificBattle.cityBattle.CityBattleQueueUI").new(CityBattleUI.panelQueueAtt, BattleConstants.Side.ATT)
    CityBattleUI.queueDefUI = (require "src.app.battleMacro.specificBattle.cityBattle.CityBattleQueueUI").new(CityBattleUI.panelQueueDef, BattleConstants.Side.DEF)
    CityBattleUI.queueAttUI:Hide()
    CityBattleUI.queueDefUI:Hide()

    CityBattleUI.btnCloseQueues = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_close_queues/btn")
    CityBattleUI.btnCloseQueues:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, CityBattleUI.CloseQueues)
    CityBattleUI.btnCloseQueues:Hide()

    local pnlOccupyCD = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_occupy_cd/battle_occupy_cd")
    CityBattleUI.occupyCDUI = (require "src.app.battle.ui.OccupyCDUI").new(pnlOccupyCD)

    local watchBtn = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_operation/watch_battle")
    watchBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if BattleConstants.BMCityState.FIGHT ~= BattleMacroMgr.scheduler.cityState then
            MessageInfo.ShowMsgError("city_battle_peace_msg")
        else
            BattleMacroMgr.WatchBattle(BattleMacroMgr.scheduler.battleId)
        end
    end)

    local queueBtn = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_operation/queue")
    queueBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, CityBattleUI.OpenQueues)

    local orderBtn = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_operation/order")
    orderBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        -- CityBattleUI.OpenOrders()
        WTokenMgr.ShowTokenMenu2(orderBtn:GetWorldPos())
    end)

    local btnClose = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_close/close")
    btnClose:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseMgr)

    local networkBtn = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_operation/Btn_Test1")
    networkBtn:SetStatus(1)
    networkBtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function() BattleMacroMgr.net = false ChatMgr.Trace("net off") end)
    networkBtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function() BattleMacroMgr.net = true ChatMgr.Trace("net on") end)

    CityBattleUI.pnlTroopTip = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_operation/troop_tip")
    CityBattleUI.pnlTroopTip.lblText = wolf.UnitUIMgr:GetUINode(CityBattleUI.pnlTroopTip, "text")
    CityBattleUI.pnlTroopTip:Hide()

    BattleMacroMgr.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, CityBattleUI.OnQueueNumChanged_)
end

function CityBattleUI.End()
    CityBattleUI.lblCityName = nil
    CityBattleUI.containerAttNum = nil
    CityBattleUI.containerDefNum = nil

    for side, delayCall in pairs(CityBattleUI.hideBattleTipDelayCalls) do
        DelayCallMgr.CancelDelayCall(delayCall)
    end
    CityBattleUI.hideBattleTipDelayCalls = nil

    CityBattleUI.pnlAttTip = nil
    CityBattleUI.pnlDefTip = nil

    CityBattleUI.pnlPeace = nil

    CityBattleUI.queueAttUI:Dispose()
    CityBattleUI.queueDefUI:Dispose()
    CityBattleUI.queueAttUI = nil
    CityBattleUI.queueDefUI = nil
    CityBattleUI.panelQueueAtt = nil
    CityBattleUI.panelQueueDef = nil

    if nil ~= CityBattleUI.hideTroopTipDelayCall then
        DelayCallMgr.CancelDelayCall(CityBattleUI.hideTroopTipDelayCall)
        CityBattleUI.hideTroopTipDelayCall = nil
    end

    CityBattleUI.pnlTroopTip = nil

    CityBattleUI.occupyCDUI:Dispose()
    CityBattleUI.occupyCDUI = nil

    CityBattleUI.layout = nil

    BattleMacroMgr.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, CityBattleUI.OnQueueNumChanged_)
end

function CityBattleUI.Update(delta)
    if CityBattleUI.occupyCDUI:IsStarted() then
        CityBattleUI.occupyCDUI:Update(delta)
    end
end

function CityBattleUI.UpdateBattleInfo()
    CityBattleUI.lblCityName:SetTextStr(BattleMacroMgr.scheduler.cityName)
    
    if BattleConstants.BMCityState.PEACE == BattleMacroMgr.scheduler.cityState then
        CityBattleUI.pnlPeace:Show()
    else
        CityBattleUI.pnlPeace:Hide()
    end
end

function CityBattleUI.OnQueueNumChanged_(_, sides)
    for _, side in pairs(sides) do
        CityBattleUI.UpdateQueueNum(side)
    end
end

function CityBattleUI.UpdateQueueNum(side)
    local containerNum
    if BattleConstants.Side.ATT == side then
        containerNum = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_top/container_att_num")
    elseif BattleConstants.Side.DEF == side then
        containerNum = wolf.UnitUIMgr:GetUINode(CityBattleUI.layout, "Layout_top/container_def_num")
    end

    if BattleConstants.BMCityState.FIGHT == BattleMacroMgr.scheduler.cityState or BattleConstants.BMCityState.WAIT == BattleMacroMgr.scheduler.cityState then
        containerNum:SetIndex(table.nums(BattleMacroMgr.scheduler.forceMap[side].forces))
    else
        containerNum:SetIndex(0)
    end

    if 0 ~= containerNum:GetIndex() then
        local i = 1
        for force, num in pairs(BattleMacroMgr.scheduler.forceMap[side].forces) do
            local imgCamp = wolf.UnitUIMgr:GetUINode(containerNum:GetCurControl(), "camp_" .. i)
            imgCamp:SetImageInfo(Utils.GetForceIcon(force))
            local lblNum = wolf.UnitUIMgr:GetUINode(containerNum:GetCurControl(), "num_" .. i)
            lblNum:SetTextStr(num)
            i = i + 1
        end
    end
end

function CityBattleUI.OpenQueues()
    CityBattleUI.queueAttUI:Show()
    CityBattleUI.queueDefUI:Show()
    CityBattleUI.btnCloseQueues:Show()
end

function CityBattleUI.OpenOrders()
    MessageInfo.ShowMsgError("city_battle_no_order")
end

function CityBattleUI.CloseQueues()
    CityBattleUI.queueAttUI:Hide()
    CityBattleUI.queueDefUI:Hide()
    CityBattleUI.btnCloseQueues:Hide()
end

function CityBattleUI.ShowOccupyCD(cd, cdLeft, playerInfo)
    CityBattleUI.occupyCDUI:Start(cd, cdLeft, playerInfo)
end

function CityBattleUI.HideOccupyCD()
    CityBattleUI.occupyCDUI:Over()
end

function CityBattleUI.ShowResult(resultData, callback)
    PageMgr.OpenView("src.app.battle.ui.WorldBattleResultUI", Common.Pack(resultData, callback))
end

function CityBattleUI.ShowTroopFriendTip(side, armyName, tip)
    if nil ~= CityBattleUI.hideTroopTipDelayCall then
        DelayCallMgr.CancelDelayCall(CityBattleUI.hideTroopTipDelayCall)
        CityBattleUI.hideTroopTipDelayCall = nil
    end

    CityBattleUI.pnlTroopTip:Hide()
    CityBattleUI.pnlTroopTip.lblText:SetTextStr(Utils.GenerateHtmlStr({armyName, "new_common2_24"}, {"hero_formation_army", "new_common2_24"}, {tip, "new_common2_24"}))
    CityBattleUI.pnlTroopTip:PlayShow()

    CityBattleUI.hideTroopTipDelayCall = DelayCallMgr.DelayCall(function() CityBattleUI.pnlTroopTip:PlayHide() end, 2)
end

function CityBattleUI.ShowBattleTip(side)
    if nil ~= CityBattleUI.hideBattleTipDelayCalls[side] then
        DelayCallMgr.CancelDelayCall(CityBattleUI.hideBattleTipDelayCalls[side])
        CityBattleUI.hideBattleTipDelayCalls[side] = nil
    end

    local ui
    if BattleConstants.Side.ATT == side then
        ui = CityBattleUI.pnlAttTip
    elseif BattleConstants.Side.DEF == side then
        ui = CityBattleUI.pnlDefTip
    end

    ui:Hide()
    ui:PlayShow()

    CityBattleUI.hideBattleTipDelayCalls[side] = DelayCallMgr.DelayCall(function() ui:PlayHide() end, 3)
end

function CityBattleUI.Test()
--    ChatMgr.SendGMCommand("#move " .. BattleMacroMgr.scheduler.cityId)
--    Network.Send_B("duel", {armyId = 1})
--    Network.Send_B("duel", {armyId = 2})
--    Network.Send_B("duel", {armyId = 3})
--    BattleMacroMgr.AppResume()
end