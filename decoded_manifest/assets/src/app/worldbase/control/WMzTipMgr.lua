--前3天蛮族任务时蛮族占领的城池有特殊表现
WMzTipMgr = WMzTipMgr or {}
WMzTipMgr.__name = "WMzTipMgr"

function WMzTipMgr.Allow()
end

function WMzTipMgr.Init()
	WMzTipMgr.locklist = {}
end

function WMzTipMgr.Start()
end

function WMzTipMgr.Over()
	if table.GetN(WMzTipMgr.locklist) > 0 then
		for cityId,model in pairs(WMzTipMgr.locklist) do
			model:Free()
		end
	end
	WMzTipMgr.locklist = {}
end

function WMzTipMgr.IsTouchInEvt(touchType,touchpos)
    local touchpos = WViewMgr.GetDsnPos(touchpos)
    for var, wmztip in pairs(WMzTipMgr.locklist) do
        if wmztip:IsInRange(touchpos) then
           wmztip:AddEventLua(touchType,touchpos)
           return true
        end
    end
    return false
end

function WMzTipMgr.CheckMZTip(cityid)
	local mz = WMzTipMgr.locklist[cityid]
	if mz then
		mz:Free()
		WMzTipMgr.locklist[cityid] = nil
	end
end

function WMzTipMgr.Free()
	WMzTipMgr.Over()
end

function WMzTipMgr.InitLockList(arealist)
	WMzTipMgr.Over()
	for k,data in pairs(arealist) do
		WMzTipMgr.locklist[data.areaId] = WMzTipModel.new(data)
	end
end

function WMzTipMgr.Update(delta)
	for cityId,model in pairs(WMzTipMgr.locklist) do
		model:Update(delta)
	end
end

function WMzTipMgr.HandMzTipLive(borrows,returns)
	for k,cityId in pairs(borrows) do
		local model = WMzTipMgr.locklist[cityId]
		if model then
			model:BorrowMzTip()
		end
	end

	for k,cityId in pairs(returns) do
		local model = WMzTipMgr.locklist[cityId]
		if model then
			model:ReturnMzTip()
		end
	end
end