local UpgradeActControl = class("UpgradeActControl")

function UpgradeActControl:ctor( )
	self.operationQueue = {}
	self:Start()
end

function UpgradeActControl:Start( )
	--ActivityMgr.view.root
	self.dataMgr = require("src.app.activity.subAct.UpgradeAct.data.UpgradeActData").new(self)
	self.view = require("src.app.activity.subAct.UpgradeAct.view.UpgradeActView").new(self)
	self:LoadViewDatas()
end

function UpgradeActControl:Over( )
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function UpgradeActControl:LoadViewDatas( )
	local params = {}
	params.name = "getList"
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		self:ShowView()
	end
	self.dataMgr:LoadViewInfo()
end

function UpgradeActControl:ShowView( )
	local datas = self.dataMgr:GetListDatas()
	if datas then
		self.view:Refresh(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function UpgradeActControl:GetDataByIdx( idx )
	Utils.DebugLog("Activity","UpgradeActControl:GetDataByIdx")
	local datas = self.dataMgr:GetListDatas()
	datas = datas.rewardList
	return datas[idx]
end
function UpgradeActControl:TryToGetRewards( idx )
	local data = self:GetDataByIdx(idx)
	self.dataMgr:SetRewardDatas(data.itemInfo)

	local params = {}
	params.name = "receiveReward"
	params.rewardVid = data.rewardVid
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#ChainMgr.operationQueue + 1] = function ( ... )
		self:GetRewards()
	end
	self.dataMgr:ReceiveReward()
end

function UpgradeActControl:GetRewards( )
	local rewards = self.dataMgr:GetRewardDatas()
	if rewards then
		Utils.ShowRewards({rewards})
		self:LoadViewDatas()
		if rewards.heroInfo then
			PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(rewards.heroInfo.champId))
		end
	end
end

function UpgradeActControl:NetWorkDidOver()
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal()
		table.remove(self.operationQueue,1)
	end 
end

return UpgradeActControl
