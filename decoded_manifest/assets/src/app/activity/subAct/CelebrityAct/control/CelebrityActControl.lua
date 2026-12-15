local CelebrityActControl = class("CelebrityActControl")

function CelebrityActControl:ctor( )
	self.operationQueue = {}
	self:Start()
end

function CelebrityActControl:Start( )
	--ActivityMgr.view.root
	self.dataMgr = require("src.app.activity.subAct.CelebrityAct.data.CelebrityActData").new(self)
	self.view = require("src.app.activity.subAct.CelebrityAct.view.CelebrityActView").new(self)
	self:LoadViewDatas()
end

function CelebrityActControl:Over( )
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function CelebrityActControl:LoadViewDatas( )
	local params = {}
	params.name = "getList"
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		self:ShowView()
	end
	self.dataMgr:LoadViewInfo()
end

function CelebrityActControl:ShowView( )
	local datas = self.dataMgr:GetListDatas()
	if datas then
		self.view:Refresh(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function CelebrityActControl:GetDataByIdx( idx )
	Utils.DebugLog("Activity","CelebrityActControl:GetDataByIdx")
	local datas = self.dataMgr:GetListDatas()
	datas = datas.rewardList
	return datas[idx]
end
function CelebrityActControl:TryToGetRewards( id )
	-- self.dataMgr:SetRewardDatas(data.itemInfo)
	local params = {}
	params.name = "receiveReward"
	params["id"] = id
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#ChainMgr.operationQueue + 1] = function ( ... )
		self:GetRewards()
	end
	self.dataMgr:ReceiveReward()
end

function CelebrityActControl:GetRewards( )
	local rewards = self.dataMgr:GetRewardDatas()
	if rewards then
		Utils.ShowRewards(rewards)
		self:LoadViewDatas()
	end
end

function CelebrityActControl:NetWorkDidOver()
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal()
		table.remove(self.operationQueue,1)
	end 
end

return CelebrityActControl
