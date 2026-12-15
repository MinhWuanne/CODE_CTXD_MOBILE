local TechnologyPtData = class("TechnologyPtData")

local hero_data = Config.GetDataWithId("hero", "id")

function TechnologyPtData:ctor()	
end

function TechnologyPtData:SetData(data)
	self.type 			= data.type or 0
	self.techId 		= data.techId or 0
	self.name 			= data.name or ""
	self.lv				= data.lv or 0
	self.maxLv			= data.maxLv or 1
	self.intro			= data.intro or ""
	self.isDungeons		= data.isDungeons or false
	self.unlock			= data.unlock or false
	self.buildingPass	= data.buildingPass or false
	self.buildingLimit  = data.buildingLimit or 1
	self.conditionNum 	= data.conditionNum or 0
	self.conditions 	= data.conditions or {}
	self.canUpgrade		= data.canUpgrade or false
	self.notOpenReason	= data.notOpenReason or ""
	self.access			= data.access or ""
	self.cost			= data.cost or {}
	--
	self.rewards		= self:DisposeReward(data.rewards) or {}
	self.currattrs		= (data.currAttr and 0 ~= #data.currAttr) and self:DisposeAttr(data.currAttr) or self:DisposeAttrWith(data.nextAttr)
	self.nextattrs		= data.nextAttr and self:DisposeAttr(data.nextAttr) or self:DisposeAttr(data.currAttr)
end

function TechnologyPtData:DisposeReward(rewards)
	local list = {}
	if rewards and type(rewards) == "table" then
		for _, data in ipairs(rewards) do
			local _t = {}
		    if 9 == data.type then
		        _t.type = 9
		        _t.itemId = data.itemId
		        _t.heroId = data.heroInfo.heroId
		        _t.champId = data.heroInfo.champId
		        _t.pic = data.heroInfo.pic
		        _t.quality = tonumber(hero_data[tostring(data.heroInfo.heroId)].aptitude)
		        _t.name = data.name
		        _t.num = data.num
			else
				_t = data
			end
			table.insert(list, _t)
		end
	end
	return list
end

function TechnologyPtData:DisposeAttr(attr)
	local _t = {}
	if attr and 0 ~= #attr then
		local _tAttr = string.split(attr, ";")
		for _, attr in ipairs(_tAttr) do
	        local attribute = (require "src.app.hero.model.AttributeRewardDef").new()
	        attribute:SetData(attr)
	        table.insert(_t, attribute)
    	end
	end
	return _t
end

-- 根据指定属性初始化（主要用于一级时currattr为空）
function TechnologyPtData:DisposeAttrWith(attr)
	local list = {}
	if attr and 0 ~= #attr then
		local _tAttr = string.split(attr, ";")
		for _, attr in ipairs(_tAttr) do
			local _t = string.split(attr, ",")
			_t[#_t] = 0
			local tmp_attr = table.concat(_t, ",")
	        local attribute = (require "src.app.hero.model.AttributeRewardDef").new()
	        attribute:SetData(tmp_attr)
	        table.insert(list, attribute)
    	end
	end
	return list
end

return TechnologyPtData