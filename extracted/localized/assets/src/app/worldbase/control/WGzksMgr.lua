--国战开始(玩家都城倒计时)
WGzksMgr = WGzksMgr or {}
WGzksMgr.__name = "WGzksMgr"

WGzksMgr.maincitys = {[1] = 101,[2] = 201,[3] = 301}

function WGzksMgr.Init()
	WGzksMgr.gzlist = {}
	WGzksMgr.isActive = false
end

function WGzksMgr.Start()
	WGzksMgr.isActive = true
end

function WGzksMgr.FreeList()
	for k,wmodel in pairs(WGzksMgr.gzlist) do
		wmodel:Free()
	end
	WGzksMgr.gzlist = {}
	WGzksMgr.isActive = false
end

function WGzksMgr.Over()
	WGzksMgr.FreeList()
end

function WGzksMgr.Free()
	WGzksMgr.FreeList()
end

function WGzksMgr.InitGzksList(time)
	if not time or time < 1 then return end

	for k,wmodel in pairs(WGzksMgr.gzlist) do
		wmodel:Free()
	end
	WGzksMgr.gzlist = {}

	for forceId,cityId in pairs(WGzksMgr.maincitys) do
		if forceId == PlayerData.force then
			WGzksMgr.gzlist[cityId] = WGzksModel.new(time,cityId)
		end
	end
	WGzksMgr.isActive = true
	WGzksMgr.UpdatePos()
end

function WGzksMgr.UpdatePos()
	if WGzksMgr.isActive == false then return end
	for cityId,wgzks in pairs(WGzksMgr.gzlist) do
		wgzks:UpdatePos()
	end
end


function WGzksMgr.Update(delta)
	if WGzksMgr.isActive == false then return end

	for cityId,model in pairs(WGzksMgr.gzlist) do
		model:Update(delta)
	end
end

function WGzksMgr.OnNationTaskStart()
	WGzksMgr.Over()
end

