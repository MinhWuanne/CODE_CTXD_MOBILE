local NationTaskData = class("NationTaskData")

function NationTaskData:ctor()
	self.taskId = -1

	self.preAreaId = nil
	self.gscc_info = {}
	self.kjkt_info = {}
	self.mzrq_info = {}
	self.tjxr_info = {}
	self.kfyz_info = {}
end

function NationTaskData:Start(nation_data)
	-- self:FormatNTInfo(nation_data)
end

function NationTaskData:Over()
	self.taskId = -1

	self.preAreaId = nil
	self.gscc_info = {}
	self.tjxr_info = {}
end

--
function NationTaskData:FormatNTInfo(nation_data)
	self.taskId = nation_data.taskId

	if WTag.TASK_GSCC == self.taskId then
		-- 攻守城池
		self:FormatGSCCInfo(nation_data["taskData" .. WTag.TASK_GSCC])
	elseif WTag.TASK_KJKT == self.taskId then
		-- 开疆扩土
		self:FormatKJKTInfo(nation_data["taskData" .. WTag.TASK_KJKT])
	elseif WTag.TASK_MZRQ == self.taskId then
		-- 蛮族入侵
		self:FormatMZRQInfo(nation_data["taskData" .. WTag.TASK_MZRQ])
	elseif WTag.TASK_TJXR == self.taskId then
		-- 天降祥瑞
		self:FormatTJXRInfo(nation_data["taskData" .. WTag.TASK_TJXR])
	elseif WTag.TASK_CROSS_TJXR == self.taskId then
		-- 跨服天降祥瑞
		self:FormatTJXRInfo(nation_data["taskData" .. WTag.TASK_CROSS_TJXR])
	elseif WTag.TASK_CROSS_YZ == self.taskId then
		-- 跨服远征
		self:FormatKFYZInfo(nation_data["taskData" .. WTag.TASK_CROSS_YZ])
	elseif WTag.TASK_CROSS_QMX == self.taskId then
		-- 全明星赛
		self:FormatTJXRInfo(nation_data["taskData" .. WTag.TASK_CROSS_QMX])
	end
end

----------------------------攻守城池--------------------------------
function NationTaskData:FormatGSCCInfo(gscc_data)
	self.gscc_info.taskState 	= gscc_data.taskState or 0 	 -- 任务状态
	self.gscc_info.taskName 	= gscc_data.taskName or "" 	 -- 任务名称
	self.gscc_info.turnCnt 		= gscc_data.turnCount or 0	 -- 任务总轮数
	self.gscc_info.curTurn 		= gscc_data.turn or 1 		 -- 当前任务轮数
	self.gscc_info.surplus_time = gscc_data.leftMilsec or 0  -- 每轮剩余时间
	self.gscc_info.total_time 	= gscc_data.totalMilsec or 0 -- 每轮任务总时间
	self.gscc_info.turnState 	= gscc_data.turnState or 0 	 -- 每轮的任务状态
	--
	self.gscc_info.request 		= gscc_data.requestList or {}  -- 每轮任务需求
end

----------------------------开疆扩土--------------------------------
function NationTaskData:FormatMZRQInfo(mzrq_data)
	self.mzrq_info.taskState 	= mzrq_data.taskState or 0 	 -- 任务状态
	self.mzrq_info.taskName 	= mzrq_data.taskName or "" 	 -- 任务名称
	self.mzrq_info.turnCnt 		= mzrq_data.turnCount or 0	 -- 任务总轮数
	self.mzrq_info.curTurn 		= mzrq_data.turn or 1 		 -- 当前任务轮数
	self.mzrq_info.surplus_time = mzrq_data.leftMilsec or 0  -- 每轮剩余时间
	self.mzrq_info.total_time 	= mzrq_data.totalMilsec or 0 -- 每轮任务总时间
	self.mzrq_info.turnState 	= mzrq_data.turnState or 0 	 -- 每轮的任务状态
	self.mzrq_info.currVal	 	= mzrq_data.currVal or 0 	 -- 占领城池数量
	self.mzrq_info.needVal	 	= mzrq_data.needVal or 0 	 -- 需要占领城池数量
	self.mzrq_info.taskIntro 	= mzrq_data.taskIntro or ""  -- 任务介绍
	self.mzrq_info.requestName 	= mzrq_data.requestName or ""-- 任务需求名称
	self.mzrq_info.requestId  	= mzrq_data.requestId  or 0
	self.mzrq_info.cityIdSet 	= mzrq_data.cityIdSet or {} 
	self.mzrq_info.branch 		= mzrq_data.branch or {}    
	self.mzrq_info.isSucc 		= mzrq_data.isSucc or false
end

-- 获取目标城池ID
function NationTaskData:GetMZRQTargetAreaId()
	local _t = clone(self.mzrq_info.cityIdSet)
	if self.preAreaId then
		table.removebyvalue(_t, self.preAreaId)
	end
	self.preAreaId = _t[math.random(1, #_t) or 1]
	return self.preAreaId
end

----------------------------开疆扩土--------------------------------
function NationTaskData:FormatKJKTInfo(kjkt_data)
	self.kjkt_info.taskState 	= kjkt_data.taskState or 0 	 -- 任务状态
	self.kjkt_info.taskName 	= kjkt_data.taskName or "" 	 -- 任务名称
	self.kjkt_info.turnCnt 		= kjkt_data.turnCount or 0	 -- 任务总轮数
	self.kjkt_info.curTurn 		= kjkt_data.turn or 1 		 -- 当前任务轮数
	self.kjkt_info.surplus_time = kjkt_data.leftMilsec or 0  -- 每轮剩余时间
	self.kjkt_info.total_time 	= kjkt_data.totalMilsec or 0 -- 每轮任务总时间
	self.kjkt_info.turnState 	= kjkt_data.turnState or 0 	 -- 每轮的任务状态
	self.kjkt_info.currVal	 	= kjkt_data.currVal or 0 	 -- 占领城池数量
	self.kjkt_info.needVal	 	= kjkt_data.needVal or 0 	 -- 需要占领城池数量
	self.kjkt_info.taskIntro 	= kjkt_data.taskIntro or ""  -- 任务介绍
	self.kjkt_info.requestName 	= kjkt_data.requestName or ""-- 任务需求名称
	self.kjkt_info.isSucc 		= kjkt_data.isSucc or false
end

----------------------------天降祥瑞--------------------------------
function NationTaskData:FormatTJXRInfo(tjxr_data)
	self.tjxr_info.taskState 	= tjxr_data.taskState or 0 	 -- 任务状态
	self.tjxr_info.taskName 	= tjxr_data.taskName or "" 	 -- 任务名称
	self.tjxr_info.turnCnt 		= tjxr_data.turnCount or 0	 -- 任务总轮数
	self.tjxr_info.curTurn 		= tjxr_data.turn or 1 		 -- 当前任务轮数
	self.tjxr_info.basePt 		= tjxr_data.basePoint or 1 	 -- 每占领一个城池得到的积分
	self.tjxr_info.surplus_time = tjxr_data.leftMilsec or 0  -- 每轮剩余时间
	self.tjxr_info.total_time 	= tjxr_data.totalMilsec or 0 -- 每轮任务总时间
	self.tjxr_info.turnState 	= tjxr_data.turnState or 0 	 -- 每轮的任务状态
	self.tjxr_info.isSucc 		= tjxr_data.isSucc or false
	--
	if self.tjxr_info.result then
		-- 最后结算
		self.tjxr_info.nation_pt = self.tjxr_info.result.forceList or {}
		for _, result in ipairs(self.tjxr_info.nation_pt) do
			local totalPt = 0
			for _, turnInfo in ipairs(result.turnList) do
				totalPt = totalPt + turnInfo.point
			end
			result.point = totalPt
		end
	else
		--
		self.tjxr_info.request 		= tjxr_data.requestList or {}  -- 每轮任务需求
		self.tjxr_info.nation_pt 	= tjxr_data.nationRank or {}   -- 各个国家积分
		--
		self.tAreaId = {} -- 任务城市ID
		for _, requestInfo in ipairs(self.tjxr_info.request) do
			table.insert(self.tAreaId, requestInfo.areaId)
		end
	end
end

-- 任务变化
function NationTaskData:SetTJXRTaskChange(taskInfo)
	for _, v in ipairs(self.tjxr_info.request) do
		if v.areaId == taskInfo.areaId then
			v = taskInfo
			return
		end
	end
end

-- 获取目标城池ID
function NationTaskData:GetTJXRTargetAreaId()
	local _t = clone(self.tAreaId)
	if self.preAreaId then
		table.removebyvalue(_t, self.preAreaId)
	end
	self.preAreaId = _t[math.random(1, #_t) or 1]
	return self.preAreaId
end

----------------------------闪电战--------------------------------
function NationTaskData:FormatGSCCInfo(sdz_data)
	-- self.gscc_info.taskState 	= sdz_data.taskState or 0 	 -- 任务状态
	-- self.gscc_info.taskName 	= sdz_data.taskName or "" 	 -- 任务名称
	-- self.gscc_info.turnCnt 		= sdz_data.turnCount or 0	 -- 任务总轮数
	-- self.gscc_info.curTurn 		= sdz_data.turn or 1 		 -- 当前任务轮数
	-- self.gscc_info.surplus_time = sdz_data.leftMilsec or 0  -- 每轮剩余时间
	-- self.gscc_info.total_time 	= sdz_data.totalMilsec or 0 -- 每轮任务总时间
	-- self.gscc_info.turnState 	= sdz_data.turnState or 0 	 -- 每轮的任务状态
	-- --
	-- self.gscc_info.request 		= sdz_data.requestList or {}  -- 每轮任务需求
end
-----------------------------跨服远征-------------------------------
function NationTaskData:FormatKFYZInfo(kfyz_data)
	if kfyz_data.result then
		self.kfyz_info.taskState 	= kfyz_data.taskState
		self.kfyz_info.taskName 	= kfyz_data.taskName
		self.kfyz_info.leftMilsec 	= 0
		self.kfyz_info.totalMilsec 	= 0
		self.kfyz_info.result 		= kfyz_data.result
	else
		self.kfyz_info.taskState 	= kfyz_data.taskState
		self.kfyz_info.taskName 	= kfyz_data.taskName
		self.kfyz_info.leftMilsec 	= kfyz_data.leftMilsec
		self.kfyz_info.totalMilsec 	= kfyz_data.totalMilsec
		--
		self.kfyz_info.requestItems = kfyz_data.requestItems
		--
		table.sort(self.kfyz_info.requestItems, function(a, b)
			return a.requestId < b.requestId
		end)
		self.kfyz_info.taskList = {}
		local scTask = {
			currVal = -1,
			needVal = 3,
			requestId = -1,
			requestName = "",
			prog = 0,
		}
		for _, info in ipairs(self.kfyz_info.requestItems) do
			if false ~= table.indexof({1, 6}, info.requestId) then
				if info.requestId == 1 then
					info.requestName = Utils.GetString("kfyz_task_info_1")
				else
					info.requestName = Utils.GetString("kfyz_task_info_4")
				end
				info.prog = math.floor(info.currVal/info.needVal*100).."%"
				table.insert(self.kfyz_info.taskList, info)
			else
				if false ~= table.indexof({2, 3, 4}, info.requestId) then
					if scTask.currVal == -1 then
						scTask.currVal = 0
					end
					if info.currVal == 0 then
						scTask.currVal = scTask.currVal + 1
					end
					scTask.requestName = Utils.GetString("kfyz_task_info_3")
				elseif false ~= table.indexof({7, 8, 9}, info.requestId) then
					if scTask.currVal == -1 then
						scTask.currVal = 3
					end
					if info.currVal == 0 then
						scTask.currVal = scTask.currVal - 1
					end
					scTask.requestName = Utils.GetString("kfyz_task_info_2")
				end
				scTask.requestId = info.requestId
			end
		end
		scTask.prog = tostring(scTask.currVal.."/"..scTask.needVal)
		table.insert(self.kfyz_info.taskList, scTask)
	end
end

function NationTaskData:SetTaskCurrVal(areaId, currVal)
	if 1 == areaId then
		self.kfyz_info.taskList[1].currVal = currVal
		return self.kfyz_info.taskList[1].currVal
	else
		-- if 0 == currVal then
		-- 	self.kfyz_info.taskList[2].currVal = self.kfyz_info.taskList[2].currVal + 1
		-- end
		-- return self.kfyz_info.taskList[2].currVal
	end
end

function NationTaskData:IsExped()
	local bRet = false
	for _, info in ipairs(self.kfyz_info.requestItems) do
		if 1 == info.requestId then
			bRet = true
		end
	end
	return bRet
end

function NationTaskData:GetResultName(tag)
	local killNum = 0
	local prefix = ""
	if "att" == tag then
		prefix = "kfyz_result_att_kill_"
	elseif "def" == tag then
		prefix = "kfyz_result_def_kill_"
	end
	--
	for _, info in ipairs(self.kfyz_info.result.forceList) do
		if 7 == info.forceId then
			if 0 == info.areaHp then
				killNum = 4
				break
			end
		else
			if 0 == info.areaHp then
				killNum = killNum + 1
			end
		end
	end
	local template = ""
	if 4 == killNum then
		if "att" == tag then
			template = "new_special_bai"
		else
			template = "new_special_jin"
		end
	elseif 3 == killNum then
		if "att" == tag then
			template = "new_special_jin"
		else
			template = "new_special_bai"
		end
	elseif 2 == killNum then
		if "att" == tag then
			template = "new_qiandao"
		else
			template = "new_special_hui"
		end
	elseif 1 == killNum then
		if "att" == tag then
			template = "new_special_hui"
		else
			template = "new_qiandao"
		end
	elseif 0 == killNum then
		if "att" == tag then
			template = "new_special_bai"
		else
			template = "new_special_jin"
		end
	end
	return Utils.GetString(prefix..killNum), template
end

function NationTaskData:GetResultByForceId(forceId)
	for _, info in ipairs(self.kfyz_info.result.forceList) do
		if forceId == info.forceId then
			if 0 == info.areaHp then
				return Utils.GetString("kfyz_result_info_23"), "new_ts4"
			else
				return Utils.GetString("kfyz_result_info_24"), "new_ts2"
			end
		end
	end
end

function NationTaskData:GetNationFpDelta(tag)
	local sumFp = 0
	for _, info in ipairs(self.kfyz_info.result.forceList) do
		if "att" == tag then
			if info.forceId == 7 then
				sumFp = info.deltaFp
				break
			end
		elseif "def" == tag then
			if info.forceId ~= 7 then
				sumFp = sumFp + info.deltaFp
			end
		end
	end
	if sumFp >= 0 then
		sumFp = "+"..sumFp
	end
	return sumFp
end

function NationTaskData:GetServerName(tag)
	for _, info in ipairs(self.kfyz_info.result.forceList) do
		if "att" == tag then
			if info.forceId == 7 then
				return info.serverName
			end
		elseif "def" == tag then
			if info.forceId ~= 7 then
				return info.serverName
			end
		end
	end	
end

--------------------------------------------------------------------

function NationTaskData:GetNationTaskInfo(taskId)
	if WTag.TASK_GSCC == taskId then
		-- 攻守城池
		return self.gscc_info
	elseif WTag.TASK_KJKT == taskId then
		-- 开疆扩土
		return self.kjkt_info
	elseif WTag.TASK_MZRQ == taskId then
		-- 蛮族入侵
		return self.mzrq_info
	elseif WTag.TASK_TJXR == taskId then
		-- 天降祥瑞
		return self.tjxr_info
	elseif WTag.TASK_CROSS_YZ == taskId then
		return self.kfyz_info
	end
end

return NationTaskData