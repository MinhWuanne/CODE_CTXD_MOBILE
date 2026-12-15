--宝箱管理
WBoxMgr = WBoxMgr or {}
WBoxMgr.__name = "WBoxMgr"

function WBoxMgr.Init()
	WBoxMgr.boxlist = {}
	WBoxMgr.tbPool = {}
end

function WBoxMgr.Start()
	WBoxMgr.roadid = nil
end

function WBoxMgr.Over()
	if WBoxMgr.boxlist then
		for idx,boxModel in pairs(WBoxMgr.boxlist) do
			boxModel:Free()
		end
	end
	WBoxMgr.boxlist = {}
	WBoxMgr.tbPool = {}
	WBoxMgr.roadid = nil
end

function WBoxMgr.Free()
	WBoxMgr.Over()
end

function WBoxMgr.InitBoxList(boxdata)
	if WBoxMgr.boxlist then
		for idx,boxModel in pairs(WBoxMgr.boxlist) do
			boxModel:Free()
		end
	end
	WBoxMgr.boxlist = {}
	WBoxMgr.tbPool = {}

	if boxdata then 
		for k,v in pairs(boxdata) do
			WBoxMgr.boxlist[v.roadId] = WBoxModel.new(v)
		end
	end
	WBoxMgr.UpdatePos()
end

function WBoxMgr.CloseBoxPre()
	if WBoxMgr.boxlist then
		for idx,boxModel in pairs(WBoxMgr.boxlist) do
			boxModel:CloseBoxPre()
		end
	end
end

function WBoxMgr.IsTouchInBox(touchType,touchpos)
	local touchpos = WViewMgr.GetDsnPos(touchpos)
    for var, wbox in pairs(WBoxMgr.boxlist) do
        if wbox:IsInBox(touchpos) then
           wbox:AddEventLua(touchType,touchpos)
           return true
        end
    end
    return false
end

function WBoxMgr.UpdatePos()
	for roadId,model in pairs(WBoxMgr.boxlist) do
		model:UpdatePos()
	end
end

function WBoxMgr.PushRewards(boxdata)
	if WBoxMgr.boxlist[boxdata.roadId] then
		WBoxMgr.boxlist[boxdata.roadId]:SetRewards(boxdata.rewards)
		WBoxMgr.tbPool[boxdata.roadId] = WBoxMgr.boxlist[boxdata.roadId]
		WBoxMgr.roadid = boxdata.roadId
	end
end

function WBoxMgr.CheckOpenBox()
	if WBoxMgr.roadid then
		local box = WBoxMgr.boxlist[WBoxMgr.roadid]
		if box then
			box:OpenBox()
		end
		WBoxMgr.boxlist[WBoxMgr.roadid] = nil
		WBoxMgr.tbPool [WBoxMgr.roadid] = nil
	end
	WBoxMgr.roadid = nil
end

function WBoxMgr.Update(delta)
	if table.GetN(WBoxMgr.tbPool) == 0 then return end
	if WBoxMgr.isrun then return end
	WBoxMgr.isrun = true

	local roadId = nil
	for idx,wbox in pairs(WBoxMgr.tbPool) do
		local pos = WViewMgr.GetNodePos(wbox:GetLocalPos())
		WArmyMgr.IsMeet(pos,function()
			roadId = wbox.data.roadId
			wbox:OpenBox()
		end)
	end

	if roadId then
		WBoxMgr.boxlist[roadId] = nil
		WBoxMgr.tbPool [roadId] = nil
	end
	WBoxMgr.isrun = false
end