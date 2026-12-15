local ThreeKindomBattleScene = class("ThreeKindomBattleScene", cc.load("mvc").ViewBase)

function ThreeKindomBattleScene:onCreate()

end

function ThreeKindomBattleScene:onEnter()
    PageMgr.OpenMainMgr("ThreeKindomBattleMgr")
end

function ThreeKindomBattleScene:onExit()
    PageMgr.CloseMainMgr("ThreeKindomBattleMgr")
end

return ThreeKindomBattleScene
