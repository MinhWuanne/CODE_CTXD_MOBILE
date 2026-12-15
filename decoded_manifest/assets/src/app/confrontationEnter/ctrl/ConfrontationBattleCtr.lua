local ConfrontationBattleCtr = class("ConfrontationBattleCtr")

function ConfrontationBattleCtr:ctor( root )
    self.view    = require("src.app.confrontationEnter.view.ConfrontationBattleView").new(root,self)
end

function ConfrontationBattleCtr:Start(  )
    local function ShowView( data )
        self:ShowView(data)
    end
    ConfrontationEnterMgr.LoadBattleInfo(ShowView)
end

function ConfrontationBattleCtr:ShowView( data )
    self.view:UpdateView(data)
end

function ConfrontationBattleCtr:EnterBattle( cross_id )
	ConfrontationEnterMgr.EnterConfrontationScene( cross_id )
end

function ConfrontationBattleCtr:Over(  )
    self.view:Over()
end

return ConfrontationBattleCtr
