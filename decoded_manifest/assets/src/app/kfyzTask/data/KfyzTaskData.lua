local KfyzTaskData = class("KfyzTaskData")

--@ 奖励区分
-- 远征方守卫襄阳 	requestId:1
-- 分别攻下三国都城 requestId:2,3,4
-- 三国全灭 		requestId:5
-- 三国攻击襄阳 	requestId:6
-- 守卫三国都城 	requestId:7,8,9
-- 守卫本国都城 	requestId:10,11,12
-- 基础奖励			requestId:0

function KfyzTaskData:SetData(data)
	self.taskName 	  = data.taskName
	self.leftMilsec   = data.leftMilsec
	self.totalMilsec  = data.totalMilsec
	self.taskState 	  = data.taskState
	self.isAttSide	  = data.isAttSide
	self.attRewardRatio = data.attRewardRatio
	self.defRewardRatio = data.defRewardRatio
	self.rank 		  = data.rank
	self.requestItems = data.requestItems or {}
	--
	table.sort(self.requestItems, function(a, b)
		return a.requestId < b.requestId
	end)
	self.isExped = false
	self.taskList = {yz = {}, sc = {}}
	self.rewardList = {basic = {}, extra = {}}
	self:FormatTaskList()
end

function KfyzTaskData:GetRequestById(requestId)
	for _, info in ipairs(self.requestItems) do
		if requestId == info.requestId then
			return info
		end
	end
end

function KfyzTaskData:FormatTaskList()
	local yzId = {1, 2, 3, 4} -- 远征军任务ID
	local scId = {6, 7, 8, 9} -- 守城军任务ID
	local basicId = {0}
	local extraId = {5, 10, 11, 12}
	for _, info in ipairs(self.requestItems) do
		if false ~= table.indexof(yzId, info.requestId) then
			table.insert(self.taskList.yz, info)
		elseif false ~= table.indexof(scId, info.requestId) then
			table.insert(self.taskList.sc, info)
		elseif false ~= table.indexof(basicId, info.requestId) then
			table.insert(self.rewardList.basic, info)
		elseif false ~= table.indexof(extraId, info.requestId) then
			table.insert(self.rewardList.extra, info)
		end
		--
		self.isExped = self.isExped or (info.requestId == 1)
	end
end

function KfyzTaskData:GetRewardRatio()
	if self.isAttSide then
		return self.attRewardRatio
	else
		return self.defRewardRatio
	end
end

function KfyzTaskData:GetTargetIntro()
	local ratio = self:GetRewardRatio()
	if 0.6 == ratio then
		return "kfyz_entrance_target_quality_0"
	elseif 1 == ratio then
		return "kfyz_entrance_target_quality_1"
	elseif 1.2 == ratio then
		return "kfyz_entrance_target_quality_2"
	elseif 1.4 == ratio then
		return "kfyz_entrance_target_quality_3"
	elseif 1.8 == ratio then
		return "kfyz_entrance_target_quality_4"
	elseif 2 == ratio then
		return "kfyz_entrance_target_quality_5"
	end
end

return KfyzTaskData