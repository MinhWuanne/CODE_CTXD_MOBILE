local BattleScene = class("BattleScene", cc.load("mvc").ViewBase)

function BattleScene:onCreate()
    
end

function BattleScene:onEnter()
    BattleMgr.BeforeEnterScene()

    PageMgr.OpenMainMgr("BattleMgr")
end

function BattleScene:onEnterTransitionFinish()
    DelayCallMgr.DelayCall(function()
        BattleMgr.OnSceneEnterTransitionFinish()
    end, DelayCallMgr.NEXT_FRAME)
end

function BattleScene:onExit()
    PageMgr.CloseMainMgr()
end

return BattleScene