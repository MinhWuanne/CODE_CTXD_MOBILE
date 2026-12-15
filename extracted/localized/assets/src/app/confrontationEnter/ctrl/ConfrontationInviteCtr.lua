local ConfrontationInviteCtr = class("ConfrontationInviteCtr")

function ConfrontationInviteCtr:ctor( root )
    self.view    = require("src.app.confrontationEnter.view.ConfrontationInviteView").new(root,self)
end

function ConfrontationInviteCtr:Start(  )
    local function ShowInviteView( data )
        self:ShowView(data)
    end
    ConfrontationEnterMgr.LoadInviteInfo(ShowInviteView)
end

function ConfrontationInviteCtr:Over(  )

end

function ConfrontationInviteCtr:ShowView( data )
    self.view:UpdateView(data)
end

function ConfrontationInviteCtr:Engage(  )
    local function ShowInviteView( data,sub )
        if sub and sub > 0 then
            local msg = Utils.GetString("cross_nation_confrontation_engage_suc")
            msg = string.format(msg,sub)
            MessageInfo.ShowMsgError(msg)
        end
        self:ShowView(data)
    end
    ConfrontationEnterMgr.TryToSubscribe(ShowInviteView)
end

return ConfrontationInviteCtr
