--护送战车
require "src.app.worldbase.control.WHstsMgr"

WHszcMgr = WHszcMgr or {}
WHszcMgr.__name = "WHszcMgr"

function WHszcMgr.Init()
    WHszcMgr.hszcId           = nil
	--战车最近所在的城市
    WHszcMgr.lastcity         = nil
    --当前所在的城市
    WHszcMgr.curcity          = nil
    --正在预览到达
    WHszcMgr.premove          = nil
    --正在拖动状态
    WHszcMgr.isdrag           = false
    --正在点击菜单
    WHszcMgr.clickmenu        = false
    --是否调兵
    WHszcMgr.iscall           = false
    --护送任务
    WHszcMgr.hstask           = nil
    --战车数据
    WHszcMgr.zcdata           = nil
    --任务状态
    WHszcMgr.taskstate        = false
    --战车倒计时
    WHszcMgr.downtime         = 0
    --倒计时器
    WHszcMgr.wolftime         = nil      
    --护送信息
    WHszcMgr.hsinfo           = nil
    --护送ICON
    WHszcMgr.hsicon           = nil

    WHstsMgr.Init()
end

function WHszcMgr.Free()
    WHstsMgr.Free()
	WHszcMgr.FreeTask()
end

function WHszcMgr.Start()
    WHstsMgr.Start()
end

function WHszcMgr.Over()
    WHstsMgr.Over()
	WHszcMgr.FreeTask()
end

function WHszcMgr.FreeTask()
    WHszcMgr.lastcity         = nil
    WHszcMgr.curcity          = nil
    WHszcMgr.premove          = nil
    WHszcMgr.isdrag           = false
    WHszcMgr.clickmenu        = false
    WHszcMgr.hstask           = nil
    WHszcMgr.zcdata           = nil
    WHszcMgr.taskstate        = false
    WHszcMgr.downtime         = 0
    WHszcMgr.hsinfo           = nil
    WHszcMgr.hsicon           = nil
    WHszcMgr.iscall           = false

    WRoadMgr.ClearRoad(WHszcMgr.hszcId)
    WHszcMgr.hszcId           = nil

    WMiniMgr.OverHszcMark()
    WHszcMgr.OverHszcIcon()
    WHszcMgr.OverWolfTime()
    WHszcMgr.OverHsMenu()
    WHszcMgr.OverZhanChe()
    WHszcMgr._FreeLine()
end

function WHszcMgr.StartZhanChe(zcdata)
    WHszcMgr.zcmodel1 = WHszcModel.new(zcdata,true)
    WHszcMgr.zcmodel1:SetHszcPos(cc.p(30,30))
    WHszcMgr.zcmodel1:SetParent(WHszcMgr.nodemove)
    WHszcMgr.zcmodel1:SetVisible(false)
end

function WHszcMgr.OverZhanChe()
	if WHszcMgr.zcmodel2 then
		WHszcMgr.zcmodel2:Free()
		WHszcMgr.zcmodel2 = nil
	end
    WHsmbMgr.FreeHsmb()
end

function WHszcMgr.StartHsMenu()
	WHszcMgr.zcMenu = MainUI.GetHsrwMenu()
	WHszcMgr.zcMenu:Show()

	WHszcMgr.nodemove = wolf.UnitUIMgr:GetUINode(WHszcMgr.zcMenu, "root_move")
	WHszcMgr.btnclick = wolf.UnitUIMgr:GetUINode(WHszcMgr.zcMenu, "root_move/click")

    WHszcMgr.pntip0   = wolf.UnitUIMgr:GetUINode(WHszcMgr.zcMenu, "tip0")
    WHszcMgr.pntip1   = wolf.UnitUIMgr:GetUINode(WHszcMgr.zcMenu, "tip1")
    WHszcMgr.pntip2   = wolf.UnitUIMgr:GetUINode(WHszcMgr.zcMenu, "tip2")
    WHszcMgr.pntip3   = wolf.UnitUIMgr:GetUINode(WHszcMgr.zcMenu, "tip3")

    WHszcMgr.lbtime1  = wolf.UnitUIMgr:GetUINode(WHszcMgr.pntip1, "lbtime")
    WHszcMgr.lbtime3  = wolf.UnitUIMgr:GetUINode(WHszcMgr.pntip3, "lbtime")

    WHszcMgr.nodemove:AddEventLua(Evt.Evt_Core_UI_Move_Move, function(evt)
        if WGroupMgr.IsInWld() == true then WHszcMgr.OnMovIng(evt) end  
    end)
    WHszcMgr.nodemove:AddEventLua(Evt.Evt_Core_UI_Move_Release, function(evt)
        if WGroupMgr.IsInWld() == true then WHszcMgr.OnMoveRelase(evt) end
    end)
    WHszcMgr.btnclick:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function(evt)
    	if WGroupMgr.IsInWld() == true then WHszcMgr.OnMenuClick(evt) end
    end)

    WHszcMgr.UpdateHsMenu(0)
end

function WHszcMgr.UpdateHsMenu(tp,lefttime)
     if tp == 0 then
        WHszcMgr.pntip1:Hide()
        WHszcMgr.pntip2:Hide()
        WHszcMgr.pntip3:Hide()
        WHszcMgr.pntip0:Show()
    end
    if tp == 1 then
        WHszcMgr.pntip0:Hide()
        WHszcMgr.pntip1:Show()
        WHszcMgr.pntip2:Hide()
        WHszcMgr.pntip3:Hide()
        WHszcMgr.lbtime1:SetTextStr(lefttime)
    end
    if tp == 2 then
        WHszcMgr.pntip0:Hide()
        WHszcMgr.pntip1:Hide()
        WHszcMgr.pntip2:Show()
        WHszcMgr.pntip3:Hide()
    end 
    if tp == 3 then
        WHszcMgr.pntip0:Hide()
        WHszcMgr.pntip1:Hide()
        WHszcMgr.pntip2:Hide()
        WHszcMgr.pntip3:Show()
        WHszcMgr.lbtime3:SetTextStr(lefttime)
    end
end

function WHszcMgr.OverHsMenu()
	if WHszcMgr.zcMenu then
		WHszcMgr.zcMenu:Hide()
	end
end

function WHszcMgr.OnMovIng(evt)
	WHszcMgr.isdrag = true
    WHszcMgr.zcmodel1:SetVisible(true)
    WHszcMgr._MeetCity(evt)
    WHszcMgr._ShowLine() 
end

function WHszcMgr.OnMoveRelase(evt)
    if WHszcMgr.clickmenu == true then 
        return 
    end
    
	WHszcMgr.isdrag = false
    WHszcMgr.zcmodel1:SetVisible(false)
    WHszcMgr:_CloseLine() 
    WRoadMgr.ClearRoad(WHszcMgr.hszcId)
    if WHszcMgr.premove ~= nil and not WHszcMgr.iscall then
        WHszcMgr.iscall = true
    	WHszcMgr._MoveZhanChe(WHszcMgr.premove,function()
            WHszcMgr.iscall = false
    	    WHandMgr.premove = nil
    	end)
    end
end

function WHszcMgr.OnMenuClick(evt)
	if WHszcMgr.clickmenu == true then 
		print("XP:OnMenuClick is doing.")
		return 
	end

	if WHszcMgr.curcity  == nil then
		print("XP:WHszcMgr.curcity is nil")
		return
	end

	WHszcMgr.clickmenu = true
	WViewMgr.MoveTo(WRoadMgr.GetCityPos(WHszcMgr.curcity),false,function()
		WHszcMgr.clickmenu = false
	end)
end

function WHszcMgr._MeetCity(evt)
    local evt_pos = evt:GetData_pos()
    local map_pos = TouchMgr.GetOffSet()
    local mov_pos = cc.pAdd(cc.p(-map_pos.x,-map_pos.y),evt_pos)
    local cityId =  WCityMgr.GetCityByPos(mov_pos)

    if cityId then 
        if WHszcMgr.lastcity ~= cityId then
            WHszcMgr.lastcity = cityId
            WHszcMgr._MovePreview(cityId)
        end
    else
    	WHszcMgr.premove  = nil
        WHszcMgr.lastcity = nil
        WRoadMgr.ClearRoad(WHszcMgr.hszcId)
    end
end

--显示连线
function WHszcMgr._ShowLine() 
    if not WHszcMgr.drawline then
        WHszcMgr.drawline = display.newLineDraw()
        WHszcMgr.drawline:NotReleaseByParent()
        WUIMgr.UILB1:AddChild(WHszcMgr.drawline)
    end

    local fm = WViewMgr.GetScnPos(WHszcMgr.zcmodel2:GetLocalPos())
    local to = WViewMgr.GetDsnPos(WHszcMgr.nodemove:GetWorldPos())
    WHszcMgr.drawline:Show()
    WHszcMgr.drawline:ClearAll()
    WHszcMgr.drawline:AddLine(fm,cc.pAdd(to,cc.p(54,54)),cc.c4b(0, 194, 255, 255)) 
end

--隐藏连线
function WHszcMgr._CloseLine()
    if WHszcMgr.drawline and WHszcMgr.drawline:IsVisible() then
        WHszcMgr.drawline:ClearAll()
        WHszcMgr.drawline:Hide()
    end
end

--删除连线
function WHszcMgr._FreeLine()
    if WHszcMgr.drawline then
        WHszcMgr.drawline:ClearAll()
        WHszcMgr.drawline:UnActive()
        WHszcMgr.drawline = nil
    end
end

function WHszcMgr._MovePreview(areaId)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

		    local road = {}
		    for var, data in pairs(recv_data["data"]["path"]) do
		        table.insert(road, data.areaId)
		    end

		    WRoadMgr.SetArmyRoad(WHszcMgr.hszcId, road)
		else
		    if WHszcMgr.isdrag then
		        WRoadMgr.SetArmyRoad(WHszcMgr.hszcId, nil, areaId)
		    end
		    WHszcMgr.premove = nil
		end
    end

    if WHszcMgr.premove then
        if WHszcMgr.premove == areaId then 
        	return 
        end
    end
    WHszcMgr.premove = areaId
    Network.Send_B("vehicle@moveToPreview", {areaId = areaId}, Recv)
end

function WHszcMgr._MoveZhanChe(areaId,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            WCityMgr.ShowHszcFlag("huowuche",WHszcMgr.zcmodel2.data.name,areaId)

            local road = {}
            for var, data in pairs(recv_data["data"]["path"]) do
                table.insert(road, data["areaId"])
            end
            WRoadMgr.SetArmyRoad(WHszcMgr.hszcId, road)
        end
        if callback then callback() end
    end

    Network.Send_B("vehicle@moveTo", {areaId = areaId}, Recv)
end

function WHszcMgr.InitHszcData(data)
    WHszcMgr.FreeHszcData()
    if data == nil then return end
    if WHszcMgr.zcmodel2 == nil then
        WHszcMgr.zcmodel2 = WHszcModel.new(data)
    end
    WHszcMgr.zcmodel2:UpdatePos(nil,false)
    WMiniMgr.InitHszcMark(WHszcMgr.zcmodel2:GetLocalPos())
    if WHszcMgr.zcmodel2.data.state == WTag.UNIT_MOVE then
       WHszcMgr.MoveArmy(WHszcMgr.zcmodel2.data)
    end
end

function WHszcMgr.FreeHszcData()
    if WHszcMgr.zcmodel2 then
        WHszcMgr.zcmodel2:Free()
        WHszcMgr.zcmodel2 = nil
    end
end

function WHszcMgr.InitHszcTask(taskdata)
    if UnLockMgr.GetUnLockState(UnLock.HSZC) == false then
        print("护送战车45级开启!")
        return
    end
    if taskdata == nil then return end

    WHszcMgr.hstask = {}
    WHszcMgr.hstask.maxCount        = taskdata.maxCount
    WHszcMgr.hstask.count           = taskdata.count
    WHszcMgr.hstask.haveTask        = taskdata.haveTask
    WHszcMgr.hstask.progress        = taskdata.count.."/"..taskdata.maxCount
    WHszcMgr.hstask.refreshTime     = taskdata.expireTime or 0  
    WHszcMgr.hstask.canopen         = taskdata.haveTask == false and taskdata.count < taskdata.maxCount
    WHszcMgr.hstask.finsh           = taskdata.haveTask == false and taskdata.count == taskdata.maxCount
    WHszcMgr.hstask.state           = taskdata.vehicleTaskState
    
    if WHszcMgr.hstask.haveTask == true then
        WHszcMgr.hstask.inAreaId        = taskdata.inAreaId           --军车当前所在城池ID
        WHszcMgr.hstask.inAreaName      = taskdata.inAreaName         --军车当前所在城池名称
        WHszcMgr.hstask.targetAreaId    = taskdata.targetAreaId       --任务目标城池Id
        WHszcMgr.hstask.targetAreaName  = taskdata.targetAreaName     --务目标城池名称
        WHszcMgr.hstask.targetAreaForce = taskdata.targetAreaForce    --任务目标城池归属  魏蜀吴 文字

        WHszcMgr.lastcity               = taskdata.inAreaId
        WHszcMgr.curcity                = taskdata.inAreaId
        WHszcMgr.hstask.vehicleState    = taskdata.vehicleState      --任务目标城池归属  魏蜀吴 文字
        WHszcMgr.hstask.leftTime        = taskdata.leftTime          --任务目标城池归属  魏蜀吴 文字

        WHszcMgr.zcdata = {}
        WHszcMgr.zcdata.id              = taskdata.id                 --军车单位Id
        WHszcMgr.zcdata.type            = taskdata.type               --军车单位类型为107
        WHszcMgr.zcdata.force           = taskdata.force              --军车pic
        WHszcMgr.zcdata.pic             = taskdata.pic                --军车名称
        WHszcMgr.zcdata.name            = taskdata.name               --军车名称
        WHszcMgr.zcdata.areaId          = taskdata.inAreaId
        WHszcMgr.hszcId                 = taskdata.id

        WHszcMgr.zcdata.pic = "huowuche"

        WHszcMgr.StartHsMenu()
        WHsmbMgr.InitHsmb(WHszcMgr.hstask)
        WHszcMgr.StartZhanChe(WHszcMgr.zcdata)
        WHszcMgr.InitHszcData(WHszcMgr.zcdata)
        WHszcMgr.PushHszcState(WHszcMgr.hstask)
    end
    WHszcMgr.InitHszcIcon(WHszcMgr.hstask)
end

function WHszcMgr.InitHszcIcon(data)
    local function NewIcon(data)
        local model  = {}
        model.rtview = wolf.UnitUIMgr:CreateUITemplate("world_hszc_icon")
        model.btn    = wolf.UnitUIMgr:GetUINode(model.rtview, "btn")
        model.lbcnt  = wolf.UnitUIMgr:GetUINode(model.btn, "lbcnt")
        model.timer  = wolf.UnitUIMgr:GetUINode(model.btn, "timer")
        model.lbmsg  = wolf.UnitUIMgr:GetUINode(model.btn, "lbmsg")
        model.lbcnt:SetTextStr(data.progress)

        MainUI.AddWorldEvents(WTag.UIMAIN_ICON_HSZC,model.rtview)
        model.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
            if WNTaskMgr.GetNTaskState() == false then
                PageMgr.OpenView("src.app.activity.subAct.EscortAct.view.EscortArmyView")
            else
                MessageInfo.ShowMsgError("world_order_20")
            end
        end)

        if data.canopen == true then
            model.lbmsg:Show()
            model.timer:Hide()
        else
            model.lbmsg:Hide()
            model.timer:SetVisible(data.finsh == false)
        end

        if data.finsh == true then
            model.timer:Hide()
            model.lbmsg:Show()
            model.lbmsg:SetTextStr("world_hszc_13")
        end

        if data.refreshTime > 0 then
            model.timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            model.timer:SetProgressTime(data.refreshTime/1000)
            model.timer:SetMaxNum(data.refreshTime)
            model.timer:SetCurNum(data.refreshTime, true)
            model.timer:SetCurNum(0, false)

            local function TimerOver()
                model.timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                model.timer:Hide()
            end
            model.timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
        end

        return model
    end
    WHszcMgr.OverHszcIcon()
    WHszcMgr.hsicon = NewIcon(data)
end

function WHszcMgr.OverHszcIcon()
    if WHszcMgr.hsicon then
        if WHszcMgr.hsicon.timer then
            WHszcMgr.hsicon.timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        end
    end
    MainUI.RemoveWorldEvents(WTag.UIMAIN_ICON_HSZC)
end

function WHszcMgr.StartHsTask(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            WHszcMgr.InitHszcTask(recv_data.data)
            WHstsMgr.ShowStartMsg()
            if callback then callback() end
        end
    end
    Network.Send_B("vehicle@playerStartVehicleTask", {}, Recv)
end

function WHszcMgr.PushHszcState(data)
    if UnLockMgr.GetUnLockState(UnLock.HSZC) == false then return end
    
    WHszcMgr.taskstate = data.vehicleState
    WHszcMgr.downtime  = data.leftTime

    WHszcMgr.OverWolfTime()
    if WHszcMgr.taskstate == 1 or WHszcMgr.taskstate == 3 then
        local times = data.leftTime/1000 
        WHszcMgr.zcmodel2:UpdateTime(WHszcMgr.taskstate,Utils.Time2MS(times))

        WHszcMgr.wolftime = wolf.TimerMgr:GetInstance():CreateTimer(function()
            times = times - 1
            local timeMsg = Utils.Time2MS(times)
            WHszcMgr.zcmodel2:UpdateTime(WHszcMgr.taskstate,timeMsg)
            WHszcMgr.zcmodel2:SetIdelMsg(WHszcMgr.taskstate)
            WHszcMgr.UpdateHsMenu(WHszcMgr.taskstate,timeMsg)

            if times <= 0 then
                WHszcMgr.OverWolfTime()
                WHszcMgr.UpdateHsMenu(0)
                WHszcMgr.zcmodel2:SetIdelMsg(0)
            end
        end, 1, false)
        return
    end
    if WHszcMgr.taskstate == 2 then
        WHszcMgr.zcmodel2:SetIdelMsg(WHszcMgr.taskstate)
        WHszcMgr.UpdateHsMenu(WHszcMgr.taskstate)
        return
    end
end

function WHszcMgr.OverWolfTime()
    if WHszcMgr.wolftime then
        wolf.TimerMgr:GetInstance():RemoveTimer(WHszcMgr.wolftime)
        WHszcMgr.wolftime = nil
    end
end

function WHszcMgr.PushTaskState(data)
    if UnLockMgr.GetUnLockState(UnLock.HSZC) == false then return end

    if data.haveTask == false then
        WHszcMgr.FreeTask()

        if data.taskState == WTag.HSZC_STATE_FAIL then
            print("HSZC任务失败")
            WHstsMgr.ShowFailMsg()
            WHszcMgr.InitHszcTask(data)
            return
        end

        if data.count < data.maxCount then
            WHszcMgr.InitHszcTask(data)
            print("HSZC任务完成"..data.count.."/"..data.maxCount)
        else
            print("HSZC任务全部完成")
            WHszcMgr.InitHszcTask(data)
        end
    else
        if data.taskState == WTag.HSZC_STATE_STT then
            print("HSZC任务开始")
        end
        if data.taskState == WTag.HSZC_STATE_SUCC then
            print("HSZC任务领奖")
            WHstsMgr.ShowSuccessMsg()
        end
    end
end

function WHszcMgr.PushHszcMsg(data)
    WLog("PushHszcMsg",data)
    if UnLockMgr.GetUnLockState(UnLock.HSZC) == false then return end
    if WHszcMgr.zcmodel2 == nil then return end
    WHszcMgr.zcmodel2:PushHszcData(data)

    if WTag.UNIT_MOVE ~= data.state then
        WHszcMgr.zcmodel2:SetHszcState(5,WHszcModel.IDLE)
        WRoadMgr.ArmyArrived(WHszcMgr.hszcId, data.areaId)
        WHszcMgr.curcity = data.areaId

        if WTag.UNIT_IDLE == data.state then
            if 0 ~= WHszcMgr.zcmodel2.time then
                WRoadMgr.ArmyArrived(WHszcMgr.hszcId, data.areaId)
            end
        else
            WRoadMgr.ArmyArrived(WHszcMgr.hszcId, data.areaId)
        end
        WHszcMgr.zcmodel2:SetHszcIdle(data.areaId)
    else
        WHszcMgr.curcity = data.fromAreaId
        WHszcMgr.MoveArmy(data)
    end
    WMiniMgr.InitHszcMark(WHszcMgr.zcmodel2:GetLocalPos())
end

function WHszcMgr.MoveArmy(data)
    local fcity = WCityMgr.GetCityById(data.fromAreaId)
    local tcity = WCityMgr.GetCityById(data.toAreaId)
    if not fcity or not tcity then return end

    if WHszcMgr.zcmodel2.data.time ~= 0 then
        WRoadMgr.ArmyArrived(WHszcMgr.hszcId, WHszcMgr.zcmodel2.data.fcity)
    end
    WHszcMgr.zcmodel2:SetMoveData(data)
end

--时间更新
function WHszcMgr.Update(delta)
    local function HszcMoving(zcmodel,delta)
        zcmodel.data.delta = zcmodel.data.delta + delta
        local cur, time = 0, 0
        for i=1,#(zcmodel.data.road)-1 do
            time = time + zcmodel.data.timeper
            if zcmodel.data.delta < time then
                cur = i
                break
            end
        end
        if cur == 0 then return false end

        local per = 1 - (time-zcmodel.data.delta)/zcmodel.data.timeper
        local pos = cc.pSub(zcmodel.data.road[cur+1], zcmodel.data.road[cur])
        local dir = Utils.GetDir(pos.x, pos.y)

        pos = cc.pAdd(zcmodel.data.road[cur], cc.pMul(pos, per))
        zcmodel:UpdatePos(pos,true)
        if dir ~= zcmodel.data.dir then
            zcmodel.data.dir = dir
            zcmodel:SetHszcState(dir, WHszcModel.MOVE)
        end
        return true
    end

    if WHszcMgr.zcmodel2 == nil then return end
    if WHszcMgr.zcmodel2.data.time > 0 then
        if HszcMoving(WHszcMgr.zcmodel2, delta) == false then
            WHszcMgr.zcmodel2:UpdatePos(WHszcMgr.zcmodel2.data.road[#WHszcMgr.zcmodel2.data.road],true)
            WHszcMgr.zcmodel2.data.time    = 0
            WHszcMgr.zcmodel2.data.timeper = 0
            WHszcMgr.zcmodel2.data.dir     = 5
            WRoadMgr.ArmyArrived(WHszcMgr.hszcId, WHszcMgr.zcmodel2.data.areaId)
        end
    end
end

--位置更新
function WHszcMgr.UpdatePos()
    if WHszcMgr.zcmodel2 ~= nil then
        WHszcMgr.zcmodel2:UpdatePos(nil,false)
    end
end

--指定部队是否经过指定点(如路线点)
function WHszcMgr.IsMeetPoint(point,call)
    if WHszcMgr.zcmodel2 ~= nil then
        local rect = WHszcMgr.zcmodel2:GetLocalRect()
        if rect then
            if cc.rectContainsPoint(rect,point) then call() end
        end
    end
end

--战车是否在移动
function WHszcMgr.IsZcMoving()
    if WHszcMgr.zcmodel2 == nil then
        return false
    end
    return WHszcMgr.zcmodel2:IsMoving()
end

return WHszcMgr
