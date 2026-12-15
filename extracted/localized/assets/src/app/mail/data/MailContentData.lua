local MailContentData = class("MailContentData")

function MailContentData:ctor(mail_content)
	for k, v in pairs(mail_content) do
		self[k] = v
	end
end

return MailContentData