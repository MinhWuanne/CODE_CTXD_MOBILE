--全明星赛世界消息管理
QMXMsgMgr = QMXMsgMgr or {}
QMXMsgMgr.__name = "QMXMsgMgr"

QMXMsgMgr.netlist = {
    ["qmx@push@worldAreaState"]                              = 1,                                        --世界城池发生变化
    ["qmx@push@worldToken"]                                  = 2,
    ["qmx@push@worldGuide"]                                  = 3,
    ["qmx@push@wantTask"]                                    = 4,
    ["qmx@push@worldAreaInOrOut"]                            = 5,
    ["qmx@push@areaUnitNumChange"]                           = 6,
    ["qmx@push@worldUnitState"]                              = 7, 
    ["qmx@push@worldUnitHpChange"]                           = 8,
    ["qmx@push@nationTaskChange"]                            = 9,
    ["qmx@push@TaskRequestChange"]                           = 10,
    ["qmx@push@edictTaskChange"]                             = 11,
    ["qmx@push@nationTaskPlayerStoneChange"]                 = 12,
    ["qmx@push@nationTaskNationStoneChangecontent"]          = 13,
    ["qmx@push@nationTaskManCityChange"]                     = 14,
    ["qmx@push@nationTaskEnd"]                               = 15,
    ["qmx@push@nationTask"]                                  = 16,
    ["qmx@push@world"]                                       = 17,
    ["qmx@push@areaEvent"]                                   = 19,
    ["qmx@push@worldUnitChange"]                             = 20,
    ["qmx@push@unitDie"]                                     = 21,
    ["qmx@push@battleEvent"]                                 = 22,
    ["qmx@push@campTaskChange"]                              = 23,
    ["qmx@push@worldAreaBattleEnd"]                          = 24,
    ["qmx@push@nationToken"]                                 = 25,
    ["qmx@push@playerArmyKillNum"]                           = 28,
    ["qmx@push@areaHp"]                                      = 29,
    ["qmx@push@gwState"]                                     = 30,
    ["push@forceName"]                                       = 31,
}   

function QMXMsgMgr.Init() 
    QMXMsgMgr.pushlist = {}
    QMXMsgMgr.lock_count = 0
end

function QMXMsgMgr.Start()
    QMXMsgMgr.pushlist = {}
    
    QMXMsgMgr.ReqWldMsg()
end  

function QMXMsgMgr.SetGrounpId( group_id )
    QMXMsgMgr.group_id = group_id
end

function QMXMsgMgr.GetGrounpId()
    return QMXMsgMgr.group_id
end

function QMXMsgMgr.Free() 
    QMXMsgMgr.pushlist = {}   
    QMXMsgMgr.initover = false
    QMXMsgMgr.group_id = 0
end

function QMXMsgMgr.Over()
    QMXMsgMgr.initover = false
    QMXMsgMgr.group_id = 0
end

function QMXMsgMgr.ReqWldMsg()
    AppUser.RemoveUpdate("QMXMsgMgr")
    QMXMsgMgr.initover = false
    UICloudMgr.PreSet(WUIMgr.UILB1) 

    Network.Send_A("qmx@getWorldInfo",{["groupId"] = QMXMsgMgr.group_id}, function (eventData)
        if PageMgr.IsInQMXScene() == false then return end
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            -- 加入全明星聊天組
            QMXMsgMgr.joinOrLeavelQmxChatGroup(1)
            -- WLog("recvData.data",recvData.data)
            -- TipsMgr.ShowKfyzTaskStartCD(math.floor(recvData.data.prepareLeftTime/1000), "kfyz_result_info_29")
            -- WCcxlMgr.InitList()
            QMXMgr.SetForce(recvData.data.roleForceId)
            QMXMgr.SetIsCounsellor(recvData.data.isCounsellor)
            WMiniMgr.InitFogList({})
            WNTaskMgr.InitLevelList(recvData.data["nationLevels"])
            WCityMgr.UpdateCityList(recvData.data["areaList"])
            WXgghMgr.InitInfoList(recvData.data.forceInfo)
            WViewMgr.ClearCameraPosRecord()
            if QMXMsgMgr.group_id == 0 and #recvData.data["unitList"] > 0 then
                WArmyMgr.InitArmyList(recvData.data["unitList"])
                WHandMgr.UpdateHandView()
                local armydata = nil
                for i=1,#recvData.data["unitList"] do
                    armydata = recvData.data["unitList"][i]
                    if armydata then
                        break
                    end
                end

                WViewMgr.UpdateCameraPos(recvData.data.roleForceId)

                WNTaskMgr.InitTask(recvData.data.nationTask)
                WTJXRMgr.InitTJXRList(recvData.data.nationTask)
                WMiniMgr.UpdateNTFlags(recvData.data.nationTask)
                WGsccMgr.InitJshlList(recvData.data.nationTask)
            else
                -- MainUI.SetTokenVisible(true)
                MainUI.ShowNationTasks()

                WViewMgr.UpdateCameraPos(nil, 1)
            end

            WLog(" recvData.data.nationTask ",  recvData.data.nationTask )

            WEvtMgr.InitEventList(recvData.data.areaList)
            WTokenMgr.InitTokenList(recvData.data.tokenList)
            WGzksMgr.InitGzksList(recvData.data.nextTaskCd)
            WJshlMgr.InitJshlList(recvData.data.counsellorOrder)
            WBuffMgr.InitBuffList(recvData.data.nationBuffs)
            WUnionMgr.InitUnionList(nil)
            MainUI.SetCorpBtnVisible(false)

            --观察者就删除手操
            -- if not recvData.data["unitList"] then
            --     WHandMgr.RemoveHandView()
            -- end

            local rankKill = recvData.data.rankKill
            if rankKill then
                MainUI.DelayChangeKillRank( rankKill )
            end
            if PageMgr.IsInBtlMacro() == true then
                WHandMgr.EnterMacBtl(WCityMgr.GetCurAreaId())
            end
            
            QMXMsgMgr.initover = true
            QMXMgr.OnMsgLoadEnd()
            WViewMgr.RefreshMapView()
        else
            MessageInfo.ShowMsgNormal(recvData.data.msg)
        end
        UICloudMgr.Show() 
    end)
end  

function QMXMsgMgr.JoinWldGroup()
    Network.Send_B("qmx@joinWorldGroup",{},function() end)
    AppUser.AddUpdate("QMXMsgMgr",function ()
        QMXMsgMgr.ServerPush2()
    end)
end

function QMXMsgMgr.AddHoldGroup(  )
    print("QMXMsgMgr.AddHoldGroup")
    QMXMsgMgr.lock_count = QMXMsgMgr.lock_count + 1
    print(QMXMsgMgr.lock_count)
end

function QMXMsgMgr.ChecKHoldGroup( )
    print("ChecKHoldGroup")
    print(QMXMsgMgr.lock_count)
    if QMXMsgMgr.lock_count < 1 then
        return false
    end
    QMXMsgMgr.lock_count = QMXMsgMgr.lock_count - 1
    return true
end

function QMXMsgMgr.LeaveWldGroup()
    print("QMXMsgMgr.LeaveWldGroup")

    WHandMgr.Over()
    WViewMgr.ClearCameraPosRecord()
    AppUser.RemoveUpdate("QMXMsgMgr")
    if QMXMsgMgr.ChecKHoldGroup() then
        return
    end
    WGroupMgr.tp = WGroupMgr.NIL
    Network.Send_A("qmx@leaveWorldGroup",{},function() end)
    print("leaveWorldGroup")
end

-- 加入或离开聊天频道
function QMXMsgMgr.joinOrLeavelQmxChatGroup(tp)
    Network.Send_A("qmx@joinOrLeavelQmxChatGroup",{type = tp},function() end)
end

function QMXMsgMgr.ReConnect()
    --1.引導 2.紅點
    -- if PageMgr.IsEptScene() then
    --     if PageMgr.IsEptMgr() == true then
    --         QMXMsgMgr.ReqWldMsg()
    --     else
    --         PageMgr.SetMgrBackGround("QMXMsgMgr",true)          
    --     end
    -- end
    Network.Send_A("player@reload",{["types"] = {2,3}}, function (eventData)
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            RedPointMgr.ReloadList(recvData.data["prompts"])
        else
            print("player@reload error: "..recvData.data.msg)
        end
    end)
end

function QMXMsgMgr.ServerPush1()
    if not QMXMsgMgr.initover then return end
    if table.nums(QMXMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(QMXMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = QMXMsgMgr.netlist[cmd]

        if idx == 1 then
            WCityMgr.UpdateCityState(msg)
        end
        if idx == 2 then
            if msg and msg.data then
                WTipMgr.PushTip(msg["data"])
                WTokenMgr.PushToken(msg["data"])
                WCardsMgr.PushCard(msg["data"].areaId)
            end
        end
        if idx == 3 then
            WRwjxMgr.PushRwjxMsg(msg["data"])
        end
        if idx == 4 then
            WFuncMgr.PushTJL(msg["data"])
        end
        if idx == 5 then
            WSpriteMgr.PushSprite(msg["data"])
        end
        if idx == 6 then
            WCityMgr.UpdateCityArmyChange(msg)
        end
        if idx == 7 then
            WArmyMgr.UpdateArmysState(msg)
            WHandMgr.UpdateArmyState(msg.data)
        end
        if idx == 8 then
            WArmyMgr.UpdateArmyHP(msg["data"])
        end
        if idx == 9 then
            WMiniMgr.UpdateNTFlags(msg["data"])
            WTJXRMgr.InitTJXRList(msg["data"])
            WTokenMgr.UpdateNationTask(msg["data"])
            WGsccMgr.UpdateNationTask(msg["data"])
        end
        if idx == 10 then
            WMiniMgr.UpdateNTFlags(msg["data"])
            WTJXRMgr.InitTJXRList(msg["data"])
        end
        if idx == 11 then
        end
        if idx == 12 then
            WMiniMgr.UpdateNTFlags(msg["data"])
            WTJXRMgr.InitTJXRList(msg["data"])
        end
        if idx == 13 then
            WMiniMgr.UpdateNTFlags(msg["data"])
            WTJXRMgr.InitTJXRList(msg["data"])
        end
        if idx == 14 then
            WMiniMgr.UpdateNTFlags(msg["data"])
            WTJXRMgr.InitTJXRList(msg["data"])
        end
        if idx == 15 then
            WMiniMgr.FreeNTFlags()
            WTJXRMgr.FreeTJXRList()
        end
        if idx == 16 then
            WMiniMgr.UpdateNTFlags(msg["data"])
            WTJXRMgr.InitTJXRList(msg["data"])
            WTokenMgr.UpdateNationTask(msg["data"])
            WGsccMgr.UpdateNationTask(msg["data"])
        end
        if idx == 17 then
            QMXMsgMgr.WldPush(msg["data"])
        end
       
        if idx == 19 then
            WEvtMgr.PushEvents(msg["data"])
        end
        if idx == 20 then
            if PageMgr.IsInPreWarScene() == true then
                WArmyMgr.InitArmyList(msg.data.unitList)
                WHandMgr.UpdateHandView()
            end
        end
        if idx == 21 then
            WReportMgr.WorldBtlResult(msg["data"])
        end
        if idx == 22 then
            WReportMgr.WorldEvtResult(msg["data"])
        end
        if idx == 23 then
        end
        if idx == 24 then
            WCityMgr.UpdateCityBattleEnd(msg)
        end
        if idx == 25 then
            WJlzbMgr.NationToken(msg["data"])
        end
        if idx == 28 then
            WHandMgr.UpdateKillNum(msg["data"])
        end
        if idx == 29 then
            WCcxlMgr.PushAreaHpChange(msg["data"],false)
        end
        if idx == 30 then
            WKfyzMgr.PushKfyzData(msg["data"]["yzObject"])
        end
        if idx == 31 then
            WXgghMgr.InitInfoList(msg.data.forceInfo)
        end
    end
    QMXMsgMgr.pushlist = {}
end

function QMXMsgMgr.ServerPush2()
    if table.nums(QMXMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(QMXMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = QMXMsgMgr.netlist[cmd]
        if idx == 7 then
            WArmyMgr.UpdateArmysState(msg)
            WHandMgr.UpdateArmyState(msg.data)
        end
        if idx == 8 then
            WArmyMgr.UpdateArmyHP(msg.data)
        end

        if idx == 20 then
            if PageMgr.IsInWorldScene() == true then
                WArmyMgr.InitArmyList(msg.data.unitList)
                WHandMgr.UpdateHandView()
            end
        end
        if idx == 21 then
            WReportMgr.WorldBtlResult(msg.data)
        end
        if idx == 22 then
            WReportMgr.WorldEvtResult(msg.data)
        end
        if idx == 25 then
            WJlzbMgr.NationToken(msg.data)
        end
        if idx == 26 then
            WJshlMgr.PushJshl(msg.data)
        end
        if idx == 28 then
            WHandMgr.UpdateKillNum(msg.data)
        end
    end
    QMXMsgMgr.pushlist = {}
end
function QMXMsgMgr.WldPush(data)
    --1.国家级别列表
    if data.nationLevels then
        WNTaskMgr.InitLevelList(data.nationLevels)
    end
    --2.国家任务倒计时
    if data.nextTaskCd then
        WGzksMgr.InitGzksList(data.nextTaskCd)
    end
    --3.包围战
    if data.closeObj then
        WBwzMgr.PushBwz(data)
    end
end

--消息列表
function QMXMsgMgr.handleQMXPush(cmd,msg)
    local data = {}
    data["cmd"] = cmd
    data["msg"] = msg
    table.insert(QMXMsgMgr.pushlist, data)
end

return QMXMsgMgr