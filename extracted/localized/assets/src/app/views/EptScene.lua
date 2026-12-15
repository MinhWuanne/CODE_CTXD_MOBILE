local EptScene = class("EptScene", cc.load("mvc").ViewBase)

function EptScene:onCreate()
	
end

function EptScene:onEnter()
    ShowMgr.SetIsOver(true)
    PageMgr.OpenMainMgr("EptMgr")
end

function EptScene:onExit()
    PageMgr.CloseMainMgr()
end

return EptScene
