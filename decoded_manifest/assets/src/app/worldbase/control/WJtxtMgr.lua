--军团系统
WJtxtMgr = WJtxtMgr or {}
WJtxtMgr.__name = "WJtxtMgr"

function WJtxtMgr.Init()
    WJtxtMgr.jjjllist = {} --将军军令
    WJtxtMgr.enable   = false
end

function WJtxtMgr.Start()
	WJtxtMgr.legionInfo  = nil
    WJtxtMgr.arealist    = {}
    WJtxtMgr.canuse      = true  --是否可以用令
    WJtxtMgr.legionMb    = false --是否是团员(不包括团长)
    WJtxtMgr.isActive    = true
    WJtxtMgr.delta       = 0
    WJtxtMgr.leftTime    = 0
    WJtxtMgr.marklist    = {}

    WJtxtMgr.lastcity    = nil
    WJtxtMgr.circlevw    = nil
    WJtxtMgr.memberview  = nil
end

function WJtxtMgr.Over()
	WJtxtMgr.FreeHandUpView()
    WJtxtMgr.FreeArmyLegion()
    WJtxtMgr.FreeMeLegionMark()
    WJtxtMgr.FreeJjjlList()
    WJtxtMgr.CloseMemberlist()
    WJtxtMgr.arealist   = {}
    WJtxtMgr.canuse     = true
    WJtxtMgr.legionMb   = false 
    WJtxtMgr.CloseLegionIcon()
    WJtxtMgr.isActive   = false
    WJtxtMgr.delta      = 0
    WJtxtMgr.lastcity    = nil
    WJtxtMgr.circlevw    = nil
    WJtxtMgr.memberview  = nil
end

function WJtxtMgr.Free()
    WJtxtMgr.CloseLegionIcon()
    WJtxtMgr.FreeJjjlList()
    WJtxtMgr.FreeArmyLegion()
    WJtxtMgr.FreeMeLegionMark()
	WJtxtMgr.legionInfo = nil
    WJtxtMgr.arealist   = {}
    WJtxtMgr.canuse     = true
    WJtxtMgr.isActive   = false
    WJtxtMgr.delta      = 0
    WJtxtMgr.enable     = false
end

function WJtxtMgr.Intent()
    print("WJtxtMgr.Intent")
    if WJtxtMgr.legionInfo == nil then return end
    
    WJtxtMgr.UpdateHandUpView()
    WJtxtMgr.ShowMeLegionMark()
end

function WJtxtMgr.Update(delta)
    if WJtxtMgr.isActive == true and WJtxtMgr.leftTime > 0 then
        WJtxtMgr.delta = WJtxtMgr.delta + delta
        if WJtxtMgr.delta >= 1 then
            WJtxtMgr.leftTime = WJtxtMgr.leftTime - (WJtxtMgr.delta*1000)
            WJtxtMgr.delta = 0
        end
    end
end

function WJtxtMgr.IsNationTaskOk()
    return WNTaskMgr.GetNationLevel(PlayerData.force) >= 3
end

function WJtxtMgr.InitJtxtInfo(legionInfo)
    if legionInfo.functionIsOpen == true then
        WJtxtMgr.enable = true
    else
        WJtxtMgr.isActive = false
        return
    end

    if WJtxtMgr.enable == false or WJtxtMgr.IsNationTaskOk() == false then
        print("World:legionInfo 数据为空")
        MainUI.SetCorpBtnVisible(false)
        return
    end

	WJtxtMgr.legionInfo = legionInfo
    WJtxtMgr.leftTime   = legionInfo.setAreaCounDown
    WJtxtMgr.FreeJjjlList()
    MainUI.SetCorpBtnVisible(legionInfo.showLeadersInfo and WGroupMgr.IsInWld() == true)
    if legionInfo.legionAreaList then
        for k,areaInfo in pairs(legionInfo.legionAreaList) do
            WJtxtMgr.jjjllist[areaInfo.legionType] = WJjjlModel.new(areaInfo.areaId,areaInfo.legionType)
            WJtxtMgr.jjjllist[areaInfo.legionType]:BorrowJjjl()
            WJtxtMgr.HandleMarkList(areaInfo.legionType,areaInfo.areaId)
        end
    end
    WJtxtMgr.legionMb = legionInfo.isLegionMember
    WArmyMgr.UpdateLegionUnits(legionInfo)
    WJtxtMgr.UpdateHandUpView()
    WJtxtMgr.ShowMeLegionMark()
end

function WJtxtMgr.UpdateLegionAreas(data)
    if WJtxtMgr.enable == false then return end

    if WJtxtMgr.jjjllist[data.legionType] then
        WJtxtMgr.jjjllist[data.legionType]:ReturnJjjl()
    end
    if WJtxtMgr.marklist[data.legionType] then
        WJtxtMgr.marklist[data.legionType]:Free()
    end
    WJtxtMgr.jjjllist[data.legionType] = WJjjlModel.new(data.areaId,data.legionType)
    WJtxtMgr.jjjllist[data.legionType]:BorrowJjjl()
    WJtxtMgr.HandleMarkList(data.legionType,data.areaId)
end

--国战开始前十分钟显示，国战结束消失
function WJtxtMgr.ShowLegionIcon()
    MainUI.SetCorpBtnVisible(true and WJtxtMgr.IsNationTaskOk() == true)
end

--国战开始前十分钟显示，国战结束消失
function WJtxtMgr.CloseLegionIcon()
    if WJtxtMgr.enable == false then
        MainUI.SetCorpBtnVisible(false)
    end
end

function WJtxtMgr.OnNationTaskState(state)
	--国家任务开始或者正在执行
    if WJtxtMgr.enable == false then return end

    if state == WTag.NATION_TASK_BGN then 
        print("国战开始")
        if WJtxtMgr.legionInfo == nil then return end
        
        WJtxtMgr.UpdateHandUpView()
        WJtxtMgr.ShowLegionIcon()
    else
        print("国战结束")
        WJtxtMgr.FreeHandUpView()
        MainUI.SetCorpBtnVisible(false)
        WUIMgr.SetUiRM1(true)
        WJtxtMgr.FreeJjjlList()
        WJtxtMgr.FreeArmyLegion()
        WJtxtMgr.FreeMeLegionMark()
        WJtxtMgr.CloseLegionIcon()
    end
end

--托管界面初始化
function WJtxtMgr.UpdateHandUpView()
    if WJtxtMgr.enable == false then return end
    if PlayerData.player_lv > 19 then
        MainUI.AddActivetyQue(10)
        MainUI.SetJoinCorpsState(WJtxtMgr.legionInfo.hostState == 1)
    end

    --国家任务期间
    if WNTaskMgr.GetNTaskState() == false or WJtxtMgr.legionMb == false then
        if WJtxtMgr.hdview then
            WJtxtMgr.hdview:SetVisible(false)
            WUIMgr.SetUiRM1(true)
        end
        return
    end
    if WJtxtMgr.hdview == nil then
        WJtxtMgr.hdview = wolf.UnitUIMgr:CreateUITemplate("world_handup_view",true)
        WJtxtMgr.hdview:NotReleaseByParent()
        WUIMgr.UIRM2:AddChild(WJtxtMgr.hdview)
        wolf.UnitUIMgr:GetUINode(WJtxtMgr.hdview, "pnl2"):SetVisible(ishandup)
    end
    WJtxtMgr.hdview:SetVisible(true)

    local lbtime = wolf.UnitUIMgr:GetUINode(WJtxtMgr.hdview, "pnl2/lbtime")
    lbtime:SetTextStr(WJtxtMgr.legionInfo.hostEndTime)
    local tbtn = wolf.UnitUIMgr:GetUINode(WJtxtMgr.hdview, "pnl1/tgbtn")
    tbtn:SetStatus(WJtxtMgr.legionInfo.hostState)
    tbtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function()
        WJtxtMgr.SwitchHandUp(false)
    end)
    tbtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function()
        WJtxtMgr.SwitchHandUp(true)
    end)

    local ishandup = WJtxtMgr.legionInfo.hostState == 1
    WUIMgr.SetUiRM1(not ishandup)
    WJtxtMgr.hdview:SetVisible(true)
    wolf.UnitUIMgr:GetUINode(WJtxtMgr.hdview, "pnl2"):SetVisible(ishandup)
    wolf.UnitUIMgr:GetUINode(WJtxtMgr.hdview, "pnl1"):SetVisible(true)    
end

--设置当前玩家为团员
function WJtxtMgr.SetLegionMember(legionMb)
    WJtxtMgr.legionMb = legionMb
    WJtxtMgr.legionInfo.hostState = (legionMb == true) and 1 or 0
end

--托管界面销毁
function WJtxtMgr.FreeHandUpView()
    if WJtxtMgr.hdview ~= nil then
        WJtxtMgr.hdview:UnActive()
        WJtxtMgr.hdview = nil
    end
end

--托管状态切换
function WJtxtMgr.SwitchHandUp(ishandup)
    local hostState = ishandup == true and 1 or 0
    Network.Send_B("legion@setHostState", {hostState = hostState},function (recv)
        local recvdata = Network.RecvEvt(recv)
        if UserDefine.MsgRecvOK == recvdata.state then
            WJtxtMgr.legionInfo.hostState = hostState
            WUIMgr.SetUiRM1(not ishandup)
            WJtxtMgr.hdview:SetVisible(true)
            wolf.UnitUIMgr:GetUINode(WJtxtMgr.hdview, "pnl2"):SetVisible(ishandup)
            wolf.UnitUIMgr:GetUINode(WJtxtMgr.hdview, "pnl1"):SetVisible(true)
            wolf.UnitUIMgr:GetUINode(WJtxtMgr.hdview, "pnl2/lbtime"):SetTextStr(recvdata.data.hostEndTime)
        else
            print("军团令释放失败")
        end
    end)
end

--当前玩家部队是否是军团领导的消息
function WJtxtMgr.LegionLeaderChange(isLeader)
    if WJtxtMgr.enable == false then return end
    if isLeader == true then
        WJtxtMgr.ShowMeLegionMark()
    else
        WJtxtMgr.FreeMeLegionMark()
    end
end

--创建我的军团令
function WJtxtMgr.ShowMeLegionMark()
    if WArmyMgr.GetMeLeader() == true and WJtxtMgr.legionMb == false then
        if WJtxtMgr.jtbjview == nil then
            WJtxtMgr.jtbjview = wolf.UnitUIMgr:CreateUITemplate("world_jtbj_view",true)
            WJtxtMgr.jtbjview:NotReleaseByParent()
            WJtxtMgr.jtbjview:SetLocalPos(cc.p(-120,-280))
            WUIMgr.UIRM1:AddChild(WJtxtMgr.jtbjview)
        end
        WJtxtMgr.jtbjview:Show()

        local rootmove = wolf.UnitUIMgr:GetUINode(WJtxtMgr.jtbjview, "root_move")
        rootmove:AddEventLua(Evt.Evt_Core_UI_Move_Move, function(evt)
            if WGroupMgr.IsInWld() then WJtxtMgr.OnDragStart(evt) end  
        end)
        rootmove:AddEventLua(Evt.Evt_Core_UI_Move_Release, function(evt)
            if WGroupMgr.IsInWld() then WJtxtMgr.OnDragEnd(evt) end
        end)
        local clickbtn= wolf.UnitUIMgr:GetUINode(rootmove,"click")
        clickbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
            if WJtxtMgr.memberview then
                WJtxtMgr.CloseMemberlist()
            else
                Network.Send_B("legion@getMembersByType", {legionType = WArmyMgr.GetLeaderId()},function (recv)
                    local recvData = Network.RecvEvt(recv)
                    if UserDefine.MsgRecvOK == recvData.state then
                        if #recvData.data.members > 0 then
                            WJtxtMgr.ShowMemberlist(recvData.data.members)
                        else
                            MessageInfo.ShowMsgError("world_jtxt_12")
                        end
                    else
                        print("军团令释放失败")
                    end
                end)
            end
        end)
        WJtxtMgr.UpdateTime()
    else
        WJtxtMgr.FreeMeLegionMark()
    end
end

function WJtxtMgr.UpdateTime()
    if WJtxtMgr.jtbjview == nil then return end
    local lbstate = wolf.UnitUIMgr:GetUINode(WJtxtMgr.jtbjview, "state_bg")
    local bgtime  = wolf.UnitUIMgr:GetUINode(WJtxtMgr.jtbjview, "lbbg")
    local pgtime  = wolf.UnitUIMgr:GetUINode(WJtxtMgr.jtbjview, "pgtime")
    pgtime:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    pgtime:SetProgressTime(3600*24)
    pgtime:SetMaxNum(3600*24*1000)
    pgtime:SetCurNum(WJtxtMgr.leftTime, true)
    pgtime:SetCurNum(0, false)
    local function TimerOver()
        pgtime:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        pgtime:Hide()
        bgtime:Hide()
        lbstate:Show()
        WJtxtMgr.leftTime = 0
        WJtxtMgr.canuse = true
    end
    WJtxtMgr.canuse = false
    pgtime:SetVisible(WJtxtMgr.leftTime > 0)
    bgtime:SetVisible(WJtxtMgr.leftTime > 0)
    lbstate:SetVisible(WJtxtMgr.leftTime <= 0)
    pgtime:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)

    local iconpic = WTag["GENERAL_PIC"..WArmyMgr.GetLeaderId()]
    local ivicon  = wolf.UnitUIMgr:GetUINode(WJtxtMgr.jtbjview, "clip/icon")
    ivicon:SetImageInfo(iconpic)

    local ivmark = wolf.UnitUIMgr:GetUINode(WJtxtMgr.jtbjview, "root_move/clip/icon")
    ivmark:SetImageInfo(iconpic)
end

function WJtxtMgr.OnDragStart(event)
    local evt_pos = event:GetData_pos()
    local map_pos = TouchMgr.GetOffSet()
    local mov_pos = cc.pAdd(cc.p(-map_pos.x,-map_pos.y),evt_pos)

    local cityId =  WCityMgr.GetCityByPos(mov_pos)
    if cityId then
        if WJtxtMgr.lastcity ~= cityId then
            WJtxtMgr.FreeCircle()

            WJtxtMgr.circlevw = WPoolMgr.BorrowCircle(false)
            WJtxtMgr.circlevw:SetLocalPos(WRoadMgr.GetCityPos(cityId))
            WJtxtMgr.lastcity = cityId
         end
    else
        WJtxtMgr.FreeCircle()
        WJtxtMgr.lastcity = nil
    end
end

function WJtxtMgr.OnDragEnd(event)
    if WJtxtMgr.lastcity then
        WJtxtMgr.SetTargetArea(WJtxtMgr.lastcity)
    end
    WJtxtMgr.FreeCircle()
end

function WJtxtMgr.ShowMemberlist(datalist)
    if WJtxtMgr.memberview == nil then
        WJtxtMgr.memberview = wolf.UnitUIMgr:CreateUITemplate("world_member_view",true)
        WJtxtMgr.memberview:NotReleaseByParent()
        WJtxtMgr.memberview:SetLocalPos(cc.p(-350,-250))
        WUIMgr.UIRM1:AddChild(WJtxtMgr.memberview)
    end

    local top_btn    = wolf.UnitUIMgr:GetUINode(WJtxtMgr.memberview, "img_border/top_btn")
    local down_btn   = wolf.UnitUIMgr:GetUINode(WJtxtMgr.memberview, "img_border/down_btn")
    local cls_btn    = wolf.UnitUIMgr:GetUINode(WJtxtMgr.memberview, "pnclose/btn") 
    top_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()-115, false)
    end)
    down_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()+115, false)
    end)
    cls_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        WJtxtMgr.CloseMemberlist()
    end)

    local box = wolf.UnitUIMgr:GetUINode(WJtxtMgr.memberview, "img_border/img_box_bg/box")
    local function ItemShow( evt )
        local objectData = evt:GetData_object()
        local index      = objectData:GetIndex() + 1
        local item       = objectData:GetUIControl()
        local data       = datalist[index]

        local lbname     = wolf.UnitUIMgr:GetUINode(item, "label_name")
        local lbLevel    = wolf.UnitUIMgr:GetUINode(item, "label_level")
        lbname:SetTextStr(data.playerName)
        lbLevel:SetTextStr(data.playerLv .. Utils.GetString("emperor_rule_info_7"))
    end
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ItemShow)
    box:SetItemNum(#datalist)

    local function BoxChangeScroll(event)
        local isTail = box:IsOnTail()
        local isHead = box:IsOnHead()
        if isTail and isHead then
            top_btn:SetUIState(false)
            down_btn:SetUIState(false)
        elseif isHead and not isTail then
            down_btn:SetUIState(true)
            top_btn:SetUIState(false)
        elseif isTail and not isHead then
            down_btn:SetUIState(false)
            top_btn:SetUIState(true)
        elseif not isTail and not isHead then
            top_btn:SetUIState(true)
            down_btn:SetUIState(true)
        end
        local num = box:GetItemNum()
        if num < 14 then
            top_btn:SetUIState(false)
            down_btn:SetUIState(false)
        end
    end
    box:GetScroll():SendEvtWhenChange()
    box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()
end

function WJtxtMgr.CloseMemberlist()
    if WJtxtMgr.memberview then
        WJtxtMgr.memberview:UnActive()
        WJtxtMgr.memberview = nil
    end
end

function WJtxtMgr.FreeCircle()
    if WJtxtMgr.circlevw then
        WPoolMgr.ReturnCircle(WJtxtMgr.circlevw)
        WJtxtMgr.circlevw = nil
    end
end

function WJtxtMgr.SetTargetArea(areaId)
    if WJtxtMgr.enable == false then return end

     if WJtxtMgr.canuse == false then
        MessageInfo.ShowMsgError("world_jtxt_11")
        return    
    end
    Network.Send_B(WPack("legion@setTargetArea"), {legionType = WArmyMgr.GetLeaderId(),areaId = areaId},function (recv)
        local recvData = Network.RecvEvt(recv)
        if UserDefine.MsgRecvOK == recvData.state then
            print("军团令释放成功")
            local tp   = WArmyMgr.GetLeaderId()
            local pic  = WTag["GENERAL_PIC"..tp]
            local name = Utils.GetString("world_jtxt_"..(4+tp))
            WCityMgr.ShowLegionFlag(WJtxtMgr.lastcity,pic,name)
            WJtxtMgr.leftTime = recvData.data.setAreaCounDown
            WJtxtMgr.UpdateTime()
        else
            print("军团令释放失败")
        end
        WJtxtMgr.lastcity = nil
    end)
end

--设置军团令的可见性
function WJtxtMgr.SetMeLegionVisible(visible)
    if WJtxtMgr.jtbjview then
        if WArmyMgr.GetMeLeader() == true then
            WJtxtMgr.jtbjview:SetVisible(visible)
        else
            WJtxtMgr.jtbjview:SetVisible(false)
        end
    end
end

--销毁我的军团令
function WJtxtMgr.FreeMeLegionMark()
    if WJtxtMgr.jtbjview ~= nil then
        WJtxtMgr.jtbjview:UnActive()
        WJtxtMgr.jtbjview = nil
    end
end

function WJtxtMgr.HandJtxtLive(borrows,returns)
    -- if WGroupMgr.IsInWld() == true then
    --     for k,areaId in pairs(borrows) do
    --         if WJtxtMgr.jjjllist[areaId] ~= nil then
    --             WJtxtMgr.jjjllist[areaId]:BorrowJjjl()
    --         end
    --     end
    --     for k,areaId in pairs(returns) do
    --         if WJtxtMgr.jjjllist[areaId] ~= nil then
    --             WJtxtMgr.jjjllist[areaId]:ReturnJjjl()
    --         end
    --     end
    -- end
end

function WJtxtMgr.FreeJjjlList()
    for legionType,model in pairs(WJtxtMgr.jjjllist) do
        if WJtxtMgr.jjjllist[legionType] ~= nil then
            WJtxtMgr.jjjllist[legionType]:ReturnJjjl()
        end
    end
    WJtxtMgr.jjjllist = {}
    WJtxtMgr.FreeMarkList()
end

function WJtxtMgr.RecordArea(data)
    if data.isLeader == true then
        WJtxtMgr.arealist[data.unitId] = true 
    else
        if WJtxtMgr.arealist[data.unitId] then
            WJtxtMgr.arealist[data.unitId] = nil
        end
        WJtxtMgr.FreeMeLegionMark()
    end
end

function WJtxtMgr.FreeArmyLegion()
    if not WJtxtMgr.arealist then
        return
    end
    for k,unitId in pairs(WJtxtMgr.arealist) do
        local army = WArmyMgr.GetArmyById(unitId)
        if army then
            local data = {
                isLeader        = false,
                legionType      = nil,
                legionPic       = nil,
                setAreaCounDown = 0
            }
            army.data:UpdateLegionData(false,data)
            army:UpdateLegionName(data)
        end
    end
end

function WJtxtMgr.HandleMarkList(legionType,areaId)
    local function NewMark()
        local model  = {}
        model.mark   = display.newFrame()
        model.mark:NotReleaseByParent()
        model.mark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
        model.mark:SetFrame("map_juntuan_icon")
        model.mark:SetLocalScale(cc.p(0.7,0.7))

        local pos1 = WRoadMgr.GetCityPos(areaId)
        model.mark:SetLocalPos(cc.p(pos1.x/WCoe.MAP_BIG_SML.x,pos1.y/WCoe.MAP_BIG_SML.y))
        WMiniMgr.JJJL_VIEW:AddChild(model.mark)

        model.Free = function()
            if model.mark ~= nil then
                model.mark:UnActive()
                model.mark = nil
            end

            if WJtxtMgr.marklist[legionType] ~= nil then
                WJtxtMgr.marklist[legionType] = nil
            end
        end
        return model
    end
    WJtxtMgr.marklist[legionType] = NewMark()
end

function WJtxtMgr.FreeMarkList()
    if WJtxtMgr.marklist then
        for k,model in pairs(WJtxtMgr.marklist) do
            model.Free()
        end
        WJtxtMgr.marklist = {}
    end
end

function WJtxtMgr.ShowLegionLeadMsg(data)
    MessageInfo.ShowMsgError(data.tips)
end

function WJtxtMgr.SetHostState(state,time)
    WJtxtMgr.legionInfo = WJtxtMgr.legionInfo or {}
    WJtxtMgr.legionInfo.hostState = state
    WJtxtMgr.legionInfo.hostEndTime = time or ""
end

function WJtxtMgr.GetEnable()
    return WJtxtMgr.enable
end
