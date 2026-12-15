local MonthCardControl = class("MonthCardControl")

function MonthCardControl:ctor( )
	self.operationQueue = {}
	self:Start()
end

function MonthCardControl:Start( )
	self.dataMgr = require("src.app.activity.subAct.MonthCard.data.MonthCardData").new(self)
	self.view = require("src.app.activity.subAct.MonthCard.view.MonthCardView").new(self)
	self:LoadViewDatas()
end

function MonthCardControl:Over( )
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function MonthCardControl:LoadViewDatas( )
	local params = {}
	params.name = "getList"
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		self:ShowView()
	end
	self.dataMgr:LoadViewInfo()
end

function MonthCardControl:ShowView( )
	local datas = self.dataMgr:GetListDatas()
	if datas then
		self.view:Start(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function MonthCardControl:GetDataByIdx(idx)
	Utils.DebugLog("Activity","MonthCardControl:GetDataByIdx")
	local datas = self.dataMgr:GetListDatas()
	return datas[idx]
end

function MonthCardControl:TryToGetRewards(idx)
	local data = self:GetDataByIdx(idx)

	local params = {}
	params.name = "receiveReward"
	params.cardId = data.cardId
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#ChainMgr.operationQueue + 1] = function ( ... )
		self:GetRewards()
	end
	self.dataMgr:ReceiveReward()
end

function MonthCardControl:GetRewards( )
	local rewards = self.dataMgr:GetRewardDatas()
	if rewards then
		Utils.ShowRewards({rewards})
		self:LoadViewDatas()
		if rewards.heroInfo then
			PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(rewards.heroInfo.champId))
		end
	end
end

function MonthCardControl:NetWorkDidOver()
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal()
		table.remove(self.operationQueue,1)
	end 
end

return MonthCardControl
