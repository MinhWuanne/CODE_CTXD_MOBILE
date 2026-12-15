local MailPrivyCtrl = class("MailPrivyCtrl")

function MailPrivyCtrl:ctor()
	self.max_mail_cnt = 0 -- 最大私信数量
	self.cur_mail_cnt = 0 -- 当前收到的私信数量
	self.ur_mail_cnt = 0 -- 未读私信数量

	self.mail_list = {}
end

function MailPrivyCtrl:Start()
    local function Response()
        self:ResponseMailPrivyData()
    end
    DoEvent.AddListenEvent(Evt.Evt_PriyMails_List, Response)
end

function MailPrivyCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_PriyMails_List)
end

function MailPrivyCtrl:ResponseMailPrivyData()
    if 0 ~= #self.mail_list then
        DoEvent.ResponseEvent(Evt.Evt_PriyMails_List, MailMgr.SHOW_TAB.PRIVYMAIL)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.max_mail_cnt = recv_data.data.maxMailNum
                self.cur_mail_cnt = recv_data.data.mailNum

                for _, v in ipairs(recv_data.data.targetList) do
            		local mail_data = require("src.app.mail.data.MailPrivyData").new(v)
            		table.insert(self.mail_list, mail_data)
            		if not v.hasRead then
            			self.ur_mail_cnt = self.ur_mail_cnt + 1
            		end
                end
                DoEvent.ResponseEvent(Evt.Evt_PriyMails_List, MailMgr.SHOW_TAB.PRIVYMAIL)
            else
                DoEvent.ResponseEvent(Evt.Evt_PriyMails_List)
            end
        end
    	Network.Send_A("getRecentPrivateMail", {}, Recv)
    end
end

function MailPrivyCtrl:GetMailList()
	return self.mail_list
end

function MailPrivyCtrl:GetMailDataByTid(targetId)
	for _, v in ipairs(self.mail_list) do
		if targetId == v.targetId then
			return v
		end
	end
	return nil
end

function MailPrivyCtrl:ResetMailList()
    self.mail_list = {}
end

function MailPrivyCtrl:GetPrivyMailCnt()
	return self.ur_mail_cnt, self.max_mail_cnt, self.cur_mail_cnt
end

function MailPrivyCtrl:SetMailReadFlag(targetId)
	local mail_data = self:GetMailDataByTid(targetId)
	if not mail_data then return false end
	mail_data.hasRead = true
    if self.ur_mail_cnt > 0 then
	   self.ur_mail_cnt = self.ur_mail_cnt - 1
    elseif self.ur_mail_cnt <= 0 then
        MailMgr.hasUnreadPrivateMail = false
    end
end

return MailPrivyCtrl