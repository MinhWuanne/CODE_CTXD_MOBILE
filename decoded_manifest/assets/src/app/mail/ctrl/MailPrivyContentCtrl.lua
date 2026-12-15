local MailPrivyContentCtrl = class("MailPrivyContentCtrl")

function MailPrivyContentCtrl:ctor()
	self.owner_info = nil
	self.other_info = nil
	self.mail_info_list = {}
end

function MailPrivyContentCtrl:Start()
    local function Response(targetId)
        self:ResponseMailContent(targetId)
    end
    DoEvent.AddListenEvent(Evt.Evt_Mail_Privy_Info, Response)
end

function MailPrivyContentCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Mail_Privy_Info)
end

function MailPrivyContentCtrl:ResponseMailContent(targetId)
	if self.mail_info_list[targetId] then
		DoEvent.ResponseEvent(Evt.Evt_Mail_Privy_Info, self.mail_info_list[targetId])
	else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	            self.owner_info = recv_data.data.self
	            self.other_info = recv_data.data.target
	            self.mail_info_list = recv_data.data.mailList

	            self.mail_info_list[targetId] = {}
	            for _, v in ipairs(recv_data.data.mailList) do
	            	local mail_data = require ("src.app.mail.data.MailPrivyContentData").new()
	            	mail_data:SetData(v)
	            	table.insert(self.mail_info_list[targetId], mail_data)
	            end

				DoEvent.ResponseEvent(Evt.Evt_Mail_Privy_Info, mail_cnt)
			else
				DoEvent.ResponseEvent(Evt.Evt_Mail_Privy_Info)
	        end
	    end
    	Network.Send_A("getPrivateMail", {targetId = targetId}, Recv)
	end
end

function MailPrivyContentCtrl:GetMailList(targetId)
	return self.mail_info_list[targetId]
end

function MailPrivyContentCtrl:GetOwnerInfo(targetId)
	return self.owner_info
end

function MailPrivyContentCtrl:GetOwnerInfo(targetId)
	return self.other_info
end

return MailPrivyContentCtrl