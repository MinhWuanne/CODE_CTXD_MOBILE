local TechnologyData = class("TechnologyData")

function TechnologyData:ctor()
end

function TechnologyData:SetData(tech_data)
	self.type			= tech_data.type or 0
	self.techId 		= tech_data.techId or 0
	self.name			= tech_data.name or ""
	self.intro			= tech_data.intro  or ""
	self.lv				= tech_data.lv or 0
	self.maxLv			= tech_data.maxLv or 0
	self.unlock			= tech_data.unlock or false
	self.buildingLimit	= tech_data.buildingLimit or 0
	self.canUpgrade		= tech_data.canUpgrade or false
	self.buildingPass   = tech_data.buildingPass or false

	self.child 			= {}
	if tech_data.child then
		for _, data in ipairs(tech_data.child) do
			self:AddTechChild(data)
		end
	end
end

function TechnologyData:AddTechChild(data)
    if nil == data then return end
    local tpData = (require "src.app.technologyNew.model.TechnologyPtData").new()
    tpData:SetData(data)
    table.insert(self.child, tpData)
end

return TechnologyData