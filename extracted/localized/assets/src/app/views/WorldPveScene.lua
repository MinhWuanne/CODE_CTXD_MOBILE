local WorldPveScene = class("WorldPveScene", cc.load("mvc").ViewBase)

function WorldPveScene:onCreate()
end

function WorldPveScene:onEnter()
    PageMgr.OpenMainMgr("WorldPveMgr")
end

function WorldPveScene:onExit()
	PageMgr.CloseMainMgr("WorldPveMgr")
end

return WorldPveScene
