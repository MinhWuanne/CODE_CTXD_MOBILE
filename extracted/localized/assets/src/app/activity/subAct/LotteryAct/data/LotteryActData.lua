local LotteryActControl = nil

local LotteryActData = class("LotteryActData")

function LotteryActData:ctor(mgr)
	self.lottery_datas = nil
	self.shop_datas = nil
	LotteryActControl = mgr
end

function LotteryActData:Over()
	LotteryActControl = nil
end

function LotteryActData:setLotteryDatas(datas)
	self.lottery_datas = datas
end

function LotteryActData:getLotteryDatas()
	return self.lottery_datas
end

function LotteryActData:setShopDatas(datas)
	self.shop_datas = datas
end

function LotteryActData:getShopDatas()
	return self.shop_datas
end

return LotteryActData