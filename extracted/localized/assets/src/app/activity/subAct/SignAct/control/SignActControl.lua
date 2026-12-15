local SignActControl = class("SignActControl")

function SignActControl:ctor( )
	self:Start()
end

function SignActControl:Start( )
	print("SignActControl:Start")
	self.operationQueue = {}
	self.view = require("src.app.activity.subAct.SignAct.view.SignActView").new(self)
	self.dataMgr = require("src.app.activity.subAct.SignAct.data.SignActData").new(self)
	ActivityMgr.view:SetActivityTitle(" ")
	self:LoadViewDatas()
end

function SignActControl:Over( )
	print("SignActControl:Over")
	self.operationQueue = {}
	if self.view then
		self.view:Over()
	end
	if self.dataMgr then
		self.dataMgr:Over()
	end
	self.view = nil
	self.dataMgr = nil
end

function SignActControl:LoadViewDatas( calBack )
	self:AddNetworkTask("load_view",function ( )
		if calBack then
			calBack()
		else
			self:ShowView()
		end	
		
	end)
	self.dataMgr:LoadViewDatas()
end

function SignActControl:ShowView( )
	local view_datas = self.dataMgr:GetViewDatas()
	if view_datas then
		self.view:Refresh(view_datas)
		ActivityMgr.view:ShowActivityView()
		ActivityMgr.SetTime(-1)
	end
end

function SignActControl:TryToGetRewards( type , rewardList )
	self:AddNetworkTask("get_rewards",function ( ... )
		self:GetRewards()
	end)
	self.dataMgr:SetRewards(rewardList)
	self.dataMgr:GetReward(type)
end

function SignActControl:GetRewards( )
	local rewards = self.dataMgr:GetRewards()

	if rewards then
		Utils.ShowRewards(rewards)
		self:LoadViewDatas()
	end
end

function SignActControl:AddNetworkTask( key,operate )
	self.operationQueue[key] = operate
end

function SignActControl:NetworkIsCompletedByKey( key )
	local operate = nil

	if self.operationQueue[key] then
		operate = self.operationQueue[key]
		self.operationQueue[key] = nil
		operate()
	end
end

function SignActControl:GetDailyData( idx )
	local datas = self.dataMgr:GetViewDatas()
	return datas.dailyReward[idx]
end

function SignActControl:GetCountData( idx )
	local datas = self.dataMgr:GetViewDatas()
	return datas.numReward.rewardList[idx]
end

function SignActControl:GetTodayNum()
	local dailyRewardList = self.dataMgr:GetViewDatas().dailyReward
	for i=1,#dailyRewardList do
		if dailyRewardList[i].todayReward then
			return i
		end
	end
	return 0
end

function SignActControl:EnterVip( )
	PageMgr.CloseView()
	PageMgr.OpenMgr("ChargeMgr",{ChargeMgr.types.Vip})
end

return SignActControl