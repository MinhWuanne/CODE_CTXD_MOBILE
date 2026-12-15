local MailSysCtrl = class("MailSysCtrl")

function MailSysCtrl:ctor()
	self.max_mail_cnt = 0 -- 最大邮件数量
	self.ur_mail_cnt = 0 -- 未读邮件数量
	self.cur_mail_cnt = 0 -- 当前收到的邮件数量

	self.chargeNotReadNum = 0 -- 未读充值邮件数量

	self.mail_list = {}
end

function MailSysCtrl:Start()
    local function Response()
        self:ResponseMailSysData()
    end
    DoEvent.AddListenEvent(Evt.Evt_SysMails_List, Response)
end

function MailSysCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_SysMails_List)
end

function MailSysCtrl:ResponseMailSysData()
	if 0 ~= #self.mail_list then
		DoEvent.ResponseEvent(Evt.Evt_SysMails_List, MailMgr.SHOW_TAB.SYSMAIL)
	else
		local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then	        	
				self.max_mail_cnt = 0
				self.ur_mail_cnt = 0
				self.cur_mail_cnt = 0
	        	self:ResetMailList()
	        	self.max_mail_cnt = recv_data.data.maxMaiNum
	        	for _, v in ipairs(recv_data.data.mailList) do
	        		local mail_data = require("src.app.mail.data.MailSysData").new(v)
	        		table.insert(self.mail_list, mail_data)

	        		if not mail_data.isRead then
	        			self.ur_mail_cnt = self.ur_mail_cnt + 1
	        		end
	        	end
	        	self:SortMailList()
	        	self.chargeNotReadNum = recv_data.data.chargeNotReadNum or 0
	        	self.ur_mail_cnt = recv_data.data.isNotReadNum or 0
	        	self.cur_mail_cnt = #self.mail_list
	            DoEvent.ResponseEvent(Evt.Evt_SysMails_List, MailMgr.SHOW_TAB.SYSMAIL)
	        else
	        	DoEvent.ResponseEvent(Evt.Evt_SysMails_List)
	        end
		end
		Network.Send_A("mail@getMailList", {}, Recv)
	end
end

function MailSysCtrl:GetMailList()
	return self.mail_list
end

function MailSysCtrl:GetMailDataByVid(mail_vid)
	for _, v in ipairs(self.mail_list) do
		if mail_vid == v.vid then
			return v
		end
	end
	return nil
end

function MailSysCtrl:GetChargeMailUnreadCnt()
	return self.chargeNotReadNum
end

function MailSysCtrl:GetSysMailCnt()
	return self.ur_mail_cnt, self.max_mail_cnt, self.cur_mail_cnt
end

function MailSysCtrl:ResetMailList()
	self.mail_list = {}
end

function MailSysCtrl:SortMailList()
	local function Sort(a, b)
		if not a.isRead and b.isRead then
			return true
		elseif a.isRead and not b.isRead then
			return false
		else
			return a.mailTime > b.mailTime
		end		
	end
	table.sort(self.mail_list, Sort)
end

function MailSysCtrl:SetMailReadFlag(mail_vid)
	local mail_data = self:GetMailDataByVid(mail_vid)
	if not mail_data then return false end
	if mail_data.isRead == false then
		mail_data.isRead = true
		self.ur_mail_cnt = self.ur_mail_cnt - 1
	end
	self:SortMailList()
end

function MailSysCtrl:SetChargeMailCnt()
	self.chargeNotReadNum = self.chargeNotReadNum - 1
	if self.chargeNotReadNum < 0 then
		self.chargeNotReadNum = 0
	end
end

function MailSysCtrl:SetAllMailReadFlag()
	for _, v in ipairs(self.mail_list) do
		v.isRead = true
	end
	self.ur_mail_cnt = 0
end

return MailSysCtrl