
local WorldScene = class("WorldScene", cc.load("mvc").ViewBase)

function WorldScene:onCreate()
	
end

function WorldScene:onEnter()
    -- 埋点
    ShowMgr.SetIsOver(true)
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.EnterWorld)
    PageMgr.OpenMainMgr("WorldMgr")
end

function WorldScene:onExit()
    PageMgr.CloseMainMgr()
end

return WorldScene
