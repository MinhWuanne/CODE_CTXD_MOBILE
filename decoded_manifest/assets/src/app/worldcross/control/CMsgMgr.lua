--世界消息管理
CMsgMgr = CMsgMgr or {}
CMsgMgr.__name = "CMsgMgr"

CMsgMgr.netlist = {
    ["cross@push@worldAreaState"]                              = 1,                                        --世界城池发生变化
    ["cross@push@worldToken"]                                  = 2,
    ["cross@push@worldGuide"]                                  = 3,
    ["cross@push@wantTask"]                                    = 4,
    ["cross@push@worldAreaInOrOut"]                            = 5,
    ["cross@push@areaUnitNumChange"]                           = 6,
    ["cross@push@worldUnitState"]                              = 7,
    ["cross@push@worldUnitHpChange"]                           = 8,
    ["cross@push@nationTaskChange"]                            = 9,
    ["cross@push@nationTaskRequestChange"]                     = 10,
    ["cross@push@edictTaskChange"]                             = 11,
    ["cross@push@nationTaskPlayerStoneChange"]                 = 12,
    ["cross@push@nationTaskNationStoneChangecontent"]          = 13,
    ["cross@push@nationTaskManCityChange"]                     = 14,
    ["cross@push@nationTaskEnd"]                               = 15,
    ["cross@push@nationTask"]                                  = 16,
    ["cross@push@world"]                                       = 17,
    ["cross@push@areaEvent"]                                   = 19,
    ["cross@push@worldUnitChange"]                             = 20,
    ["cross@push@unitDie"]                                     = 21,
    ["cross@push@battleEvent"]                                 = 22,
    ["cross@push@campTaskChange"]                              = 23,
    ["cross@push@worldAreaBattleEnd"]                          = 24,
    ["cross@push@nationToken"]                                 = 25,
    ["cross@push@playerArmyKillNum"]                           = 28,
}   

function CMsgMgr.Init() 
    CMsgMgr.pushlist = {}   
end

function CMsgMgr.Start()
    CMsgMgr.ReqWldMsg()
end  

function CMsgMgr.Free() 
    CMsgMgr.pushlist = {}   
    CMsgMgr.initover = false
end

function CMsgMgr.Over()
    CMsgMgr.initover = false
end

function CMsgMgr.ReqWldMsg()
    AppUser.RemoveUpdate("CMsgMgr")
    CMsgMgr.initover = false
    UICloudMgr.PreSet(WUIMgr.UILB1) 

    Network.Send_A("cross@getWorldInfo",{}, function (eventData)
        if PageMgr.IsInCrossScene() == false then return end
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            CrossMgr.SetForce(recvData.data.roleForceId)
            WNTaskMgr.InitLevelList(recvData.data["nationLevels"])
            WCityMgr.UpdateCityList(recvData.data["areaList"])
            WArmyMgr.InitArmyList(recvData.data["unitList"])
            WViewMgr.ClearCameraPosRecord()
            WViewMgr.UpdateCameraPos(WArmyMgr.GetCrossForce())
            WHandMgr.UpdateHandView()
            WNTaskMgr.InitTask(recvData.data.nationTask)
            WTJXRMgr.InitTJXRList(recvData.data.nationTask)
            WMiniMgr.UpdateNTFlags(recvData.data.nationTask)
            WGsccMgr.InitJshlList(recvData.data.nationTask)
            WEvtMgr.InitEventList(recvData.data.areaList)
            WTokenMgr.InitTokenList(recvData.data.tokenList)
            WGzksMgr.InitGzksList(recvData.data.nextTaskCd)
            WJshlMgr.InitJshlList(recvData.data.counsellorOrder)
            WBuffMgr.InitBuffList(recvData.data.nationBuffs)
            MainUI.SetCorpBtnVisible(false)
            local rankKill = recvData.data.rankKill
            if rankKill then
                MainUI.DelayChangeKillRank( rankKill )
            end
            if PageMgr.IsInBtlMacro() == true then
                WHandMgr.EnterMacBtl(WCityMgr.GetCurAreaId())
            end
            
            CMsgMgr.initover = true
            CrossMgr.OnMsgLoadEnd()
            WViewMgr.RefreshMapView()
        else
            MessageInfo.ShowMsgNormal(recvData.data.msg)
        end
        UICloudMgr.Show() 
    end)
end  

function CMsgMgr.JoinWldGroup()
    Network.Send_B("cross@joinWorldGroup",{},function() end)
    AppUser.AddUpdate("CMsgMgr",function ()
        CMsgMgr.ServerPush2()
    end)
end

function CMsgMgr.LeaveWldGroup()
    WHandMgr.Over()
    WViewMgr.ClearCameraPosRecord()
    AppUser.RemoveUpdate("CMsgMgr")
    Network.Send_A("cross@leaveWorldGroup",{},function() end)
     print("cross@leaveWorldGroup")
end

function CMsgMgr.ReConnect()
    --1.引導 2.紅點
    if PageMgr.IsInCrossScene() then
        if PageMgr.IsInCrossMgr() == true then
            CMsgMgr.ReqWldMsg()
        else
            PageMgr.SetMgrBackGround("CrossMgr",true)          
        end
    end
    Network.Send_A("player@reload",{["types"] = {2}}, function (eventData)
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            RedPointMgr.ReloadList(recvData.data["prompts"])
        else
            print("player@reload error: "..recvData.data.msg)
        end
    end)
end

function CMsgMgr.ServerPush1()
    if not CMsgMgr.initover then return end
    if table.nums(CMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(CMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = CMsgMgr.netlist[cmd]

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
            CMsgMgr.WldPush(msg["data"])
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
    end
    CMsgMgr.pushlist = {}
end

function CMsgMgr.ServerPush2()
    if table.nums(CMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(CMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = CMsgMgr.netlist[cmd]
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
    CMsgMgr.pushlist = {}
end
function CMsgMgr.WldPush(data)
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
function CMsgMgr.handleCrsPush(cmd,msg)
    local data = {}
    data["cmd"] = cmd
    data["msg"] = msg
    table.insert(CMsgMgr.pushlist, data)
end

return CMsgMgr
