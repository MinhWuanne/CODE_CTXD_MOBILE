--暗道路点管理
WTnlMgr = WTnlMgr or {}
WTnlMgr.__name = "WTnlMgr"

function WTnlMgr.Init()
	WTnlMgr.active = false
	WTnlMgr.list = {}
	WTnlMgr.roadlist = WRoadMgr.GetChnlList()
	WTnlMgr.arealist = {}
end

function WTnlMgr.AddBRoadUI(cityid)
	if WTipMgr.GetUserJzlState() == true then
		return
	end
	if not WTnlMgr.list[cityid] then
		local tnl = WCityMgr.GetTnlCity(cityid)
		if tnl == nil  then print("tnl no find；cityid="..cityid) return end
		local key = cityid > tnl and tnl.."-"..cityid or cityid.."-"..tnl
		WTnlMgr.list[cityid] = WTnlModel.new(cityid,WTnlMgr.roadlist[key])
		WTnlMgr.arealist[cityid] = true
	end
	WTnlMgr.list[cityid]:UpdatePos()
end

function WTnlMgr.ShowAllTnl()
	for cityid,bool in pairs(WTnlMgr.arealist) do
		WTnlMgr.AddBRoadUI(cityid)
	end
end

function WTnlMgr.DelBRoadUI(cityid)
	if WTnlMgr.list[cityid] then
		WTnlMgr.list[cityid]:Free()
		WTnlMgr.list[cityid] = nil
	end
end

function WTnlMgr.Start()
end

function WTnlMgr.UpdateTnlPos(cityid)
	if WTnlMgr.list[cityid] then
		WTnlMgr.list[cityid]:UpdatePos()
	end
end

function WTnlMgr.UpdatePos()
	if WTnlMgr.list ~= nil then
		for cityId,wmodel in pairs(WTnlMgr.list) do
			wmodel:UpdatePos()
		end
	end
end

function WTnlMgr.Over()
	WTnlMgr.FreeList()
end

function WTnlMgr.Free()
	WTnlMgr.FreeList()
end

function WTnlMgr.FreeList()
	for cityId,wmodel in pairs(WTnlMgr.list) do
		wmodel:Free()
	end
	WTnlMgr.list = {}
end

function WTnlMgr.FreeTnl()
	WTnlMgr.FreeList()
end
return WTnlMgr