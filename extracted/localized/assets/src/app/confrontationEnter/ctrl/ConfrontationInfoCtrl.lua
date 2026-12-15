local ConfrontationInfoCtrl = class("ConfrontationInfoCtrl")

function ConfrontationInfoCtrl:ctor( root )
    self.view    = require("src.app.confrontationEnter.view.ConfrontationInfoView").new(root,self)
end

function ConfrontationInfoCtrl:Start(  )
    local function ShowView( data )
        self:ShowView(data)
    end
    ConfrontationEnterMgr.LoadMatchInfo(ShowView)
end

function ConfrontationInfoCtrl:Over(  )
	self.view:Over()
end

function ConfrontationInfoCtrl:ShowView( data )
    self.view:UpdateView(data)
end

function ConfrontationInfoCtrl:WatchBattle( cross_id )
    ConfrontationEnterMgr.EnterConfrontationScene( cross_id )
end

return ConfrontationInfoCtrl
