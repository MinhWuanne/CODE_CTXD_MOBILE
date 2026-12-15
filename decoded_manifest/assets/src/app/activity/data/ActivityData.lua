local requestInfos = {}
requestInfos.getActivityInfo = {sign = "activity@getActivityInfo",params = nil}

local ActivityData = class("ActivityData")

local function TimeOut( )
	ActivityMgr.NetWorkDidOver()
	MessageInfo.ShowMsgError("san_slg_common_time_out")
end

function ActivityData:ctor(  )

end

function ActivityData:LoadActivies( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetDatas(recv_data.data)
		else
			self.datas = nil
			print(recv_data.data.msg)
		end
		ActivityMgr.NetWorkDidOver()
	end
	local ret = Network.Send_A_2(requestInfos.getActivityInfo.sign,requestInfos.getActivityInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ActivityData:SetDatas( datas )
	-- 若不能分享，不显示分享有礼的活动
	if SdkMgr.CallGetShareEnable() then
		self.datas = datas
	else
		self.datas = {}
		for idx = 1, #datas do
			if datas[idx].typeId ~= 10 then
				table.insert(self.datas, datas[idx])
			end
		end
	end
	--
	self:LoadPseudoRed(self.datas)
	if #self.datas == 0 then
		self.datas = nil
	end
end

function ActivityData:GetDatas( )
	return self.datas
end

function ActivityData:GetDataByIdx( idx )
	return self.datas[idx]
end

function ActivityData:LoadPseudoRed( datas )
	
	local real_time = math.ceil(RoleInfoMgr.login_time / 1000) + (os.clock() - RoleInfoMgr.login_clock )

	for i=1,#datas do
		local data = datas[i]
		if data.isShowPseudoRed then
			print(data)
			local typeId = data.typeId
			local activityId = data.activityId
			local key = typeId * 10000 + activityId
			key = PlayerData.uniqueId .. key
			local time = RoleLocalData.GetValueForKey(key.."_time")
			local value = RoleLocalData.GetValueForKey(tostring(key))
			local dis_day = 0
			if time and time:len() > 1 then
				time = tonumber(time)
				print(time)
				print(real_time)
				print(os.date("%m",time))
				print(os.date("%d",time))
				dis_day = tonumber(os.date("%d",real_time)) * 30 - tonumber(os.date("%d",time)) * 30 + tonumber(os.date("%m",real_time)) - tonumber(os.date("%m",time))
				if dis_day > 0 then
					time = tostring(real_time)
					value = true
					RoleLocalData.SetValueForKey(key.."_time",time)
					RoleLocalData.SetValueForKey(tostring(key),value)
				else
					data.isShowPseudoRed = value
				end
			else
				time = tostring(real_time)
				RoleLocalData.SetValueForKey(key.."_time",time)
				RoleLocalData.SetValueForKey(tostring(key),data.isShowPseudoRed)
			end
		end
	end
end

function ActivityData:SetPseudoRed( idx ,value )
	local real_time = math.ceil(RoleInfoMgr.login_time / 1000) + (os.clock() - RoleInfoMgr.login_clock )
	local data = self.datas[idx]
	if not data.activityId then
		return
	end
	local key = data.typeId * 10000 + data.activityId
	key = PlayerData.uniqueId .. key
	data.isShowPseudoRed = value
	RoleLocalData.SetValueForKey(key.."_time",tostring(real_time))
	RoleLocalData.SetValueForKey(tostring(key),value)
end

return ActivityData