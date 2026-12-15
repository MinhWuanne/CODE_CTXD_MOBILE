local MailContentCtrl = class("MailContentCtrl")

function MailContentCtrl:ctor()
	self.mail_content_list = {}
end

function MailContentCtrl:Start()
    local function Response(mail_vid)
        self:ResponseMailContent(mail_vid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Mail_Info, Response)
end

function MailContentCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Mail_Info)
end

function MailContentCtrl:ResponseMailContent(mail_vid)
	if self.mail_content_list[mail_vid] then
		DoEvent.ResponseEvent(Evt.Evt_Mail_Info, self.mail_content_list[mail_vid])
	else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	            local mail_cnt = Network.RecvEvt(evt_data).data
	            local mail_data = require ("src.app.mail.data.MailSysData").new(mail_cnt)
	            self.mail_content_list[mail_cnt.vid] = mail_data
				DoEvent.ResponseEvent(Evt.Evt_Mail_Info, mail_data)
			else
				DoEvent.ResponseEvent(Evt.Evt_Mail_Info)
	        end
	    end
	    Network.Send_A("mail@getMail", {vid = mail_vid}, Recv)
	end
end

function MailContentCtrl:GetMailContent(mail_vid)
	return self.mail_content_list[mail_vid]
end

function MailContentCtrl:GetMailAttachment(mail_vid)
	local mail_info = self:GetMailContent(mail_vid)
	if not mail_info then return {} end
	return mail_info.attachment
end

function MailContentCtrl:SetMailReadFlag(mail_vid)
	local mail_data = self:GetMailContent(mail_vid)
	if not mail_data then return false end
	mail_data.isRead = true
end

function MailContentCtrl:SetAllMailReadFlag()
	for _, v in ipairs(self.mail_content_list) do
		v.isRead = true
	end
end

return MailContentCtrl