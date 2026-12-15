--天降祥瑞
WTJXRMgr = WTJXRMgr or {}
WTJXRMgr.__name = "WTJXRMgr"

function WTJXRMgr.Init()
	WTJXRMgr.isActive = false
end

function WTJXRMgr.Start()
	WTJXRMgr.list  = {}
	WTJXRMgr.isActive = true
end

function WTJXRMgr.Over()
	WTJXRMgr.isActive = false
	WTJXRMgr.FreeTJXRs()
end

function WTJXRMgr.FreeTJXRs()
	if WTJXRMgr.list then
		for k,model in pairs(WTJXRMgr.list) do
			model:Free()
		end
	end
	WTJXRMgr.list  = {}
end

function WTJXRMgr.Free()
	WTJXRMgr.Over()
end

function WTJXRMgr.Update(delta)
	if WTJXRMgr.isActive == false then return end

	for cityId,model in pairs(WTJXRMgr.list) do
		model:Update(delta)
	end
end

--天降祥瑞开始
function WTJXRMgr.InitTJXRList(nationTask)
	if nationTask == nil then return end

	if WTag.TASK_TJXR == nationTask.taskId then
		 --1.任务结束
        if nationTask.taskData4.taskState == 0 or nationTask.taskData4.taskState == 3 then
      		WTJXRMgr.FreeTJXRs()
            return
        end
        --2.任务开始
        local list  = nationTask.taskData4.requestList
        local point = nationTask.taskData4.basePoint
        if list then
            WTJXRMgr.FreeTJXRs()

            local item
            for k,item in pairs(list) do
            	item.cdtime     = nationTask.taskData4.leftMilsec
            	item.basePoint  = point
                WTJXRMgr.list[item.areaId] = WTJXRModel.new(item)
            end
        end
    end

    if WTag.TASK_CROSS_TJXR == nationTask.taskId then
		 --1.任务结束
        if nationTask.taskData40.taskState == 0 or nationTask.taskData40.taskState == 3 then
      		WTJXRMgr.FreeTJXRs()
            return
        end
        --2.任务开始
        local list  = nationTask.taskData40.requestList
        local point = nationTask.taskData40.basePoint
        if list then
            WTJXRMgr.FreeTJXRs()

            local item
            for k,item in pairs(list) do
            	item.cdtime     = nationTask.taskData40.leftMilsec
            	item.basePoint  = point
                WTJXRMgr.list[item.areaId] = WTJXRModel.new(item)
            end
        end
    end
end

--天降祥瑞结束
function WTJXRMgr.FreeTJXRList()
	WTJXRMgr.FreeTJXRs()
end

function WTJXRMgr.HandTjxrLive(borrows,returns)
	if WTJXRMgr.isActive == false then return end
	for k,cityId in pairs(borrows) do
		local model = WTJXRMgr.list[cityId]
		if model then
			model:BorrowTJXR()
		end
	end

	for k,cityId in pairs(returns) do
		local model = WTJXRMgr.list[cityId]
		if model then
			model:ReturnTJXR()
		end
	end

end





