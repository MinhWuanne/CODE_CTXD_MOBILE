local CFTScene = class("CFTScene", cc.load("mvc").ViewBase)

function CFTScene:onCreate()
	
end

function CFTScene:onEnter()
    ShowMgr.SetIsOver(true)
    PageMgr.OpenMainMgr("CFTMgr")
end

function CFTScene:onExit()
	if not PageMgr.CloseMainMgr() then
		CFTMsgMgr.LeaveWldGroup()
	end
end

return CFTScene
