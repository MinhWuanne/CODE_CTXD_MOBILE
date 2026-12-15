WHsmbMgr = WHsmbMgr or {}
WHsmbMgr.__name = "WHsmbMgr"

function WHsmbMgr.Init()
	WHsmbMgr.hsmbmodel = nil
end

function WHsmbMgr.Start()
end

function WHsmbMgr.Over()
	WHsmbMgr.FreeHsmb()
end

function WHsmbMgr.Free()
	WHsmbMgr.FreeHsmb()
end


function WHsmbMgr.FreeHsmb()
	if WHsmbMgr.hsmbmodel then
		WHsmbMgr.hsmbmodel:ReturnHsmb()
		WHsmbMgr.hsmbmodel = nil
	end
	WMiniMgr.OverHsmbMark()
end

function WHsmbMgr.Update(delta)
	if WHsmbMgr.hsmbmodel then
		WHsmbMgr.hsmbmodel:Update(delta)
	end
end

function WHsmbMgr.InitHsmb(data)
	WHsmbMgr.FreeHsmb()
	WHsmbMgr.hsmbmodel = WHsmbModel.new(data)
	WHsmbMgr.hsmbmodel:BorrowHsmb()
	WMiniMgr.InitHsmbMark(WHsmbMgr.hsmbmodel.pos)
end

function WHsmbMgr.HandHsmbLive(borrows,returns)
	if WHsmbMgr.hsmbmodel == nil then return end

	for k,cityId in pairs(borrows) do
		if cityId == WHsmbMgr.hsmbmodel.areaId then
			WHsmbMgr.hsmbmodel:BorrowHsmb()
		end
	end

	for k,cityId in pairs(returns) do
		if cityId == WHsmbMgr.hsmbmodel.areaId then
			WHsmbMgr.hsmbmodel:ReturnHsmb()
		end
	end
end
