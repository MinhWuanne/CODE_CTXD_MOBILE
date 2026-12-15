--资源部队
WZybdMgr = WZybdMgr or {}
WZybdMgr.__name = "WZybdMgr"

WZybdMgr.STATE_ING = 2
WZybdMgr.STATE_END = 4
WZybdMgr.PUSH_MARK = "resourceArmy"

function WZybdMgr.Init()
end

function WZybdMgr.Start()
	WZybdMgr.live = false
end

function WZybdMgr.Over()
	WZybdMgr.FreeList()
end

function WZybdMgr.Free()
	WZybdMgr.FreeList()
end

function WZybdMgr.FreeList()
	WZybdMgr.CloseMsg()
	if WZybdMgr.iconmain ~= nil then
		WZybdMgr.iconmain.Free()
		WZybdMgr.iconmain = nil
	end

	if WZybdMgr.arealist ~= nil then
		for k,wzybd in pairs(WZybdMgr.arealist) do
			wzybd:Free()
		end
	end
	WZybdMgr.arealist  = {}

	WZybdMgr.ctytask   = false
	WZybdMgr.live      = false
	WZybdMgr.timedown  = false
end

function WZybdMgr.InitZybdList(resclist)
	WZybdMgr.FreeList()
	
	WZybdMgr.arealist  = {}
	WZybdMgr.iconmain  = nil
	WZybdMgr.live      = true
	WZybdMgr.ctytask   = WNTaskMgr.GetNTaskState()
	WZybdMgr.timedown  = false

	if resclist ~= nil then
		WZybdMgr.activity  = resclist.activityState
	else
		WZybdMgr.activity  = false
		return
	end

	if WZybdMgr.ctytask == true then
		return 
	end

	if resclist.nextTime == nil then
		WZybdMgr.nextTime = 0
	else
		WZybdMgr.nextTime = resclist.nextTime
	end


	if WZybdMgr.activity == WZybdMgr.STATE_END then
		WZybdMgr.FreeList()
		return
	end

	if resclist == nil or resclist.armyList == nil then
		return
	end

	for k,data in pairs(resclist.armyList) do
		WZybdMgr.arealist[data.areaId] = WZybdModel.new(data)
		local data = WZybdMgr.arealist[data.areaId]
		WZybdMgr.HandleMarkList2(data)
	end

	if WZybdMgr.activity == WZybdMgr.STATE_ING and ValueModify.GetValue(ValueModify.type.player_lv) >= 20 then
		WZybdMgr.FreshHandleIcon()
	end
end

function WZybdMgr.PushZybdAdd(data)
	--WLog("PushZybdAdd",data)
	if data ~= nil and WZybdMgr.ctytask == false then
		if WZybdMgr.arealist[data.areaId] ~= nil then
			WZybdMgr.arealist[data.areaId]:Free()
			WZybdMgr.arealist[data.areaId] = nil
		end
		WZybdMgr.arealist[data.areaId] = WZybdModel.new(data)
		WZybdMgr.arealist[data.areaId]:BorrowZybd()
		local data = WZybdMgr.arealist[data.areaId].data
		WZybdMgr.HandleMarkList2(data)
		WZybdMgr.FreshHandleIcon()
	end
end

function WZybdMgr.PushZybdChange(data)
	--WLog("PushZybdChange",data)
	if data ~= nil and WZybdMgr.ctytask == false then
		WZybdMgr.Remove(data.areaId)
		if data.state == 1 then
			WZybdMgr.PushZybdAdd(data)
		end
		if data.state == 0 then
			WZybdMgr.nextTime = data.nextTime
		end
	end
end

function WZybdMgr.PushZybdDead(data)
	--WLog("PushZybdDead",data)
	if data ~= nil and WZybdMgr.ctytask == false then
		local name = data.reward[1].name
		local cnt  = data.reward[1].num
		WZybdMgr.ShowMsg(string.format(Utils.GetString("world_info_killzybd"),name,name..cnt))
	end
end

function WZybdMgr.PushActivityStart(data)
	if data ~= nil and data.activityType == WZybdMgr.PUSH_MARK and WZybdMgr.ctytask == false then
		--WLog("PushActivityStart",data)
		WZybdMgr.FreshHandleIcon()
	end
end

function WZybdMgr.PushActivityEnd(data)
	if data ~= nil and data.activityType == WZybdMgr.PUSH_MARK and WZybdMgr.ctytask == false then
		--WLog("PushActivityEnd",data)
		WZybdMgr.FreeList()
	end
end

function WZybdMgr.OnNationTaskChange(data)
	-- WLog('OnNationTaskBegin',data)
	if data ~= nil then
		local msg = data["taskData"..data.taskId]
		if msg ~= nil then
			if msg.turn == 1 then
				WZybdMgr.ctytask = true
				WZybdMgr.FreeList()
			end
			if msg.taskState == 3 or msg.taskState == 0 then
				WZybdMgr.ctytask = false
				WZybdMgr.ReLoad()
			end
		end
	end
end

function WZybdMgr.CheckLevel()
	if ValueModify.GetValue(ValueModify.type.player_lv) == 20 then
		WZybdMgr.ReLoad()
	end 
end

function WZybdMgr.HandleIcon()
	local function NewIcon()
		local model  = {}
		local rtview = wolf.UnitUIMgr:CreateUITemplate("world_event_xsl")
		model.btn    = wolf.UnitUIMgr:GetUINode(rtview, "btn")
		model.lbtime = wolf.UnitUIMgr:GetUINode(model.btn, "lbtime")
		model.lbname = wolf.UnitUIMgr:GetUINode(model.btn, "lbname")
		model.ivicon = wolf.UnitUIMgr:GetUINode(model.btn, "img")
		model.ivicon:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
		model.ivicon:SetImageInfo("zhuangbeijinglian_purple")
		model.ivicon:SetLocalScale(cc.p(0.65,0.65))

		model.lbname:SetTextStr("world_event_zybd")
		model.lbtime:SetTextTemplate("new_green")
		model.lbtime:SetTextStr("world_info_zybd3")
		wolf.UnitUIMgr:GetUINode(model.btn, "lbcnt"):Hide()
		
		MainUI.AddWorldEvents(WEvtMgr.TP.ZYBD,rtview)
		model.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function( ... )
			if WZybdMgr.timedown == true then
				MessageInfo.ShowMsgNormal(Utils.GetString("world_info_zybd1"))
			else
				WZybdMgr.RandomLocateArea()
			end
		end)
       	
       	model.RemoveTimer = function()
       		if model.timer ~= nil then
				wolf.TimerMgr:GetInstance():RemoveTimer(model.timer)
				model.timer = nil
			end
			if model.lbtime ~= nil then
				model.lbtime:SetTextTemplate("new_green")
				model.lbtime:SetTextStr("world_info_zybd3")
			end
			WZybdMgr.timedown = false
       	end

       	model.isRedTmp    = false
       	model.CreateTimer = function()
       		WZybdMgr.nextTime = WZybdMgr.nextTime or 0
       		model.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
       			WZybdMgr.timedown = true
	            WZybdMgr.nextTime = WZybdMgr.nextTime - 1000
	            if model.lbtime ~= nil then
	                if WZybdMgr.nextTime > 0 then  
	                	if model.isRedTmp == false then
	                		model.lbtime:SetTextTemplate("new_red")
	                		model.isRedTmp = true
	                	end
	                    model.lbtime:SetTextStr(Utils.Time2HMS(WZybdMgr.nextTime/1000))
	                else
	                	print("Time:timeover")
	                	model.isRedTmp = false
	                	model.RemoveTimer()
	                end
	            end
	        end, 1, false)
       	end

       	 model.GetWorldPos = function ()
			return rtview:GetWorldPos()
       	end

       	model.Free = function ()
            model.isRedTmp = false
       		model.lbtime = nil
			model.RemoveTimer()
			MainUI.RemoveWorldEvents(WEvtMgr.TP.ZYBD)
       	end

       	model.FreshTime = function ()
       		if table.nums(WZybdMgr.arealist) == 0 then
       			model.RemoveTimer()
	       		model.CreateTimer()
	       	else
	       		model.RemoveTimer()
	       	end
       	end
       	model.FreshTime()
        return model
	end
	if WZybdMgr.iconmain == nil then
   		WZybdMgr.iconmain = NewIcon()
   	end
end

function WZybdMgr.FreshHandleIcon()
	WZybdMgr.HandleIcon()
	if WZybdMgr.iconmain ~= nil then
   		WZybdMgr.iconmain.FreshTime()
    end
end

function WZybdMgr.RandomLocateArea()
	-- WLog('WZybdMgr.arealist',WZybdMgr.arealist)
	local num = table.nums(WZybdMgr.arealist)
	if num == 0 then 
		MessageInfo.ShowMsgNormal(Utils.GetString("world_info_zybd2"))
		return 
	end
	local keys   = table.keys(WZybdMgr.arealist)
	-- WLog('WZybdMgr.keys',keys)
	local areaId =  keys[math.random(1, table.nums(keys))]
	WViewMgr.MoveTo(WRoadMgr.GetCityPos(areaId),false)
end

function WZybdMgr.Remove(areaId)
	if WZybdMgr.marklist2 ~= nil and WZybdMgr.marklist2[areaId] ~= nil then
		WZybdMgr.marklist2[areaId].Free()
		WZybdMgr.marklist2[areaId] = nil
	end
	if WZybdMgr.arealist[areaId] ~= nil then
		WZybdMgr.arealist[areaId]:Free()
		WZybdMgr.arealist[areaId] = nil
	end
	if table.nums(WZybdMgr.arealist) == 0 then
		WZybdMgr.FreeList()
	end
	WZybdMgr.FreshHandleIcon()
end

function WZybdMgr.HandZybdLive(borrows,returns)
	if WZybdMgr.live == false then return end
	for k,areaId in pairs(borrows) do
		local model = WZybdMgr.arealist[areaId]
		if model then
			model:BorrowZybd()
		end
	end

	for k,areaId in pairs(returns) do
		local model = WZybdMgr.arealist[areaId]
		if model then
			model:ReturnZybd()
		end
	end
end

function WZybdMgr.InitMarkList2(parent)
	WZybdMgr.parent = parent
	WZybdMgr.marklist2 = {}
    if WZybdMgr.arealist ~= nil then
        for k,wmodel in pairs(WZybdMgr.arealist) do
        	--WLog("wmodel",wmodel)
        	WZybdMgr.HandleMarkList2(wmodel.data)
        end
    end
end

function WZybdMgr.FreeMarkList2()
	WZybdMgr.parent = nil
    if WZybdMgr.marklist2 ~= nil then
        for k,model in pairs(WZybdMgr.marklist2) do
        	model.Free()
        end
        WZybdMgr.marklist2 = {}
    end
end

function WZybdMgr.HandleMarkList2(data)
	local function NewMark(data)
		local model  = {}
		model.areaId = data.areaId
		model.rtview = wolf.UnitUIMgr:CreateUITemplate("world_map_evt", true)
		model.rtview:NotReleaseByParent()
		model.ivIcon = wolf.UnitUIMgr:GetUINode(model.rtview , "ivIcon")
		UIicon.SetIcon(model.ivIcon, data.type, data.pic)

		model.SetLocalPos = function (areaId)
			local pos1 = WRoadMgr.GetCityPos(areaId)
			local pos2 = cc.p(pos1.x/WCoe.MAP_BIG_MID.x-20,pos1.y/WCoe.MAP_BIG_MID.y-20)
			model.rtview:SetLocalPos(pos2)
		end

		model.SetLocalPos(data.areaId)
		WZybdMgr.parent:AddChild(model.rtview)

		model.Free = function ()
			if model.rtview ~= nil then
				model.rtview:UnActive()
				model.rtview = nil
			end
			if WZybdMgr.marklist2[model.areaId] ~= nil then
				WZybdMgr.marklist2[model.areaId] = nil
			end
		end
		return model
	end 
	if WZybdMgr.parent ~= nil and WZybdMgr.marklist2 ~= nil then
		if WZybdMgr.marklist2[data.areaId] == nil then
			WZybdMgr.marklist2[data.areaId] = NewMark(data)
		else
			WZybdMgr.marklist2[data.areaId].SetLocalPos(data.areaId)
		end
	end
end

function WZybdMgr.ShowMsg(msg)
	msg = msg or ""
	if WZybdMgr.msgpnl == nil then 
		WZybdMgr.msgpnl = wolf.UnitUIMgr:CreateUITemplate("world_zybd_reward")
		WZybdMgr.msgpnl:NotReleaseByParent()
		WUIMgr.UICT:AddChild(WZybdMgr.msgpnl)
	end

	local rootview = wolf.UnitUIMgr:GetUINode(WZybdMgr.msgpnl, "rootview")
	wolf.UnitUIMgr:GetUINode(rootview, "lbmsg"):SetTextStr(msg)
    rootview:AddEventLua(Evt.Evt_Core_UI_Hide_Over, WZybdMgr.CloseMsg)
    rootview:BreakPlay()
    rootview:Show()
    rootview:PlayHide()
end

function WZybdMgr.CloseMsg()
	if WZybdMgr.msgpnl ~= nil then
		WZybdMgr.msgpnl:UnActive()
		WZybdMgr.msgpnl = nil
	end
end

function WZybdMgr.ReLoad()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	WZybdMgr.Over()
        	if recv_data ~= nil and recv_data.data ~= nil then
        		WZybdMgr.InitZybdList(recv_data.data.resourceArmy)
        	end
        end
    end
    Network.Send_B("resourceArmy@checkState", {}, Recv)
end
