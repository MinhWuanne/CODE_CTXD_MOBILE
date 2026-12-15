--[[
	相关的请求的协议信息
]]
local requestInfos = {}

local function ResetRequest(  )
	requestInfos.getUIInfo = {sign = "newWeek@getUIInfo"}
	requestInfos.getInfo = {sign = "weekly@getInfo",params = {day = 1}}
	requestInfos.getRewards = {sign = "weekly@getRewards",params = {taskId = 0,args = ""}}

	requestInfos.getNewInfo = {sign = "newWeek@getInfo",params = {day = 1}}
	requestInfos.getNewRewards = {sign = "newWeek@getRewards",params = {taskId = 0,args = ""}}

	requestInfos.getSingleUIInfo = {sign = "newWeekly@getUIInfo",params = nil}
	requestInfos.getSingleInfo = {sign = "newWeekly@getInfo",params = {day = 1}}
	requestInfos.getSingleRewards = {sign = "newWeekly@getRewards",params = {taskId = 0,args = ""}}
end



local function TimeOut( )
	SevenMgr.NetWorkDidFinish()
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local checkRequestParams = function ( request )
	Utils.DebugLog("Seven","checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			Utils.DebugLog("Seven",k)
			Utils.DebugLog("Seven",v)
		end
	end

end

local SevenData = class("SevenData")


function SevenData:ctor(dynamic,is_new)
	self.ListDatas = nil
	ResetRequest()
	if dynamic then
		print("dynamic")
		if is_new then
			print("is_new")
			requestInfos.getUIInfo = requestInfos.getSingleUIInfo
			requestInfos.getInfo = requestInfos.getSingleInfo
			requestInfos.getRewards = requestInfos.getSingleRewards
		else
			print("is_old")
			requestInfos.getInfo = requestInfos.getNewInfo
			requestInfos.getRewards = requestInfos.getNewRewards
		end
	else
		print("other")
		requestInfos.getInfo = {sign = "weekly@getInfo",params = {day = 1}}
		requestInfos.getRewards = {sign = "weekly@getRewards",params = {taskId = 0,args = ""}}
	end
end

function SevenData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function SevenData:LoadUIInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven","SevenData:LoadDayInfo")
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetUIInfo(recv_data.data)
		else
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		SevenMgr.NetWorkDidFinish()
	end
	self.ui_info = nil
	local ret = Network.Send_A_2(requestInfos.getUIInfo.sign,requestInfos.getUIInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
	Utils.DebugLog("Seven","SevenData:LoadListDatas")
end

function SevenData:SetUIInfo( datas )
	self.ui_info = datas
end

function SevenData:GetUIInfo(  )
	return self.ui_info
end

function SevenData:LoadDayInfo()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven","SevenData:LoadDayInfo")
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetDayInfo(recv_data.data)
			self:SetRedDatas(recv_data.data.redPointStr)
			self:SetFinishDatas(recv_data.data.allComplated)
		else
			self.info_day = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		SevenMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getInfo.sign,requestInfos.getInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
	Utils.DebugLog("Seven","SevenData:LoadListDatas")
end

function SevenData:SetDayInfo( datas )
	self.info_day = datas
	local list = nil
	local rules =nil
	local ele = nil
	local log = true
	for i=1,#self.info_day.list do
		list = self.info_day.list[i].tasks

		-- for i=1,#list do
		-- 	ele = list[i]
		-- 	ele.pos = i
		-- 	ele.rewardList[1].useResult = nil
		-- end
		--{"completed",false},{"completed",true},
		rules = {"state"}--前往，可领取，未达成，已领取
		self:SortDataBySortInfo(rules,list)
		-- log = false
	end
end

function SevenData:GetDayList( idx )
	local list = self.info_day.list[idx]
	return list
end

function SevenData:SetRedDatas( red_string )
	local function split( string )
		local arrs = {}
	    local pos_s,pos_e = string.find(string,",")
	    local pos_f = 0
	    local sub = nil
	    while pos_s do
	    	sub = string.sub(string,pos_f,pos_s - 1)
	    	if tonumber(sub) ~= nil then
	    		arrs[sub] = tonumber(sub)
	    	end
	        pos_f = pos_e + 1
	        pos_s,pos_e = string.find(string,",",pos_f)
	    end
	    sub = string.sub(string,pos_f)
	    if tonumber(sub) ~= nil then
    		arrs[sub] = tonumber(sub)
    	end
	    return arrs
	end

	self.red_datas = split(red_string)
	self:CheckSubRedDatas(requestInfos.getInfo.params.day)
end

function SevenData:GetRedDatas(  )
	return self.red_datas
end

function SevenData:CheckSubRedDatas( day )
	if day == 0 then
		day = self.info_day.showDay
	end

	if not self.red_datas or not self.red_datas[tostring(day)] then
		self.red_sub_datas = nil
		return
	end
	self.red_sub_datas = {}
	local list = self.info_day.list
	local tasks = nil
	local task = nil

	for i=1,#list do
		tasks = list[i].tasks
		local red = false
		for i=1,#tasks do
			task = tasks[i]
			if task.state == 2 and task.requestList[1].completed then
				red = true
				break
			end
		end
		self.red_sub_datas[i] = red
	end
end

function SevenData:GetSubRedData( idx )
	local red = false
	if self.red_sub_datas then
		red = self.red_sub_datas[idx]
	end
	return red
end

function SevenData:SetFinishDatas( finish_string )
	local function split( string )
		local arrs = {}
		if not type(string) ~= "string" then
			return arrs
		end
	    local pos_s,pos_e = string.find(string,",")
	    local pos_f = 0
	    local sub = nil
	    while pos_s do
	    	sub = string.sub(string,pos_f,pos_s - 1)
	    	if tonumber(sub) ~= nil then
	    		arrs[sub] = tonumber(sub)
	    	end
	        pos_f = pos_e + 1
	        pos_s,pos_e = string.find(string,",",pos_f)
	    end
	    sub = string.sub(string,pos_f)
	    if tonumber(sub) ~= nil then
    		arrs[sub] = tonumber(sub)
    	end
	    return arrs
	end

	self.finish_datas = split(finish_string)
	self:CheckSubFinishDatas(requestInfos.getInfo.params.day)
end

function SevenData:GetFinishDatas( )
	return self.finish_datas or {}
end

function SevenData:CheckSubFinishDatas( day )
	if day == 0 then
		day = self.info_day.showDay
	end

	-- if not self.finish_datas or not self.finish_datas[tostring(day)] then
	-- 	self.finish_datas = nil
	-- 	return
	-- end
	self.finish_sub_datas = {}
	local list = self.info_day.list
	local tasks = nil
	local task = nil


	for i=1,#list do
		tasks = list[i].tasks
		local finish = true
		local idx = i
		for i=1,#tasks do
			task = tasks[i]
			if task.state ~= 3 then
				finish = false
				break
			end
		end
		self.finish_sub_datas[i] = finish
	end
end

function SevenData:GetSubFinishData( idx )
	local finish = false
	if self.finish_sub_datas then
		finish = self.finish_sub_datas[idx]
	end
	return finish
end

function SevenData:GetDayListInfoByIdx( idx_tab,idx )

	local list = self:GetDayList(idx_tab)
	local info = list.tasks[idx]
	return info
end


function SevenData:GetDayInfo( )
	return self.info_day
end


function SevenData:LoadHelpInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetHelpInfo(recv_data.data)
		else
			self.info_help = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		SevenMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getInfo.sign,requestInfos.getInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function SevenData:Integrate( datas )
	Utils.DebugLog("Seven","SevenData:Integrate")
	local tempDatas = clone(datas.list)
	local tasks = tempDatas[1].tasks

	local results = {{}}
	local temp = {}
	local rewardList = nil
	local reward = nil
	results[1] = { requestList = {},rewardList = {}}
	for i=1,#tasks do
		rewardList = tasks[i].rewardList
		for i=1,#rewardList do
			reward = rewardList[i]
			local type = reward.type
			local id = reward.itemId
			if not temp[type * 10000 + id] then
				temp[type * 10000 + id] = reward
				results[1].rewardList[#results[1].rewardList + 1] = reward
			else
				temp[type * 10000 + id].num = temp[type * 10000 + id].num + reward.num
			end
		end
	end
	
	local datas = {list = {{name = "seven_login_reward_tip",tasks = results}}}

	temp = {}
	results = {{}}
	results[1] = { requestList = {},rewardList = {}}
	for i=2,#tempDatas do
		tasks = tempDatas[i].tasks
		for i=1,#tasks do
			rewardList = tasks[i].rewardList
			for i=1,#rewardList do
				reward = rewardList[i]
				local type = reward.type
				local id = reward.itemId
				if not temp[type * 10000 + id] then
					temp[type * 10000 + id] = reward
					results[1].rewardList[#results[1].rewardList + 1] = reward
				else
					temp[type * 10000 + id].num = temp[type * 10000 + id].num + reward.num
				end
			end
		end
	end

	if #results[1].rewardList > 0 then
		datas.list[2] = {name = "seven_mission_reward_tip",tasks = results}
	end

	return datas
end

function SevenData:SetHelpInfo( info )
	self.info_help = info
end

function SevenData:GetHelpInfo(  )
	return self.info_help
end

function SevenData:TryToGetRewards()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetDayInfo(recv_data.data)
			self:SetRedDatas(recv_data.data.redPointStr)
			self:SetFinishDatas(recv_data.data.allComplated)
			self.is_get = true
		else
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		SevenMgr.NetWorkDidFinish()
	end
	self.is_get = false
	local ret = nil
	if requestInfos.getRewards.params.args == "" then
		ret = Network.Send_A_2(requestInfos.getRewards.sign,{taskId = requestInfos.getRewards.params.taskId},recv,TimeOut)
		if ret == -1 then
			TimeOut()
		end
		return
	end

	ret = Network.Send_A_2(requestInfos.getRewards.sign,requestInfos.getRewards.params,recv,TimeOut)

	if ret == -1 then
		TimeOut()
	end
end

function SevenData:IsGet( )
	return self.is_get
end

function SevenData:GetTableFormString( str,segment )

	if not str or not segment then

		return nil
	end

	local table = {}
	local temp = clone(str)
	local pos_s,pos_e = string.find(str,segment)
	local pos_f = 0
	while pos_s do
        table[#table + 1] = string.sub(temp,pos_f,pos_s - 1)
        pos_f = pos_e + 1
        pos_s,pos_e = string.find(temp,segment,pos_f)
    end

    table[#table + 1] = string.sub(temp,pos_f)

    return table
end

local COMPARERESLUT = {Unknown = 0 , FristMatch = true, SecondMatch = false}
--目标值匹配
local function TargetValueMatch( v1,v2,target )
	local result = COMPARERESLUT.Unknown
	if v1 ~= v2 then
		if v1 == target then
			result = COMPARERESLUT.FristMatch
		elseif v2 == target  then
			result = COMPARERESLUT.SecondMatch
		end

	end
	return result
end

--bool值匹配
local function BoolCompare( b1,b2 )
	local result = COMPARERESLUT.Unknown
	if b1 ~= b2 then
		result = b1 == true and COMPARERESLUT.FristMatch or COMPARERESLUT.SecondMatch
	end
	return result
end
--数字比较
local function NumberCompare( n1,n2,coefficient_sort )
	local result = COMPARERESLUT.Unknown
	if n1 ~= n2 then
		result = tonumber(n1) * coefficient_sort >= tonumber(n2) * coefficient_sort and COMPARERESLUT.FristMatch or COMPARERESLUT.SecondMatch
	end
	return result
end

local function Sort( table,compare_func )

	if not table or not compare_func then
		return
	end
	local temp = nil
	local ele_1 = nil
	local ele_2 = nil
	for i=1,#table do
		ele_1 = table[i]
		for j=i + 1,#table do
			ele_2 = table[j]
			if not compare_func(ele_1,ele_2) then
				table[i] = ele_2
				table[j] = ele_1
				ele_1 = ele_2
			end
		end
		-- Utils.DebugLog("Seven","选定"..i)
		-- Utils.DebugLog("Seven",ele_1.intro)
	end
end

--前往，可领取，未达成，已领取
function SevenData:SortDataBySortInfo( sortInfos , datas,revert,isLog)
	if not sortInfos or not datas then
		return
	end
	local coefficient_sort = 1	

	local function LSW( ... )
		if not isLog then
			return
		end
		Utils.DebugLog("Seven",...)
	end

	if revert then
		coefficient_sort = -1
	end
	

	local sortLogic = function ( t1,t2 )

		local result  = true
		LSW("比较")
		LSW(t1.intro)
		LSW(t2.intro)

		if t1.state * t2.state == 12 then
			if t1.state == 3 then
				LSW("3t2")
				return false
			else
				LSW("3t1")
				return true
			end
		end
		
		if  t1.state < t2.state then
			LSW("1")
			return true
		elseif t1.state > t2.state then
			LSW("2")
			return false
		end

		if t1.completed ~= t2.completed then
			if t1.completed then
				LSW("completed2")
				return true
			else
				LSW("completed1")
				return false
			end
		end

		if t1.taskId > t2.taskId then
			return false
		end

		return result
	end
	Sort(datas,sortLogic)
end
--[[
local sortLogic = function ( t1,t2 )
		if t1 == t2 then
			return true
		end
		LSW("当前数组为:")
		LSW(datas)
		local keys = nil
		local key = nil
		local sortInfo = nil
		local data_1 ,data_2 = t1,t2
		local v_1,v_2 = nil,nil
		local v_type = nil
		local result = false
		local value_target = nil
		for i=1,#sortInfos do
			--获得排序字段信息
			sortInfo = sortInfos[i]
			value_target = nil
			data_1 ,data_2 = t1,t2
			if type(sortInfo) == "table" then
				key = sortInfo[1]
				value_target = sortInfo[2]
			else
				key = sortInfo
			end 

			keys = self:GetTableFormString(key , ",")
			--获得目标数据
			for i=1,#keys do
				key = keys[i]
				data_1 = data_1[key]
				data_2 = data_2[key]
			end

			v_1,v_2 = data_1,data_2
			v_type = type(v_1)
			LSW("当前key:   "..key..":"..tostring(value_target))
			--开始比较
			if type(value_target) ~= "nil" then

				result = TargetValueMatch(v_1,v_2,value_target)
				-- if key == "completed" and result == COMPARERESLUT.FristMatch and t1.state ~= 2  then
				-- 	result = COMPARERESLUT.Unknown
				-- elseif key == "completed" and result == COMPARERESLUT.SecondMatch and t2.state ~= 2 then
				-- 	result = COMPARERESLUT.Unknown
				-- end
				if result ~= COMPARERESLUT.Unknown then
					LSW("选中"..tostring(result))
					return result
				end
				-- LSW("无法比较:")
				-- LSW(t1)
				-- LSW(t2)
			elseif v_type == "boolean" then
				result = BoolCompare(v_1,v_2)
				if result ~= COMPARERESLUT.Unknown then
					return result
				end
			else
				result = NumberCompare(v_1,v_2,coefficient_sort)
				LSW("选中N"..tostring(result))
				LSW(t1.intro)
				LSW(t2.intro)
				if result ~= COMPARERESLUT.Unknown then
					return result
				end
			end
		end
		LSW("位置比较:")
		LSW(t1.intro)
		LSW(t2.intro)
		if t1.pos > t2.pos then
			result = false
		else
			result = true
		end

		return result
	end
]]

return SevenData
