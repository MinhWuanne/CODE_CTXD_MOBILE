local DailyGiftActControl = class("DailyGiftActControl")

function DailyGiftActControl:ctor( )
	self.operationQueue = {}
	self:Start()
end

function DailyGiftActControl:Start( )
	self.dataMgr = require("src.app.activity.subAct.DailyGiftAct.data.DailyGiftActData").new(self)
	self.view = require("src.app.activity.subAct.DailyGiftAct.view.DailyGiftActView").new(self)
	self:LoadViewDatas()
end

function DailyGiftActControl:Over( )
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function DailyGiftActControl:LoadViewDatas( )
	local params = {}
	params.name = "getList"
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		self:ShowView()
	end
	self.dataMgr:LoadViewInfo()
end

function DailyGiftActControl:ShowView( )
	local datas = self.dataMgr:GetListDatas()
	if datas then
		self.view:Refresh(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function DailyGiftActControl:GetDataByIdx( idx )
	Utils.DebugLog("Activity","DailyGiftActControl:GetDataByIdx")
	local datas = self.dataMgr:GetListDatas()
	datas = datas.giftList
	return datas[idx]
end
function DailyGiftActControl:TryToBuyGift( gift_info )
	if not gift_info or not gift_info.pid then
		return
	end	

	local params = {}
	params.name = "buyGift"
	params.pid = gift_info.pid
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#self.operationQueue + 1] = function ( ... )
		self:AddRefreshEvent()
	end
	self.dataMgr:BuyGift(gift_info)
end

function DailyGiftActControl:AddRefreshEvent( )
	local function Refresh(  )
		if not self.view then
			return
		end
		self:LoadViewDatas()
	end
	ChargeMgr.addRefreshEvent(Refresh)
end

function DailyGiftActControl:NetWorkDidOver()
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal()
		table.remove(self.operationQueue,1)
	end 
end

return DailyGiftActControl
