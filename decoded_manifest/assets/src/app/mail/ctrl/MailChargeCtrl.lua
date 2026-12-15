local MailChargeCtrl = class("MailChargeCtrl")

function MailChargeCtrl:ctor()
	self.mail_list = {}
	self.ur_mail_cnt, self.max_mail_cnt, self.cur_mail_cnt = 0, 0, 0
end

function MailChargeCtrl:Start()
    local function Response()
        self:ResponseChargeData()
    end
    DoEvent.AddListenEvent(Evt.Evt_ChargeMails_List, Response)
end

function MailChargeCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_ChargeMails_List)
end

function MailChargeCtrl:ResponseChargeData()
	if 0 ~= #self.mail_list then
		DoEvent.ResponseEvent(Evt.Evt_ChargeMails_List, MailMgr.SHOW_TAB.CHARGEMAIL)
	else
		local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	        	self.max_mail_cnt = 0
	        	for _, v in ipairs(recv_data.data.mailList) do
	        		local mail_data = require("src.app.mail.data.MailChargeData").new(v)
	        		table.insert(self.mail_list, mail_data)

	        		if not mail_data.isRead then
	        			self.ur_mail_cnt = self.ur_mail_cnt + 1
	        		end
	        	end
	        	self.cur_mail_cnt = #self.mail_list
	            DoEvent.ResponseEvent(Evt.Evt_ChargeMails_List, MailMgr.SHOW_TAB.CHARGEMAIL)
	        else
	        	DoEvent.ResponseEvent(Evt.Evt_ChargeMails_List)
	        end
		end
		Network.Send_A("mail@getMailByType", {mailType = 3}, Recv)
	end
end

function MailChargeCtrl:GetMailList()
	return self.mail_list
end

function MailChargeCtrl:GetMailDataByVid(mail_vid)
	for _, v in ipairs(self.mail_list) do
		if mail_vid == v.vid then
			return v
		end
	end
	return nil
end

function MailChargeCtrl:GetChargeMailCnt()
	return self.ur_mail_cnt, self.max_mail_cnt, self.cur_mail_cnt
end

function MailChargeCtrl:ResetMailList()
	self.mail_list = {}
end

function MailChargeCtrl:SetMailReadFlag(mail_vid)
	local mail_data = self:GetMailDataByVid(mail_vid)
	if not mail_data then return false end
	if mail_data.isRead == false then
		mail_data.isRead = true
		self.ur_mail_cnt = self.ur_mail_cnt - 1
		MailMgr.sysMailCtrl:SetChargeMailCnt()
	end
end

function MailChargeCtrl:SetAllMailReadFlag()
	for _, v in ipairs(self.mail_list) do
		v.isRead = true
	end
	self.ur_mail_cnt = 0
end

return MailChargeCtrl