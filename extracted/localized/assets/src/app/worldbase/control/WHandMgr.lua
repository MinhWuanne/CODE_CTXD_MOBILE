--部队手操(主UI右边icon)
WHandMgr = WHandMgr or {}
WHandMgr.__name = "WHandMgr"

function WHandMgr.Init()
    --手操列表
    WHandMgr.list = WHandListModel.new()
    --手操解锁
    WHandMgr.unlock = false
    --父亲节点
    WHandMgr.parent = nil
    --初始化
    WHandMgr.isinit = false
end

function WHandMgr.Start()
    WHandMgr.btlcity = nil
end

function WHandMgr.Free()
    WHandMgr.Over() 
    WHandMgr.list = nil
end 

function WHandMgr.Over()
    WHandMgr.FreeKillNum()
    WHandMgr.btlcity = nil
    if WHandMgr.list then
        WHandMgr.list:Over()
    end
    if WHandMgr.freedupltime then
        ValueModify.RemoveEventListen(ValueModify.type.free_jiebing, WHandMgr.freedupltime)
    end
    if WHandMgr.usedupltime then
        ValueModify.RemoveEventListen(ValueModify.type.use_jiebing_timers, WHandMgr.usedupltime)
    end
    WHandMgr.isinit = false
end

--更新手操view
function WHandMgr.UpdateHandView()
    local cft = WGroupMgr.IsInCFT()
    if UnLockMgr.GetUnLockState(UnLock.TDTX) and not (cft and 1 == CFTMgr.GetForce() ) then
        WHandMgr.unlock = true
        WHandMgr.list:Over()
        WHandMgr.list:InitUI()
        WHandMgr.freedupltime = ValueModify.AddEventListen(ValueModify.type.free_jiebing, function()
             WHandMgr.list:UpdateDuplTimes() 
        end)
        WHandMgr.usedupltime = ValueModify.AddEventListen(ValueModify.type.use_jiebing_timers, function()
             WHandMgr.list:UpdateDuplTimes() 
        end)
        WHandMgr.isinit = true
    else
        WHandMgr.isinit = false
        WHandMgr.unlock = false
        WHandMgr.list:Over()
    end
end

--删除手操view,跨服1v1观战需要
function WHandMgr.RemoveHandView(  )
    if UnLockMgr.GetUnLockState(UnLock.TDTX) then
        WHandMgr.isinit = false
        WHandMgr.unlock = false
        WHandMgr.list:Over()
    end
end

--添加手操功能
function WHandMgr.EnterMacBtl(cityid)
    if not UnLockMgr.GetUnLockState(UnLock.TDTX) then return end    
    WUIMgr.SetVisible(true)
    WHandMgr.CloseMenu()
    WHandMgr.CloseLines()
    WHandMgr.SetBtlMacroCity(cityid)
    WHandMgr.list:SetWatchBtlCity(cityid)
    WHandMgr.UpdateMenuHandle()
   if WGroupMgr.IsInWld() == true and WorldMgr.IsActive() == false then
        RMsgMgr.JoinWldGroup()
        WHandMgr.GetUnitList(cityid)
        WCardsMgr.Start()
    end
    if WGroupMgr.IsInCrs() == true and CrossMgr.IsActive() == false then
        CMsgMgr.JoinWldGroup()
        WHandMgr.GetUnitList(cityid)
        WCardsMgr.Start()
    end
    if WGroupMgr.IsInEpt() == true and EptMgr.IsActive() == false then
        EMsgMgr.JoinWldGroup()
        WHandMgr.GetUnitList(cityid)
        WCardsMgr.Start()
    end
    if WGroupMgr.IsInCFT() == true and CFTMgr.IsActive() == false then
        CFTMsgMgr.JoinWldGroup()
        WHandMgr.GetUnitList(cityid)
        WCardsMgr.Start()
    end
end

--进入世界
function WHandMgr.EnterWorld()
    if not UnLockMgr.GetUnLockState(UnLock.TDTX) then return end 
    WHandMgr.list:SetCoverVisible(false)
    WRydMgr.CloseHandRyds()
    WHandMgr.CloseMenu()
end

--添加手操功能
function WHandMgr.Intent()
    WHandMgr.EnterMacBtl(0)
end

--获取父节点
function WHandMgr.GetParent()
    return WHandMgr.parent
end

function WHandMgr.CloseMenu()
    return WHandMgr.list:CloseAllMenu()
end

--显示部队导航线
function WHandMgr.ShowLineByAid(armyUid)
    local itemview = WHandMgr.list:GetHandView(armyUid)
    if itemview then
        itemview:ShowLine()
    end
end

--隐藏部队导航线
function WHandMgr.CloseLines()
    WHandMgr.list:CloseLines()
end

--更新部队状态变化
function WHandMgr.UpdateArmyState(data)
    if WHandMgr.list then
        WHandMgr.list:UpdateArmyState(data)
    end
end

--更新部队状态变化
function WHandMgr.UpdateMenuHandle()
    if WHandMgr.list then
        WHandMgr.list:UpdateMenuHandle()
    end
end

function WHandMgr.InitKillNum()
    local armylist = WArmyMgr.GetArmyList()
    for k,warmy in pairs(armylist) do
        WHandMgr.UpdateKillNum({armyId = warmy.data.armyId,killNum = warmy.data.killNum})
    end
end

function WHandMgr.UpdateKillNum(data)
    print("XP:data  "..data.armyId.."  "..data.killNum)
    if WHandMgr.list then
        WHandMgr.list:UpdateKillNum(data.armyId,data.killNum)
    end
end

function WHandMgr.FreeKillNum()
    if WHandMgr.list then
        WHandMgr.list:FreeKillNum()
    end
end

function WHandMgr.UpdateArmyHp(data)
    WHandMgr.list:UpdateArmyHp(data)
end

--手操是否激活
function WHandMgr.IsActive()
    return WHandMgr.isinit  
end

--获取英雄头像的点击Btn
function WHandMgr.GetClickBtn(armyId)
    return WHandMgr.list:GetClickBtn(WArmyMgr.GetIdByArmyId(armyId)) 
end

--获取部队头像的位置
function WHandMgr.GetArmyWolrdPos(armyuid)
    local btn  = WHandMgr.list:GetClickBtn(armyuid) 
    if btn then
        local rect = btn:GetAABBRect()
        return cc.pAdd(cc.p(rect.x,rect.y),cc.p(rect.w/2,rect.h/2))
    else
        return cc.p(0,0)
    end
end

--获取部队头像的世界地图位置
function WHandMgr.GetArmyWldPos(armyid)
    return cc.pAdd(cc.pAdd(WHandPos[armyid],cc.p(108,0)),cc.p(WViewMgr.Width,WViewMgr.Height/2))
end

--获取英雄头像的点击Btn
function WHandMgr.Update()
    if not WHandMgr.unlock and UnLockMgr.GetUnLockState(UnLock.TDTX) then
        WHandMgr.UpdateHandView()
    end
end

--地图移动
function WHandMgr.UpdatePos()
    WHandMgr.CloseLines()
end

--获取部队1的点击按钮
function WHandMgr.GetFullHpBtn()
    -- return wolf.UnitUIMgr:GetUINode(MainUI.ui, "Layout_unit_info/unit_info/unit_1/world_ui_unit_info/btn_operate")
end


--军团策略
function WHandMgr.StrategyUnit(strategy,army,areaId)
    local function ShowUnit(data, anime)
        local in_unit = WCityMgr.cityunitlist
        WCityMgr.cityunitlist = {}
        local unit_cur = nil
        for var, info in pairs(in_unit) do
            if info["id"] ~= data["id"] then
                table.insert(WCityMgr.cityunitlist, info)
            else
                unit_cur = info
            end
        end

        if unit_cur then
            for var, info in pairs(WCityMgr.unitlist) do
                if info["id"] == unit_cur["id"] then
                    local ui_anime = info["ui"]:GetChildByName("world_city_select_unit")
                    ui_anime:PlayUser(anime)
                    ui_anime:AddEventLua(Evt.Evt_Core_UI_Action_Over, function( ... )
                        info["ui"]:Hide()
                    end)
                    break
                end
            end
        end
    end
    if strategy == "retreat" then
        Network.Send_B(WPack("retreat"), { armyId = army.data.armyId, areaId = areaId}, function( evt_data )
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                AudioMgr.PlaySound(AudioMgr.WorldSound.Retreat, false)
                MessageInfo.ShowMsgError("world_info_chetui")
                --ShowUnit(army.data, UIAct.user_2)
            end
        end)
        return
    end
    if strategy == "dart" then
        Network.Send_B(WPack("dart"), {armyId = army.data.armyId, areaId = areaId}, function (evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                AudioMgr.PlaySound(AudioMgr.WorldSound.Dart, false)
                MessageInfo.ShowMsgError("world_info_tujing")
                 --ShowUnit(army.data, UIAct.user_1)
            end
        end)
        return 
    end
    if strategy == "dis_dart" then
        MessageInfo.ShowMsgError("world_info_bunengtujin")
        return 
    end
    if strategy == "dis_retreat" then
        MessageInfo.ShowMsgError("world_info_bunengchetui")
        return 
    end
end

--请求部队幻影
function WHandMgr.DuplAmry(army,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

            ValueModify.ModifyValue(ValueModify.type.max_jiebing_timers, recv_data.data.maxTimes)
            local time = tonumber(ValueModify.GetValue(ValueModify.type.free_jiebing))
            if time ~= recv_data.data.freeDuplicationTimes then
                print("DUPL:recv_data.data.freeDuplicationTimes"..recv_data.data.freeDuplicationTimes)
                ValueModify.ModifyValue(ValueModify.type.free_jiebing, recv_data.data.freeDuplicationTimes)
            end
            local time = tonumber(ValueModify.GetValue(ValueModify.type.free_jiebing))
            if time ~= recv_data.data.usedTimes then
                print("DUPL:recv_data.data.use_jiebing_timers"..recv_data.data.usedTimes)
                ValueModify.ModifyValue(ValueModify.type.use_jiebing_timers, recv_data.data.usedTimes)
            end

            local duplstr = Utils.GetString("world_info_jiebing")
            MessageInfo.ShowMsgError(string.format(duplstr,army.data.mainGeneralName))
        else
            MessageInfo.ShowMsgError(recv_data.data.msg)
        end
        if callback then callback() end
    end
    Network.Send_B(WPack("duplication"), {armyId = army.data.armyId}, Recv)
end

--请求部队出击(单挑)
function WHandMgr.AtkArmy(armyid,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            AudioMgr.PlaySound(AudioMgr.FxSound.Begin1V1)
            MessageInfo.ShowMsgError("world_info_dantiao")
            if callback then callback() end
        end
    end
    Network.Send_B(WPack("duel"), {armyId = armyid}, Recv)
end


--召唤军团
function WHandMgr.MoveToPreview(armyId,areaId,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if callback then callback(recv_data) end
    end
    Network.Send_B(WPack("moveToPreview"), {armyId = armyId, areaId = areaId}, Recv)
end

--召唤军团
function WHandMgr.ConveneUnit(army,parm,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            WCityMgr.ShowFlag(army.data.id,parm.areaId)
            local road = {}
            for var, data in pairs(recv_data["data"]["path"]) do
                table.insert(road, data["areaId"])
            end
            WRoadMgr.SetArmyRoad(army.data.id, road)
            army:PlaySound()       
            local areaId,armyId = WCityMgr.GetSearchCity()  
            if parm.areaId == areaId then
                GuideMgr.CheckClose(true)
            end
        end
        if callback then callback() end
    end
    if parm.areaId == nil then
        parm.areaId = WHandMgr.btlcity
    end
    Network.Send_B(WPack("moveTo"), parm, Recv)
end

--停止军团
function WHandMgr.StopUnit(unitId,armyId,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            MessageInfo.ShowMsgError("world_info_tingzhi")
            WRoadMgr.StopArmyRoad(unitId)
            if callback then callback() end
        else
            MessageInfo.ShowMsgError(recv_data.data.msg)
        end
    end
    Network.Send_B(WPack("stopMove"), { armyId = armyId }, Recv)
end

--部队上阵
function WHandMgr.OnLine(armyuid,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            AudioMgr.PlaySound(AudioMgr.FxSound.Begin1V1)
            if callback then callback() end
        else
            MessageInfo.ShowMsgError(recv_data.data.msg)
        end
    end
    Network.Send_B(WPack("world@joinWar"), { armyId = armyuid }, Recv)
end

--请求部队数据
function WHandMgr.GetUnitList(cityid)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            WArmyMgr.InitArmyList(recv_data.data.unitList)
            WHandMgr.UpdateHandView()
            WHandMgr.list:SetWatchBtlCity(cityid)
        else
            MessageInfo.ShowMsgError(recv_data.data.msg)
        end
    end
    Network.Send_B(WPack("getUnitList"), {}, Recv)
end

--进入攻城战的城市
function WHandMgr.SetBtlMacroCity(cityid)
    WHandMgr.btlcity = cityid
end

--进入攻城战的城市
function WHandMgr.GetBtlMacroCity()
    return WHandMgr.btlcity
end

function WHandMgr.LoadRes()
    if WHandMgr.list then
        WHandMgr.list:LoadRes()
    end
end

function WHandMgr.FreeRes()
    if WHandMgr.list then
        WHandMgr.list:FreeRes()
    end
end

return WHandMgr