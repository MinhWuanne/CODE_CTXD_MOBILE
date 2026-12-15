local FateData = class("FateData")

function FateData:ctor()
end

function FateData:SetData(data)
	self.activate = data.activate or 1
	self.id = data.id or 0
	self.link_type = ("heroLink" == data.type) and 1 or 0
	self.name = data.name or ""
	self.links = data.links or {}

	if data.attr then
		local t = string.split(data.attr, ";")
        if nil == self.attr or #self.attr == 0 then
        	self.attr = {}
        	for _, v in ipairs(t) do
        		local attrib = (require "src.app.hero.model.AttributeRewardDef").new()
        		attrib:SetData(data.attr)
        		table.insert(self.attr, attrib)
        	end
        else
        	self.attr = {}
        end
    else
        self.attr = {}
    end
end

return FateData