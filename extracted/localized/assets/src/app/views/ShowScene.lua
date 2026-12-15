--游戏开场秀
local ShowScene = class("ShowScene", cc.load("mvc").ViewBase)

function ShowScene:onCreate()
end

function ShowScene:onEnter()
    PageMgr.OpenMainMgr("ShowMgr")
end

function ShowScene:onExit()
    PageMgr.CloseMainMgr()
end

return ShowScene
