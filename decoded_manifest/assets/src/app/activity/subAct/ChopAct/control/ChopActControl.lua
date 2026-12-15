local ChopActControl = class("ChopActControl")
function ChopActControl:ctor( )
	self.operationQueue = {}
	self:Start()
end

function ChopActControl:Start( )
	--ActivityMgr.view.root
	self.dataMgr = require("src.app.activity.subAct.ChopAct.data.ChopActData").new(self)
	self.view = require("src.app.activity.subAct.ChopAct.view.ChopActView").new(self)
	-- self:LoadViewDatas()
	print("ChopActControl:Start")
end

function ChopActControl:Over( )
	self.view:Over()
	self.view = nil
	self.dataMgr = nil
	self.operationQueue = {}
end

function ChopActControl:LoadViewDatasByIdx( idx )

	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		self:ShowView()
	end
	self.dataMgr:LoadViewInfoByIdx(idx)
end

function ChopActControl:ShowView( )
	local datas = self.dataMgr:GetListDatas()
	if datas then
		self.view:Refresh(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function ChopActControl:TryToBuyService( idx )
	local datas = self.dataMgr:GetListDatas()
	local diamond = datas.cost
	local left = ValueModify.GetValue(ValueModify.type.diamond)

	
	if left < diamond then
		local tips = Utils.GenerateHtmlStr({"san_slg_common_charge_tip", "new_common", 35})--
		local type = datas.list[1].rewardNum.type 
		PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tips, type))
		return
	end


	self.operationQueue[#ChainMgr.operationQueue + 1] = function ( ... )
		self:BuyService()
	end
	self.dataMgr:BuyOpenService()
end

function ChopActControl:BuyService( )
	local datas = self.dataMgr:GetListDatas()
	
	if datas.isPurchased then
		self:ShowView()
	end
end

function ChopActControl:GetDataByIdx( idx )
	local datas = self.dataMgr:GetListDatas()
	datas = datas.list
	return datas[idx]
end
function ChopActControl:TryToGetServiceRewards( idx )
	local data = self:GetDataByIdx(idx)
	self.dataMgr:SetRewardDatas(data.rewardNum)
	self.select_idx = idx
	local params = {}
	params.name = "receiveOpenServiceFund"
	params.fundId = data.fundId
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#ChainMgr.operationQueue + 1] = function ( ... )
		self:GetRewards()
	end
	self.dataMgr:ReceiveOpenService()
end

function ChopActControl:TryToGetAllPlayerWelfareRewards( idx )
	local data = self:GetDataByIdx(idx)
	self.dataMgr:SetRewardDatas(data.rewards)

	self.select_idx = idx

	local params = {}
	params.name = "receiveAllPlayerWelfare"
	params.welfareId = data.welfareId
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#ChainMgr.operationQueue + 1] = function ( ... )
		self:GetRewards()
	end
	self.dataMgr:ReceiveAllPlayerWelfare()
end

function ChopActControl:GetRewards( )
	local rewards = self.dataMgr:GetRewardDatas()
	if rewards then
		Utils.ShowRewards({rewards})
		self:ShowView()
		-- self.view:ShowItem(nil,self.select_idx - 1)
		self.select_idx = nil
	end
end

function ChopActControl:NetWorkDidOver()
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal()
		table.remove(self.operationQueue,1)
	end 
end

function ChopActControl:GetRedDatas( )
	return self.dataMgr:GetRedDatas()
end

return ChopActControl
