StoryBattleUI = StoryBattleUI or {}

function StoryBattleUI.Start(layout)
    StoryBattleUI.layout = layout

    StoryBattleUI.pnlOperation = wolf.UnitUIMgr:GetUINode(StoryBattleUI.layout, "Layout_operation/Panel_operation")
    StoryBattleUI.pnlOperation.btnWatchBattle = wolf.UnitUIMgr:GetUINode(StoryBattleUI.pnlOperation, "watch_battle")
    StoryBattleUI.pnlOperation:Hide()

    StoryBattleUI.panelFrozen = wolf.UnitUIMgr:GetUINode(StoryBattleUI.layout, "Layout_frozen/Image")
    StoryBattleUI.panelFrozen:Hide()
end

function StoryBattleUI.End()
    StoryBattleUI.pnlOperation = nil

    StoryBattleUI.panelFrozen = nil

    StoryBattleUI.layout = nil
end

function StoryBattleUI.UpdateBattleInfo()
end

function StoryBattleUI.ShowOperation(watchBattleFunc, callback)
    StoryBattleUI.pnlOperation:BreakPlay()

    if nil ~= callback then
        local function OnShowOver()
            StoryBattleUI.pnlOperation:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
            StoryBattleUI.pnlOperation:RemoveEventLua(Evt.Evt_Core_UI_Show_Break)

            callback()
        end
        
        StoryBattleUI.pnlOperation:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
        StoryBattleUI.pnlOperation:AddEventLua(Evt.Evt_Core_UI_Show_Break, OnShowOver)
    end

    StoryBattleUI.pnlOperation:PlayShow()
    AudioMgr.PlaySound("story_start/4")

    if nil ~= watchBattleFunc then
        StoryBattleUI.pnlOperation.btnWatchBattle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, watchBattleFunc)
    else
        StoryBattleUI.pnlOperation.btnWatchBattle:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    end
end

function StoryBattleUI.PlayFrozen(duration)
    StoryBattleUI.panelFrozen:Hide()
    StoryBattleUI.panelFrozen:Show()

    StoryBattleUI.panelFrozen:RemoveAllAction()
    local delay = wolf.DoDelayTime:Create(duration / BattleMgrCur.GetBattleRatio())
    delay:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        StoryBattleUI.panelFrozen:PlayHide()
    end)
    StoryBattleUI.panelFrozen:RunAction(delay)
end