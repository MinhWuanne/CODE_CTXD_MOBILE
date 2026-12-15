local WarScene = class("WarScene", cc.load("mvc").ViewBase)

function WarScene:onCreate()
end

function WarScene:onEnter()
    PageMgr.OpenMainMgr("WorldMgr")
end

function WarScene:onExit()
	PageMgr.CloseMainMgr("WorldMgr")
end

return WarScene
