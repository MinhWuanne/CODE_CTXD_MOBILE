local LotteryActControl = class("LotteryActControl")

function LotteryActControl:ctor()
	self:Start()
end

function LotteryActControl:Start()
	self.operationQueue = {}
	self.view = require("src.app.activity.subAct.LotteryAct.view.LotteryActView").new(self)
	self.dataMgr = require("src.app.activity.subAct.LotteryAct.data.LotteryActData").new(self)
	self:loadLotteryDatas()
	self:loadShopDatas()
end

function LotteryActControl:Over()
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

function LotteryActControl:loadLotteryDatas()
	Network.Send_A_2("seekTreasure@getInfo", nil, function(evt_data)
		local recvData = Network.RecvEvt(evt_data)
		-- print("loadLotteryDatas=================>")
		-- print(recvData)
		if UserDefine.MsgRecvOK == recvData.state and recvData.data then
			self.dataMgr:setLotteryDatas(recvData.data)
			self.view:refreshLotteryLayer(self.dataMgr:getLotteryDatas())
		else
			self.dataMgr:setLotteryDatas()
		end
	end)
end

function LotteryActControl:buyLotteryCoin(coin_num)
	Network.Send_A_2("seekTreasure@buyTreasureCoin", {num = coin_num}, function(evt_data)
		local recvData = Network.RecvEvt(evt_data)
		-- print("buyLotteryCoin=================>")
		-- print(recvData)
		local old_data = self.dataMgr:getLotteryDatas()
		old_data.treasureCoinInfo.num = recvData.data.treasureCoinNum or old_data.treasureCoinInfo.num
		self.view:refreshLotteryInfo()
	end)
end

function LotteryActControl:requestLottery(times)
	Network.Send_A_2("seekTreasure@seek", {times = times}, function(evt_data)
		local recvData = Network.RecvEvt(evt_data)
		-- print("requestLottery=================>")
		-- print(recvData)
		if UserDefine.MsgRecvOK == recvData.state and recvData.data then
			self.view:setLotteryResult(recvData.data)
		else
			self.view:setLotteryResult()
		end

		self:loadLotteryDatas()
		local old_shop_data = self.dataMgr:getShopDatas()
		old_shop_data.costHas = recvData.data.nvwaStone or old_shop_data.costHas
	end)
end

function LotteryActControl:requestReward(data)
	Network.Send_A_2("seekTreasure@getReward", {taskId = data.taskId}, function(evt_data)
		local recvData = Network.RecvEvt(evt_data)
		-- print("requestReward=================>")
		-- print(recvData)
		if UserDefine.MsgRecvOK == recvData.state and recvData.data then
			data.state = 3
			self.view:setRewardResult(recvData.data.rewardItemList)
		end
	end)
end

function LotteryActControl:loadShopDatas()
	Network.Send_A_2("seekTreasure@getStoreInfo", nil, function(evt_data)
		local recvData = Network.RecvEvt(evt_data)
		-- print("loadShopDatas=================>")
		-- print(recvData)
		if UserDefine.MsgRecvOK == recvData.state and recvData.data then
			self.dataMgr:setShopDatas(recvData.data)
			self.view:refreshShopLayer(self.dataMgr:getShopDatas())
		else
			self.dataMgr:setShopDatas()
		end
	end)
end

function LotteryActControl:requestShopBuy(storeId, buy_num)
	Network.Send_A_2("seekTreasure@buy", {storeId = storeId, num = buy_num}, function(evt_data)
		local recvData = Network.RecvEvt(evt_data)
		-- print("requestShopBuy=================>")
		-- print(recvData)
		if UserDefine.MsgRecvOK == recvData.state and recvData.data then
			self:loadShopDatas()
			-- local old_shop_data = self.dataMgr:getShopDatas()
			-- old_shop_data.costHas = recvData.data.costHas or old_shop_data.costHas
			self.view:setShopResult(recvData.data.rewardItemList)
		end
	end)	
end

return LotteryActControl