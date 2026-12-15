local PreWarScene = class("PreWarScene", cc.load("mvc").ViewBase)

function PreWarScene:onCreate()
end

function PreWarScene:onEnter()
    PageMgr.OpenMainMgr("PreWarMgr")
end

function PreWarScene:onExit()
	PageMgr.CloseMainMgr("PreWarMgr")
end

return PreWarScene
