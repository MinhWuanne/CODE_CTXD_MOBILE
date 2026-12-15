local MailWriteCtrl = class("MailWriteCtrl")

function MailWriteCtrl:ctor()
    self.layout_main = nil
    self.panel_write_mail = nil
    self.wirteMailView = nil
end

function MailWriteCtrl:Start()
    self.layout_main = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/mail_privy.layout", true)
    wolf.UnitUIMgr:GetInstance():HideUI(self.layout_main)

    self.panel_write_mail = wolf.UnitUIMgr:GetUINode(self.layout_main, "Layout_write_mail/Panel_write_mail")
    self.panel_write_mail:Hide()
end

function MailWriteCtrl:Over()
    if self.layout_main then
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout_main)
        self.layout_main = nil
    end
end

function MailWriteCtrl:ShowMailWriteView(name)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.layout_main)
    wolf.UnitUIMgr:GetInstance():ToTop(self.layout_main)

--    self.wirteMailView =  (require "src.app.mail.view.MailWriteView").new(self.panel_write_mail)
--    self.wirteMailView:Start(name)
    PageMgr.OpenView("src.app.mail.view.MailWriteView", Common.Pack(name), Common.Pack(self.panel_write_mail))
end

function MailWriteCtrl:HideMailWriteView()
    if self.wirteMailView then
        self.wirteMailView:Over()
        self.wirteMailView = nil
    end
end

return MailWriteCtrl