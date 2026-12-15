local CiViewsScene = class("CiViewsScene", cc.load("mvc").ViewBase)

function CiViewsScene:onEnter()
    CiViewsMgr.Start()
    print("CiViewsScene:onEnter")
end

function CiViewsScene:onExit()
    CiViewsMgr.Over()
    print("CiViewsScene:Over")
end

return CiViewsScene