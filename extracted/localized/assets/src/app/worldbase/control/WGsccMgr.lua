--闪电战
WGsccMgr = WGsccMgr or {}
WGsccMgr.__name = "WGsccMgr"

function WGsccMgr.Init()
	WGsccMgr.list = {}
	WGsccMgr.live = false
end

function WGsccMgr.Start()
	WGsccMgr.live = true
end

function WGsccMgr.Over()
	WGsccMgr.FreeList()
	WGsccMgr.live = false
end

function WGsccMgr.Free()
	WGsccMgr.FreeList()
	WGsccMgr.live = false
end

function WGsccMgr.InitJshlList(result)
	if result and result.taskId == WTag.TASK_SDGS then
		if result.taskData5.taskState == 2 then
			WGsccMgr.FreeList()
			WMiniMgr.RemoveSdzMarks()
			local turns = result.taskData5.turns
			for k,turn in pairs(turns) do
				for k,req in pairs(turn.requestList) do
					WGsccMgr.AddJshlMark(req.areaId,req.mode,turn.leftMilsec,req.requestName,turn.isQuick)
					WMiniMgr.AddSdzMark(req.areaId,req.mode,turn.isQuick)
				end
			end
		else
			WGsccMgr.FreeList()
		end
	end

	if result and result.taskId == WTag.TASK_GSCC then
		if result.taskData1.taskState == 2 then
			WGsccMgr.FreeList()
			WMiniMgr.RemoveSdzMarks()
			local reqlist  = result.taskData1.requestList
			local cntdown  = result.taskData1.leftMilsec
			for k,req in pairs(reqlist) do
				WGsccMgr.AddJshlMark(req.areaId,req.mode,cntdown,req.requestName,false)
				WMiniMgr.AddSdzMark(req.areaId,req.mode,false)
			end
		else
			WGsccMgr.FreeList()
		end
	end
end

function WGsccMgr.Update(delta)
	if not WGsccMgr.live then return end
	for k,wmodel in pairs(WGsccMgr.list) do
		wmodel:Update(delta)
	end
end

function WGsccMgr.UpdateNationTask(data)
	if data and data.taskData5 and data.taskData5.taskState ~= 2 then
	    WGsccMgr.FreeList()
	    WMiniMgr.RemoveSdzMarks()
	    return
	end
	if data and data.taskData1 and data.taskData1.taskState ~= 2 then
	    WGsccMgr.FreeList()
	    WMiniMgr.RemoveSdzMarks()
	    return
	end
	WGsccMgr.InitJshlList(data)
end

function WGsccMgr.AddJshlMark(areaId,mode,time,task,quick)
    WGsccMgr.DelSdzMark(areaId)
    WGsccMgr.list[areaId] = WGsccModel.new(areaId,mode,time,task,quick)
    WGsccMgr.list[areaId]:BorrowGscc()
end

function WGsccMgr.DelSdzMark(areaId)
	if WGsccMgr.list[areaId] then
		WGsccMgr.list[areaId]:ReturnGscc()
		WGsccMgr.list[areaId] = nil
	end
end

function WGsccMgr.FreeList()
	for k,model in pairs(WGsccMgr.list) do
		model:ReturnGscc()
	end	
	WGsccMgr.list = {}
end


function WGsccMgr.HandGsccLive(borrows,returns)
	if WGsccMgr.live == false then return end
	for k,cityId in pairs(borrows) do
		local model = WGsccMgr.list[cityId]
		if model then
			model:BorrowGscc()
		end
	end

	for k,cityId in pairs(returns) do
		local model = WGsccMgr.list[cityId]
		if model then
			model:ReturnGscc()
		end
	end
end

function WGsccMgr.GetSdzMark(cityid,state,quick)
	local lbmsg = display.newText()
    local attr = lbmsg:GetTextData()
    attr:SetHorAligment(1)

    local jshlmark = display.newFrame()
    jshlmark:NotReleaseByParent()
    jshlmark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
    if state == 1 then
    	jshlmark:SetFrame(quick == true and "guojiarenwu_shandian_gong" or "shijie_map_icon_gong")
    	if quick == true then
			attr:SetText(Utils.GetString("nation_task_gscc_title_gong"))
			attr:SetFontTemplate("new_shandian_hong")
			attr:SetFontSize(24)
		else
			attr:SetText(Utils.GetString("nation_task_gong"))
			attr:SetFontTemplate("new_common")
			attr:SetFontSize(18)
		end
    else
    	jshlmark:SetFrame(quick == true and "guojiarenwu_shandian_shou" or "shijie_map_icon_shou")
    	if quick == true then
			attr:SetText(Utils.GetString("nation_task_gscc_title_shou"))
			attr:SetFontTemplate("new_shandian_lv")
			attr:SetFontSize(24)
		else
			attr:SetText(Utils.GetString("nation_task_shou"))
			attr:SetFontTemplate("new_common")
			attr:SetFontSize(18)
		end
	end

	lbmsg:SetText(attr)
	lbmsg:SetLocalPos(cc.p(-2,2))
    jshlmark:AddChild(lbmsg)

    return jshlmark
end


