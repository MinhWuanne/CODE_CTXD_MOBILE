local CountryScene = class("CountryScene", cc.load("mvc").ViewBase)

function CountryScene:onCreate()
    
end

function CountryScene:onEnter()
    PageMgr.OpenMainMgr("CountrySelectMgr")
end

function CountryScene:onExit()
    PageMgr.CloseMainMgr("CountrySelectMgr")
end

function CountryScene:onEnterTransitionFinish()
    
end

return CountryScene
