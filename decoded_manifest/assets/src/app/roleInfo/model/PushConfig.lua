local function GetPushDatas(  )
	local data = {}
	data.tickerText = "ticker"	--推送tickerText
	data.title 		= ""		--推送标题	
	data.texts 		= ""		--推送内容
	data.times  	= {} 	--显示时间（小时）
	data.intervals 	= {} --间隔时间（小时）
	return data
end

local PushConfigKey = {}


local function GetIdx( tab )
	return #tab + 1
end

local datas = {}
--粮食
PushConfigKey.foods = GetIdx(datas)
datas[PushConfigKey.foods] = GetPushDatas()
datas[PushConfigKey.foods].title = "push_food_title"
datas[PushConfigKey.foods].texts = "push_food_message"
datas[PushConfigKey.foods].times = {"12:00:00","18:00:00","20:00:00"}
datas[PushConfigKey.foods].intervals = {24,24,24}

--国家任务
PushConfigKey.nationtask1 = GetIdx(datas)
datas[PushConfigKey.nationtask1] = GetPushDatas()
datas[PushConfigKey.nationtask1].title = "push_nation_task1_title"
datas[PushConfigKey.nationtask1].texts = "push_nation_task1_message"
datas[PushConfigKey.nationtask1].times = {"12:20:00","19:50:00"}
datas[PushConfigKey.nationtask1].intervals = {24,24}

PushConfigKey.nationtask2 = GetIdx(datas)
datas[PushConfigKey.nationtask2] = GetPushDatas()
datas[PushConfigKey.nationtask2].title = "push_nation_task2_title"
datas[PushConfigKey.nationtask2].texts = "push_nation_task2_message"
datas[PushConfigKey.nationtask2].times = {"12:30:00","20:00:00"}
datas[PushConfigKey.nationtask2].intervals = {24,24}

--组队模式

local PushConfig = PushConfig or {}

function PushConfig.GetAllKeys( )
	return PushConfigKey
end
local serverTime = nil

function PushConfig.SynchronizeTime( time )
	print("PushConfig.SynchronizeTime")
	serverTime = time
	if serverTime then
		serverTime = serverTime / 1000
	end
end

local function getTimeByStr( str )
	local strs = string.split(str, ":")
	local time = tonumber(strs[1]) * 3600 + tonumber(strs[2]) * 60 + tonumber(strs[3])
	return time
end

function PushConfig.GetPushData( key )
	local data = clone(datas[key])

	--时间转换
	if data then
		local cur_time = nil
		if not serverTime then
			cur_time = getTimeByStr(os.date("%X", os.time()))
		else
			cur_time = serverTime
		end
		
		print("GetPushData")
		print(cur_time)
		for i=1,#data.times do
			local time = data.times[i]

			time = getTimeByStr( time )

			time = time - cur_time

			if time < 0 then
				time = time + 24 * 3600
			end
			time = os.time() + time

			print(os.date("%c", time))

			time = time * 1000
			data.times[i] = tostring(time)
		end

		for i=1,#data.intervals do
			data.intervals[i] = tostring(data.intervals[i] * 3600 * 1000)
		end
	end

	return data
end

return PushConfig