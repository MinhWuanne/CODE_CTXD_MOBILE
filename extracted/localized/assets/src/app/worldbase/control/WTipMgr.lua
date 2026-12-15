WTipMgr = WTipMgr or {}
WTipMgr.__name = "WTipMgr"

WTipMgr.TIME_TYPELIST = {
	[WTag.TOKEN_SDL] = true,  --杀敌令
	[WTag.TOKEN_LJL] = true,  --乱击令
	[WTag.TOKEN_TCL] = true,  --屠城令
	[WTag.TOKEN_JZL] = true,  --禁足令
	[WTag.TOKEN_JGL] = true,  --进攻令
	[WTag.TOKEN_FYL] = true,  --防御令
	[WTag.TOKEN_BLL] = true,  --堡垒令
	[WTag.TOKEN_CFL] = true,  --冲锋令
}

function WTipMgr.Init()
	WTipMgr.tiplist = {}
	WTipMgr.userJzl = false
end

function WTipMgr.Start()
end

function WTipMgr.InitTokenList(tiplist)
	WTipMgr.FreeList()
	for k,data in pairs(tiplist) do
		if WTokenFunc[2][data.type] then
			WTipMgr.AddUITip(data)
			if data.type == WTag.TOKEN_QXL then
				WTnlMgr.AddBRoadUI(data.areaId)
			end
		end
	end
end

function WTipMgr.PushTip(data)
	if PlayerData.player_lv < 11 then return end
	if data and WTokenFunc[2][data.type] then 
		WTipMgr.DelUITip(data.type,data.areaId)

		if data.type == WTag.TOKEN_QXL then
			if data.leftMilsec > 0 then
				WTipMgr.AddUITip(data)
				WTnlMgr.AddBRoadUI(data.areaId)
				WTokenMgr.AddTokenData(data)
			else
				WTokenMgr.DelTokenData(data)
				WTnlMgr.DelBRoadUI(data.areaId)
				WTipMgr.UpdateQXLTip(data.areaId,data.type)
			end
		end

		if data.type == WTag.TOKEN_FHL then
			if data.leftMilsec > 0 and data.leftCount > 0 then
				WTipMgr.AddUITip(data)
				WTokenMgr.AddTokenData(data)
			else
				WTipMgr.UpdateFHLTip(data.areaId,data.type)
				WTokenMgr.DelTokenData(data)
			end
		end
		if WTipMgr.TIME_TYPELIST[data.type] == true then
			if data.leftMilsec > 0 then
				WTokenMgr.AddTokenData(data)
				WTipMgr.AddUITip(data)
			else
				WTokenMgr.DelTokenData(data)
				WTipMgr.DelUITip(data.areaId)
			end
		end

		if data.type == WTag.TOKEN_JXL then
			if data.leftMilsec > 0 then
				WTipMgr.AddUITip(data)
				WTokenMgr.AddTokenData(data)
			else
				WTokenMgr.DelTokenData(data)
			end
		end
		WTokenMgr.CheckJLBtn()
	end
end

function WTipMgr.AddUITip(data)
	local tp,id = data.type,data.areaId
	if not WTipMgr.tiplist[tp] then
		WTipMgr.tiplist[tp] = {}
	end
	if not WTipMgr.tiplist[tp][id] then
		if tp == WTag.TOKEN_QXL then
			data.cntdown = true
		end
		if tp == WTag.TOKEN_FHL then
			data.isuse = true
		end
		WTipMgr.tiplist[tp][id] = WTipModel.new(data)
	end
	WTipMgr.tiplist[tp][id]:BorrowTip()
end

function WTipMgr.DelUITip(tp,id)
	if WTipMgr.tiplist[tp] then 
		local wtip = WTipMgr.tiplist[tp][id]
		if wtip then 
			wtip:ReturnTip()
			WTipMgr.tiplist[tp][id] = nil
		end
	end
	if tp == WTag.TOKEN_QXL then
		WTnlMgr.DelBRoadUI(id)
	end
end

function WTipMgr.DelUITipByTp(tp)
	if WTipMgr.tiplist == nil then return end
	local list = WTipMgr.tiplist[tp]
	if list and table.nums(list) > 0 then 
		for k,wtip in pairs(list) do
			wtip:ReturnTip()
		end
	end
	if tp == WTag.TOKEN_QXL then
		WTnlMgr.FreeList()
	end
	WTipMgr.tiplist[tp] = nil
end


function WTipMgr.GetTipInfo(tp,id)
	if WTipMgr.tiplist[tp] then
		return WTipMgr.tiplist[tp][id]
	end
	return nil
end

function WTipMgr.GetCntDownTime(tp,id)
	if WTipMgr.tiplist[tp] then
		local wtip = WTipMgr.tiplist[tp][id]
		if wtip then
			return wtip:GetCntDownTime()
		end
	end
	return 0
end

function WTipMgr.FreeList()
	for k,tiplist in pairs(WTipMgr.tiplist) do
		for k,wtip in pairs(tiplist) do
			wtip:ReturnTip()
		end
	end
	WTipMgr.tiplist = {}
	WTipMgr.userJzl = false
end

function WTipMgr.Over()
	WTipMgr.FreeList()
end

function WTipMgr.Free()
	WTipMgr.FreeList()
end

function WTipMgr.Update(delta)
	for k,tiplist in pairs(WTipMgr.tiplist) do
		for k,wtip in pairs(tiplist) do
			wtip:Update(delta)
		end
	end
end

--更新奇袭令
function WTipMgr.UpdateQXLTip(cityid,tp)
    local info = WTipMgr.GetTipInfo(WTag.TOKEN_QXL,cityid)
	local tp,id = tp,cityid
	if not WTipMgr.tiplist[tp] then
		WTipMgr.tiplist[tp] = {}
	end
	if not WTipMgr.tiplist[tp][id] then
		if info == nil then 
			info = {}
			info.areaId = id
			info.type   = tp
			info.leftMilsec   = 0
			info.cdLeftMilsec = 0
			info.hasResponsed = 0
			info.cntdown = false  
		else
			info.cntdown = true
		end
		WTipMgr.tiplist[tp][id] = WTipModel.new(info)
	end
	WTipMgr.tiplist[tp][id]:BorrowTip()
	WTnlMgr.UpdateTnlPos(cityid)
end

--更新复活令
function WTipMgr.UpdateFHLTip(cityid,tp)
    local info = WTipMgr.GetTipInfo(WTag.TOKEN_FHL,cityid)
	local tp,id = tp,cityid
	if not WTipMgr.tiplist[tp] then
		WTipMgr.tiplist[tp] = {}
	end
	if not WTipMgr.tiplist[tp][id] then
		if info == nil then 
			info = {}
			info.areaId = id
			info.type   = tp
			info.isuse  = false
		else
			info.isuse  = true
		end
		WTipMgr.tiplist[tp][id] = WTipModel.new(info)
	end
	WTipMgr.tiplist[tp][id]:BorrowTip()
end

function WTipMgr.HandTipLive(borrows,returns)
	for k,cityId in pairs(borrows) do
		for tp,models in pairs(WTipMgr.tiplist) do
			for id,model in pairs(models) do
				if id == cityId then
					model:BorrowTip()
				end
			end
		end
	end

	for k,cityId in pairs(returns) do
		for tp,models in pairs(WTipMgr.tiplist) do
			for id,model in pairs(models) do
				if id == cityId then
					model:ReturnTip()
				end
			end
		end
	end
end

function WTipMgr.GetUserJzlState()
	return WTipMgr.userJzl
end

function WTipMgr.PushJzlState(data,isinit)
	if data == nil then return end

	if data.start == true then
		WTipMgr.userJzl = true
		WTnlMgr.FreeList()
		WCityMgr.FreeMbqList()
	else
		if isinit == true then return end
		WTipMgr.userJzl = false
		WTnlMgr.FreeList()
		WCityMgr.FreeMbqList()
		if WNTaskMgr.GetNTaskState() == true then
			return
		end
		if WJjbhMgr.IsSummer() == true then
			WTnlMgr.ShowAllTnl()
		end
		WCityMgr.ShowMbqList()
	end
end
