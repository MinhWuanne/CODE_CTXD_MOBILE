local RankActControl = class("RankActControl")
function RankActControl:ctor( )
	self.operationQueue = {}
	self:Start()
end

function RankActControl:Start( )
	--ActivityMgr.view.root
	self.dataMgr = require("src.app.activity.subAct.RankAct.data.RankActData").new(self)
	self.view = require("src.app.activity.subAct.RankAct.view.RankActView").new(self)
	-- self:LoadViewDatas()
	print("RankActControl:Start")
	self:LoadViewInfo()
end

function RankActControl:Over( )
	self.view:Over()
	self.view = nil
	self.dataMgr = nil
	self.operationQueue = {}
end

function RankActControl:SwitchViewByIdx( idx )

	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		self:ShowView()
	end
	self.dataMgr:LoadViewInfoByIdx(idx)
end

function RankActControl:LoadViewInfo(  )
	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		self:ShowView()
	end
	self.dataMgr:LoadRankInfo()
end

function RankActControl:CheckShowRankView( )

	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		local rankInfos = self.dataMgr:GetRankInfo()
		if not rankInfos then
			self.view.tab:InitTab(0)
		else
			self:ShowView()
		end 

	end
	self.dataMgr:LoadOtherDatas()

end

function RankActControl:ShowView( )
	local datas = self.dataMgr:GetListDatas()
	if datas then
		self.view:Refresh(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function RankActControl:GetDataByIdx( idx )
	local datas = self.dataMgr:GetListDatas()
	datas = datas.secRewards
	return datas[idx]
end
function RankActControl:TryToGetRewards( )
	local data = self:GetDataByIdx(idx)
	-- self.dataMgr:SetRewardDatas(data.rewardNum)
	self.operationQueue[#ChainMgr.operationQueue + 1] = function ( ... )
		self:GetRewards()
	end
	self.dataMgr:GetRewards()
end

function RankActControl:GetAllRankInfo( )
	return self.dataMgr:GetRankInfo()
end

function RankActControl:GetRewards( )
	local rewards = self.dataMgr:GetRewardDatas()
	if rewards then
		Utils.ShowRewards(rewards)
		self:ShowView()
	end
end

function RankActControl:NetWorkDidOver()
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal()
		table.remove(self.operationQueue,1)
	end 
end

function RankActControl:GetRedDatas( )
	return self.dataMgr:GetRedDatas()
end

function RankActControl:GetRankShowIdx(  )
	return self.dataMgr:GetRankShowIdx()
end

return RankActControl
