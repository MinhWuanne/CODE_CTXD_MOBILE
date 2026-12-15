local AwakeData = class("AwakeData")

function AwakeData:SetData(data)
	self.jxHasNum 	 = data.juexingHasNum or 0
	self.costHasNum  = data.guaItemHasNum or 0
	self.juexingCost = data.juexingCost
	self.nextCost 	 = data.nextCost
	self.isJuexing   = data.isJuexing or 0
	self.canJuexing  = data.canJuexing or false
	self.lv 		 = #data.guaInfo
	self.maxOrder    = data.maxLevel and data.maxLevel or 1
	self.maxOrder 	 = self.maxOrder - 1
	self.order 		 = data.guaLevel or 0
	self.order 		 = math.min(self.order,self.maxOrder)
	self.needGuaLevel = data.needGuaLevel
	--
	self.juexingCost.hasNum = self.jxHasNum
	if self.nextCost then
		self.nextCost.hasNum = self.costHasNum
	end
	--
	if data.currSkill then
	    self.currSkill = (require "src.app.drawCard.data.SkillDef").new()
	    self.currSkill:SetData(data.currSkill)
	end
	if data.juexingSkill then
	    self.juexingSkill = (require "src.app.drawCard.data.SkillDef").new()
	    self.juexingSkill:SetData(data.juexingSkill)
	    self.juexingSkill.quality = 5
	end
    --
	self.guaInfo     = {}
	self.orignRewards = data.guaInfo.rewards
	self:SetGuaInfo(data.guaInfo)
end

function AwakeData:SetGuaInfo(guaInfo)
	for _, info in ipairs(guaInfo) do
		if not self.guaInfo[info.guaPos] then
			self.guaInfo[info.guaPos] = {}
		end
		info.rewards = self:SetAttrs(info.rewards)
		table.insert(self.guaInfo[info.guaPos], info)
	end
end

function AwakeData:SetAttrs(attributes)
	local rewards = {}
	if attributes then
		local _tAttr = string.split(attributes, ";")
		for _, attr in ipairs(_tAttr) do
			local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
			attrDef:SetData(attr)
			table.insert(rewards, attrDef)
		end
	end
	return rewards
end


----------------------------------------------
-- 升级时更新八卦每条数据信息
function AwakeData:SetItemGuaInfo(info)
	print("SetItemGuaInfo")
	local guaInfo = {}
	guaInfo.guaId = info.guaId
	guaInfo.guaPos = info.guaPos
	guaInfo.guaSection = info.guaSection
	self.orignRewards = info.rewards
	guaInfo.rewards = self:SetAttrs(info.rewards)
	if not self.guaInfo[info.guaPos] then
		self.guaInfo[info.guaPos] = {}
	end
	table.insert(self.guaInfo[info.guaPos], guaInfo)
	--
	self.lv = self.lv + 1
	if self.lv >= 24 then
		self.order = self.order + 1
		if self.order < self.maxOrder then
			self.lv = 0
			self.guaInfo = {}
		else
			self.lv = 24
		end
		self.order = math.min(self.order,self.maxOrder)
	end
end
-- 升级时更新下级消耗物品数据
function AwakeData:SetNextCost(info)
	self.nextCost = info.nextCost
	if self.nextCost then
		self.nextCost.hasNum = info.guaItemHasNum
		self.guaItemHasNum = info.guaItemHasNum
	end
	--
	self.isJuexing = info.isJuexing
	self.canJuexing = info.canJuexing
end
-- 设置觉醒状态
function AwakeData:SetAwakeStatus(isJuexing)
	self.isJuexing = isJuexing
	if 1 == isJuexing then
		self.jxHasNum = self.jxHasNum - self.juexingCost.num
		self.juexingCost.hasNum = self.jxHasNum
	end
end

----------------------------------------------
-- 判断是否已经升满24级、可以觉醒
function AwakeData:CanAwake()
	return self.canJuexing
end
-- 判断是否已经完成觉醒
function AwakeData:IsAwake()
	return self.isJuexing ~= 0
end
-- 判断是否满级
function AwakeData:IsFullLv()
	return self.nextCost == nil
end

function AwakeData:GetCostInfo(idx)
	if 1 == idx then
		return self.nextCost
	else
		return self.juexingCost
	end
end

function AwakeData:GetUpgradeCost()
	return self.nextCost
end

function AwakeData:GetAwakeCost()
	return self.juexingCost
end

function AwakeData:GetHeroSkill()
	return self.currSkill, self.juexingSkill
end

function AwakeData:GetBaGuaInfo()
	return self.guaInfo
end

function AwakeData:GetOriginRewards()
	return self.orignRewards
end

function AwakeData:GetUpgradeLv()
	return self.lv
end

function AwakeData:GetAwakeLv()
	return self.needGuaLevel
end

function AwakeData:GetAwakeOrder()
	return self.order
end

function AwakeData:GetAwakeMaxOrder( )
	return self.maxOrder
end

return AwakeData