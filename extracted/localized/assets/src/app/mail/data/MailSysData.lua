local MailSysData = class("MailSysData")

function MailSysData:ctor(sys_data)
	for k, v in pairs(sys_data) do
		self[k] = clone(v)
	end
end

return MailSysData