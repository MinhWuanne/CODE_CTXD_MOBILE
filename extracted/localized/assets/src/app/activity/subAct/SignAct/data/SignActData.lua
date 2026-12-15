--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getSignRewardList = {sign = "sign@getSignRewardList",params = nil}
requestInfos.receiveDailySignReward = {sign = "sign@receiveDailySignReward",params = nil}
requestInfos.receiveTotalSignReward = {sign = "sign@receiveTotalSignReward",params = nil}

local SignActControl = nil

local function TimeOut( key )
	if SignActControl then
		SignActControl:NetworkIsCompletedByKey(key)
	end
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

 
local SignActData = class("SignActData")

function SignActData:ctor( mgr )
	self.view_datas = nil
	self.reward_datas = nil
	SignActControl = mgr
end



function SignActData:Over( )
	SignActControl = nil
end

function SignActData:LoadViewDatas( )
	local recv = function ( evt_data )
		-- print("SignActData:LoadViewDatas")
		-- print(getmetatable(evt_data))
		local recv_data = Network.RecvEvt(evt_data)
		-- print("SevenData:LoadDayInfo")
		-- print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetViewDatas(recv_data.data)
		else
			self.view_datas = nil
			print(recv_data.data.msg)
		end

		SignActControl:NetworkIsCompletedByKey("load_view")
	end
	local ret = Network.Send_A_2(requestInfos.getSignRewardList.sign,requestInfos.getSignRewardList.params,recv,function ( ... )
		TimeOut("load_view")
	end)

	if ret == -1 then
		TimeOut("load_view")
	end
end

function SignActData:SetViewDatas( datas )
	self.view_datas = datas
end

function SignActData:GetViewDatas(  )
	return self.view_datas
end

function SignActData:GetReward( type )
	local rewards = self.reward_datas
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- print("SevenData:LoadDayInfo")
		-- print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.reward_datas = rewards
		else
			print(recv_data.data.msg)
		end

		SignActControl:NetworkIsCompletedByKey("get_rewards")
	end
	self.reward_datas = nil
	local ret = Network.Send_A_2(requestInfos["receive"..type.."SignReward"].sign,requestInfos["receive"..type.."SignReward"].params,recv,function ( ... )
		TimeOut("get_rewards")
	end)
	if ret == -1 then
		imeOut("get_rewards")
	end
end

function SignActData:SetRewards( rewards )
	self.reward_datas = rewards
end

function SignActData:GetRewards(  )
	return self.reward_datas
end

return SignActData