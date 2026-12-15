WBwzMgr = WBwzMgr or {}
WBwzMgr.__name = "WBwzMgr"
--城池战略状态，包围/夹击
function WBwzMgr.Init()
	WBwzMgr.live = false
end

function WBwzMgr.Start()
	WBwzMgr.bwzlist = {}
	WBwzMgr.live = true
end

function WBwzMgr.Over()
	WBwzMgr.FreeList()
	WBwzMgr.live = false
end

function WBwzMgr.Free()
	WBwzMgr.FreeList()
	WBwzMgr.live = false
end

function WBwzMgr.AddBwzList(areaId,pos,tp)
	if tp == WBwzModel.BREAK then return end

	if WBwzMgr.bwzlist[areaId] == nil then
		WBwzMgr.bwzlist[areaId] = WBwzModel.new(areaId,pos,tp)
		WBwzMgr.bwzlist[areaId]:BorrowBwz()
	end
end

function WBwzMgr.PushBwz(data)
	local tp     = data.closeObj.closeType
	local areaId = data.areaId 

	if WBwzMgr.bwzlist[areaId] then
		WBwzMgr.bwzlist[areaId]:ReturnBwz()
	end
	 WBwzMgr.bwzlist[areaId] = nil
	if tp == WBwzModel.BREAK then return end

	local pos = WRoadMgr.GetCityPos(areaId)
	WBwzMgr.bwzlist[areaId] = WBwzModel.new(areaId,pos,tp)
	WBwzMgr.bwzlist[areaId]:BorrowBwz()
end

function WBwzMgr.HandBwzLive(borrows,returns)
	if WBwzMgr.live == false then return end
	for k,cityId in pairs(borrows) do
		local model = WBwzMgr.bwzlist[cityId]
		if model then
			model:BorrowBwz()
		end
	end

	for k,cityId in pairs(returns) do
		local model = WBwzMgr.bwzlist[cityId]
		if model then
			model:ReturnBwz()
		end
	end
end

function WBwzMgr.FreeList()
	if WBwzMgr.bwzlist then
		for k,wbwz in pairs(WBwzMgr.bwzlist) do
			wbwz:ReturnBwz()
		end
	end
	WBwzMgr.bwzlist = {}
end

function WBwzMgr.Test()
	local aa = {
		areaId =12,
		closeObj = {
			closeType = ""
		} 
	}
	WBwzMgr.PushBwz(aa)
end

