--部队手操
PHandMgr = PHandMgr or {}
PHandMgr.__name = "PHandMgr"

function PHandMgr.Init()
    --手操列表
    PHandMgr.list = PHandListModel.new()
    --手操解锁
    PHandMgr.unlock = false
    --父亲节点
    PHandMgr.parent = nil
    --初始化
    PHandMgr.isinit = false
end

function PHandMgr.Start()
    PHandMgr.btlcity = nil
end

function PHandMgr.Free()
    PHandMgr.Over() 
    PHandMgr.list = nil
end 

function PHandMgr.Over()
    PHandMgr.btlcity = nil
    PHandMgr.list:Over()
    if PHandMgr.dupltime then
        ValueModify.RemoveEventListen(ValueModify.type.free_jiebing, PHandMgr.dupltime)
    end
    PHandMgr.isinit = false
end

--更新手操view
function PHandMgr.UpdateHandView()
    if UnLockMgr.GetUnLockState(UnLock.TDTX) then
        PHandMgr.unlock = true
        PHandMgr.list:Over()
        PHandMgr.list:InitUI()
        PHandMgr.dupltime = ValueModify.AddEventListen(ValueModify.type.free_jiebing, function()
             PHandMgr.list:UpdateDuplTimes() 
        end)
        PHandMgr.isinit = true
    else
        PHandMgr.isinit = false
        PHandMgr.unlock = false
        PHandMgr.list:Over()
    end
end

--添加手操功能
function PHandMgr.EnterMacBtl(cityid)
    if not UnLockMgr.GetUnLockState(UnLock.TDTX) then return end    
    PCityMgr.SetInCity(cityid)
    PUIMgr.SetVisible(true)
    PHandMgr.CloseMenu()
    PHandMgr.SetBtlMacroCity(cityid)
    PHandMgr.CloseLines()
    PHandMgr.list:SetWatchBtlCity(cityid)
    PHandMgr.UpdateMenuHandle()
end

--进入世界
function PHandMgr.EnterWorld()
    if not UnLockMgr.GetUnLockState(UnLock.TDTX) then return end 
    PHandMgr.list:SetCoverVisible(false)
    PRydMgr.CloseHandRyds()
    PHandMgr.CloseMenu()
end

--添加手操功能
function PHandMgr.Intent()
    PHandMgr.EnterMacBtl(0)
end

--获取父节点
function PHandMgr.GetParent()
    return PHandMgr.parent
end

function PHandMgr.CloseMenu()
    return PHandMgr.list:CloseAllMenu()
end

--显示部队导航线
function PHandMgr.ShowLineByAid(armyUid)
    local itemview = PHandMgr.list:GetHandView(armyUid)
    if itemview then
        itemview:ShowLine()
    end
end

--隐藏部队导航线
function PHandMgr.CloseLines()
    PHandMgr.list:CloseLines()
end

--更新部队状态变化
function PHandMgr.UpdateArmyState(data)
    if PHandMgr.list then
        PHandMgr.list:UpdateArmyState(data)
    end
end

--更新部队状态变化
function PHandMgr.UpdateMenuHandle()
    if PHandMgr.list then
        PHandMgr.list:UpdateMenuHandle()
    end
end

function PHandMgr.UpdateArmyHp(data)
    PHandMgr.list:UpdateArmyHp(data)
end

--手操是否激活
function PHandMgr.IsActive()
    return PHandMgr.isinit  
end

--获取英雄头像的View
function PHandMgr.GetClickView(armyId)
    local armyId = PArmyMgr.GetIdByArmyId(armyId)
    local view = PHandMgr.list:GetView(armyId)
    return view
end

--获取英雄头像的点击Btn
function PHandMgr.GetClickBtn(armyId)
    return PHandMgr.list:GetClickBtn(PArmyMgr.GetIdByArmyId(armyId)) 
end

--获取部队头像的位置
function PHandMgr.GetArmyWolrdPos(armyuid)
    local btn  = PHandMgr.list:GetClickBtn(armyuid) 
    if btn then
        local rect = btn:GetAABBRect()
        return cc.pAdd(cc.p(rect.x,rect.y),cc.p(rect.w/2,rect.h/2))
    else
        return cc.p(0,0)
    end
end

--获取部队头像的世界地图位置
function PHandMgr.GetArmyWldPos(armyid)
    return cc.pAdd(cc.pAdd(WHandPos[armyid],cc.p(108,0)),cc.p(PViewMgr.Width,PViewMgr.Height/2))
end

--获取英雄头像的点击Btn
function PHandMgr.Update()
    if not PHandMgr.unlock and UnLockMgr.GetUnLockState(UnLock.TDTX) then
        PHandMgr.UpdateHandView()
    end
end

--地图移动
function PHandMgr.UpdatePos()
    PHandMgr.CloseLines()
end

--获取部队1的点击按钮
function PHandMgr.GetFullHpBtn()
    -- return wolf.UnitUIMgr:GetUINode(MainUI.ui, "Layout_unit_info/unit_info/unit_1/world_ui_unit_info/btn_operate")
end


--军团策略
function PHandMgr.StrategyUnit(strategy,army,areaId)
    local function ShowUnit(data, anime)
        local in_unit = PCityMgr.cityunitlist
        PCityMgr.cityunitlist = {}
        local unit_cur = nil
        for var, info in pairs(in_unit) do
            if info["id"] ~= data["id"] then
                table.insert(PCityMgr.cityunitlist, info)
            else
                unit_cur = info
            end
        end

        if unit_cur then
            for var, info in pairs(PCityMgr.unitlist) do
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
        Network.Send_B("campWorld@retreat", { armyId = army.data.armyId, areaId = areaId}, function( evt_data )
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
        Network.Send_B("campWorld@dart", {armyId = army.data.armyId, areaId = areaId}, function (evt_data)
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
function PHandMgr.DuplAmry(army,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local duplstr = Utils.GetString("world_info_jiebing")
            MessageInfo.ShowMsgError(string.format(duplstr,army.data.mainGeneralName))
        else
            MessageInfo.ShowMsgError(recv_data.data.msg)
        end
        if callback then callback() end
    end
    Network.Send_B(("campWorld@duplication"), {armyId = army.data.armyId}, Recv)
end

--请求部队出击(单挑)
function PHandMgr.AtkArmy(armyid,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            AudioMgr.PlaySound(AudioMgr.FxSound.Begin1V1)
            MessageInfo.ShowMsgError("world_info_dantiao")
            if callback then callback() end
        end
    end
    Network.Send_B("campWorld@duel", {armyId = armyid}, Recv)
end


--召唤军团
function PHandMgr.MoveToPreview(armyId,areaId,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if callback then callback(recv_data) end
    end
    Network.Send_B("campWorld@moveToPreview", {armyId = armyId, areaId = areaId}, Recv)
end

--召唤军团
function PHandMgr.ConveneUnit(army,parm,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            PCityMgr.ShowFlag(army.data.id,parm.areaId)
            local road = {}
            for var, data in pairs(recv_data["data"]["path"]) do
                table.insert(road, data["areaId"])
            end
            PRoadMgr.SetArmyRoad(army.data.id, road)
            army:PlaySound()       
            local areaId,armyId = PCityMgr.GetSearchCity()  
            if parm.areaId == areaId then
                GuideMgr.CheckClose(true)
            end
        end
        if callback then callback() end
    end
    if parm.areaId == nil then
        parm.areaId = PHandMgr.btlcity
    end
    Network.Send_B(("campWorld@moveTo"), parm, Recv)
end

--停止军团
function PHandMgr.StopUnit(unitId,armyId,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            MessageInfo.ShowMsgError("world_info_tingzhi")
            PRoadMgr.StopArmyRoad(unitId)
            if callback then callback() end
        else
            MessageInfo.ShowMsgError(recv_data.data.msg)
        end
    end
    Network.Send_B(("campWorld@stopMove"), { armyId = armyId }, Recv)
end

--部队上阵
function PHandMgr.OnLine(armyuid,callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            AudioMgr.PlaySound(AudioMgr.FxSound.Begin1V1)
            if callback then callback() end
        else
            MessageInfo.ShowMsgError(recv_data.data.msg)
        end
    end
    Network.Send_B("campWorld@joinWar", { armyId = armyuid }, Recv)
end

--进入攻城战的城市
function PHandMgr.SetBtlMacroCity(cityid)
    PHandMgr.btlcity = cityid
end

--引导进城按钮
function PHandMgr.GuideArmy1Menu()
    local warmy = PArmyMgr.GetArmyByArmyId(1)
    if warmy ~= nil then
        PHandMgr.list:GuideArmy1Menu(warmy.data)
    end
end

function PHandMgr.LoadRes()
    if PHandMgr.list then
        PHandMgr.list:LoadRes()
    end
end

function PHandMgr.FreeRes()
    if PHandMgr.list then
        PHandMgr.list:FreeRes()
    end
end

return PHandMgr