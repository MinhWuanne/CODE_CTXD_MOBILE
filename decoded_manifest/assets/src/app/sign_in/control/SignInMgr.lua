local SignInMgr = class("SignInMgr")

function SignInMgr:Init( )
	
end

function SignInMgr:Free( )
	SignInMgr.Over()
end

function SignInMgr:Start( )
	self.operationQueue = {}
	self.dataMgr = require("src.app.sign_in.model.SignInData").new(self)
	self.view = require("src.app.sign_in.view.SignInView").new(self)
	self:LoadViewDatas(function ( ... )
		self:CheckShow()
	end)
end

function SignInMgr:CheckShow(  )
	local view_datas = self.dataMgr:GetViewDatas()
	if not view_datas then
		PageMgr.CloseView()
		return
	end
	self:ShowView()
end

function SignInMgr:Over( )
	self.operationQueue = nil
	if self.view then
		self.view:Over()
	end
	self.view = nil
	self.dataMgr = nil
end

function SignInMgr:LoadViewDatas( calBack )
	self:AddNetworkTask("load_view",function ( )
		if calBack then
			calBack()
		else
			self:ShowView()
		end	
		
	end)
	self.dataMgr:LoadViewDatas()
end

function SignInMgr:ShowView( )
	local view_datas = self.dataMgr:GetViewDatas()
	if view_datas then
		self.view:Refresh(view_datas)
	end
end

function SignInMgr:TryToGetRewards( type , rewardList )
	self:AddNetworkTask("get_rewards",function ( ... )
		self:GetRewards()
	end)
	self.dataMgr:SetRewards(rewardList)
	self.dataMgr:GetReward(type)
end

function SignInMgr:GetRewards( )
	local rewards = self.dataMgr:GetRewards()

	if rewards then
		Utils.ShowRewards(rewards)
		self:LoadViewDatas()
	end
end

function SignInMgr:AddNetworkTask( key,operate )
	self.operationQueue[key] = operate
end

function SignInMgr:NetworkIsCompletedByKey( key )
	local operate = nil

	if self.operationQueue[key] then
		operate = self.operationQueue[key]
		self.operationQueue[key] = nil
		operate()
	end
end

function SignInMgr:GetDailyData( idx )
	local datas = self.dataMgr:GetViewDatas()
	return datas.dailyReward[idx]
end

function SignInMgr:GetCountData( idx )
	local datas = self.dataMgr:GetViewDatas()
	return datas.numReward.rewardList[idx]
end

function SignInMgr:EnterVip( )
	PageMgr.CloseView()
	PageMgr.OpenMgr("ChargeMgr",{ChargeMgr.types.Vip})
end

return SignInMgr