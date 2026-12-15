local ConfrontationRankCtr = class("ConfrontationRankCtr")

function ConfrontationRankCtr:ctor( root )
    self.view    = require("src.app.confrontationEnter.view.ConfrontationRankView").new(root)
end

function ConfrontationRankCtr:Start(  )
    local function ShowInviteView( data )
        self:ShowView(data)
    end
    ConfrontationEnterMgr.LoadRankInfo(ShowInviteView)
end

function ConfrontationRankCtr:Over(  )

end

function ConfrontationRankCtr:ShowView( data )
    self.view:UpdateView(data)
end

return ConfrontationRankCtr
