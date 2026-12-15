local CapitalScene = class("CapitalScene", cc.load("mvc").ViewBase)

function CapitalScene:onCreate()

end

function CapitalScene:onEnter()
    PageMgr.OpenMainMgr("CapitalMgr")
end

function CapitalScene:onExit()
    PageMgr.CloseMainMgr()
end

return CapitalScene