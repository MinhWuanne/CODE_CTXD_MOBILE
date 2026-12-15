
local CrossScene = class("CrossScene", cc.load("mvc").ViewBase)

function CrossScene:onCreate()
	
end

function CrossScene:onEnter()
    ShowMgr.SetIsOver(true)
    PageMgr.OpenMainMgr("CrossMgr")
end

function CrossScene:onExit()
    PageMgr.CloseMainMgr()
end

return CrossScene
