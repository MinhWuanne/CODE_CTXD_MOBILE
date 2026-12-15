local MailPrivyContentData = class("MailPrivyContentData")

function MailPrivyContentData:ctor()
end

function MailPrivyContentData:SetData(mail_data)
	self.content = mail_data.content or ""
	self.mailMode = mail_data.mailMode or 1
	self.mailTime = mail_data.mailTime or 0
	self.hasRead = mail_data.hasRead or false
end

return MailPrivyContentData