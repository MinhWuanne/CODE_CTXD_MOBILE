local MailChargeData = class("MailChargeData")

function MailChargeData:ctor(sys_data)
	for k, v in pairs(sys_data) do
		self[k] = clone(v)
	end
end

return MailChargeData