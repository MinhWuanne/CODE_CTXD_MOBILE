ChargeMgr = tableEx("ChargeMgr",ChargeMgr)

ChargeMgr.types = {None = 0,Charge = 1 , Vip = 2}

function ChargeMgr.Init(  )
	ChargeMgr.operationQueue = {}
	ChargeMgr.localprices = {}
	ChargeMgr.type = ChargeMgr.types.None
end

function ChargeMgr.Free(  )
	ChargeMgr.localprices    = {}
	ChargeMgr.operationQueue = {}
	ChargeMgr.type = ChargeMgr.types.None
end

function ChargeMgr.Start( type )
	ChargeMgr.reqprice = false
	Utils.SetLogTagEnable("Charge",false)
	type = type or ChargeMgr.types.Charge
	ChargeMgr.tp   = type
	ChargeMgr.view = require("src.app.charge.view.ChargeView").new()
	ChargeMgr.dataMgr = require("src.app.charge.model.ChargeData").new()
	UITitle.SetTitle("ChargeMgr","charge.layout",0,"title_chongzhi")
	ChargeMgr.fresh_event = {}
	ChargeMgr.localprices = PayStoreData.GetStorePricelist()
	print("TTT：本地价格"..table.nums(ChargeMgr.localprices))
	ChargeMgr.SwitchView(ChargeMgr.tp)
end

function ChargeMgr.Over(  )
	if ChargeMgr.view then
		ChargeMgr.view:DestoryUI()
	end
	ChargeMgr.fresh_event = {}
	ChargeMgr.view = nil
	ChargeMgr.dataMgr = nil
	ChargeMgr.tp   = nil
	ChargeMgr.reqprice = false
	ChargeMgr.type = ChargeMgr.types.None
end

function ChargeMgr.SwitchView( type )
	type = type or 3 - ChargeMgr.type
	Utils.DebugLog("Charge","SwitchView")
	Utils.DebugLog("Charge",type)
	ChargeMgr.type = type
	ChargeMgr.view:CheckRedPoint()
	ChargeMgr.LoadViewInfo()
	-- if cc.PLATFORM_OS_ANDROID ~= TargetPlatform then
 --        ChargeMgr.CheckReturnInfo()
 --    end
    ChargeMgr.CheckReturnInfo()
end

function ChargeMgr.LoadViewInfo(  )
	if ChargeMgr.type == ChargeMgr.types.Charge then
		ChargeMgr.LoadChargeViewInfo()
	else
		ChargeMgr.LoadVipViewInfo()
	end	
end

function ChargeMgr.LoadChargeViewInfo( )
	ChargeMgr.operationQueue[#ChargeMgr.operationQueue + 1] = ChargeMgr.TryToShowChargeView
	ChargeMgr.dataMgr:LoadChargeViewInfo()
end

function ChargeMgr.TryToShowChargeView( )
	local data = ChargeMgr.dataMgr.info_charge

	if data then
		ChargeMgr.ShowView()
	end
end

function ChargeMgr.LoadVipViewInfo( )
	ChargeMgr.operationQueue[#ChargeMgr.operationQueue + 1] = ChargeMgr.TryToShowVipView
	ChargeMgr.dataMgr:LoadVipInfo()
end

function ChargeMgr.GetVipInfo( )
	return ChargeMgr.dataMgr.info_vip
end

function ChargeMgr.TryToShowVipView( )
	local info = ChargeMgr.dataMgr.info_vip
	if info then
		ChargeMgr.ShowView()
	end
end


function ChargeMgr.ShowView( )

	if not ChargeMgr.dataMgr.info_charge then
		ChargeMgr.LoadChargeViewInfo()
		return
	end

	ChargeMgr.view:RefrshView( ChargeMgr.type,ChargeMgr.dataMgr.info_charge )
end

function ChargeMgr.GetChargeItemInfoByIdx( idx )
	return ChargeMgr.dataMgr:GetChargeItemInfoByIdx(idx)
end

function ChargeMgr.GetChargeItemInfoBySku( sku )
	return ChargeMgr.dataMgr:GetChargeItemInfoBySku(sku)
end

--充值
function ChargeMgr.TryToBuyGoods( productInfo )

	--没有开启充值就不执行充值
	if not ConstantConfig.enablePayment then
		MessageInfo.ShowMsgError("charge_not_open_tip")
        return
    end

    local cb = nil
    if ProductLine.UseMainland and cc.PLATFORM_OS_ANDROID == TargetPlatform and SdkMgr.CallGetChargeType() == "3" then
    	cb = function ( order_id )
    		local pay_info = YmnSdkMgr.DiamondOrder(productInfo)
    		pay_info.order_id = order_id
    		ChargeMgr.view:ShowOtherPayView(pay_info)
    	end
    end
	-- body
    SdkMgr.Pay(productInfo,cb)
end

--购买vip
function ChargeMgr.TryToBuyGift( lv )
	local params = {}
	params.name = "purchaseVipGifts"
	params.vipLv = lv
	ChargeMgr.dataMgr:SetRequestParams(params)

	ChargeMgr.operationQueue[#ChargeMgr.operationQueue + 1] = ChargeMgr.BuyGiftSucc
	ChargeMgr.dataMgr:BuyVipGifts()
end

function ChargeMgr.BuyGiftSucc(  )
	if ChargeMgr.dataMgr.is_bought then
		ChargeMgr.view:ShowRewards()
		ChargeMgr.ShowView()
	end
end


function ChargeMgr.NetWorkDidFinish(  )
	local operate = ChargeMgr.operationQueue[1]
	if operate then
		table.remove(ChargeMgr.operationQueue,1)
        operate()
	end
end

function ChargeMgr.addRefreshEvent( event )
	ChargeMgr.fresh_event = ChargeMgr.fresh_event or {}
	ChargeMgr.fresh_event[#ChargeMgr.fresh_event + 1] = event
end

function ChargeMgr.CheckRefresh( )
	if ChargeMgr.fresh_event and #ChargeMgr.fresh_event > 0 then
		local event = ChargeMgr.fresh_event[1]
		event()
		table.remove(ChargeMgr.fresh_event,1)
	end

	if ChargeMgr.type == ChargeMgr.types.None then
		return
	end
	
	ChargeMgr.LoadViewInfo()
end

function ChargeMgr.CheckReturnInfo( )
	ChargeMgr.dataMgr:CheckReturnInfo()
end

function ChargeMgr.ChangeTipInfo( )
	--由于是sendB所以要判断mgr是否Over了
	if not ChargeMgr.dataMgr then
		return
	end
	local info  = ChargeMgr.dataMgr:GetReturnInfo()
	if info and ChargeMgr.view then
		ChargeMgr.view:UpdateChargeTip(info)
	end
end

function ChargeMgr.RequestReturnRewards( )
	ChargeMgr.dataMgr:ReceiveReturnedRewards()
end

function ChargeMgr.ShowReturnRewards( )
	local rewards = ChargeMgr.dataMgr:GetReturnRewards()
	local info  = ChargeMgr.dataMgr:GetReturnInfo()
	if rewards then
		Utils.ShowRewards(rewards)
		ChargeMgr.view:UpdateChargeTip(info)
		ChargeMgr.LoadViewInfo()
	end
end

function ChargeMgr.SetLocalPrices(localprices)
	print("TTT：SetLocalPrices"..Tab2String(localprices))
	ChargeMgr.localprices = localprices
	if ChargeMgr.reqprice == true then
		print("TTT：请求完价格请求服务器数据")
		ChargeMgr.reqprice = false
		Waiting.Hide()
		ChargeMgr.SwitchView(ChargeMgr.tp)
	end
end

function ChargeMgr.HandleStoreException()
	if PageMgr.GetCurMgrName() == "ChargeMgr" then
		Waiting.Hide()
		MessageInfo.ShowMsgError("charge_store_exception")
		PageMgr.CloseMgr()
	end
end

function ChargeMgr.GetPriceByIdx(idx)
	return ChargeMgr.localprices[idx]
end

function ChargeMgr.IsHaveLocalPrice()
	 return table.nums(ChargeMgr.localprices) > 0
end