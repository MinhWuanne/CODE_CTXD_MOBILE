local EmperorCityScene = class("EmperorCityScene", cc.load("mvc").ViewBase)

function EmperorCityScene:onCreate()

end

function EmperorCityScene:onEnter()
    PageMgr.OpenMainMgr("EmperorCityMgr")
end

function EmperorCityScene:onExit()
    PageMgr.CloseMainMgr("EmperorCityMgr")
end

return EmperorCityScene
