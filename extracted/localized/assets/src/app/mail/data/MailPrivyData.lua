local MailPrivyData = class("MailPrivyData")

function MailPrivyData:ctor(sys_data)
	for k, v in pairs(sys_data) do
		self[k] = clone(v)
	end
end

return MailPrivyData