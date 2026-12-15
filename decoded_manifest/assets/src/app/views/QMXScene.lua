local QMXScene = class("QMXScene", cc.load("mvc").ViewBase)

function QMXScene:onCreate()
	
end

function QMXScene:onEnter()
    ShowMgr.SetIsOver(true)
    PageMgr.OpenMainMgr("QMXMgr")
end

function QMXScene:onExit()
	if not PageMgr.CloseMainMgr() then
		QMXMsgMgr.LeaveWldGroup()
	end
end

return QMXScene
