--世界消息管理
CFTMsgMgr = CFTMsgMgr or {}
CFTMsgMgr.__name = "CFTMsgMgr"

CFTMsgMgr.netlist = {
    ["ovo@push@worldAreaState"]                              = 1,                                        --世界城池发生变化
    ["ovo@push@worldToken"]                                  = 2,
    ["ovo@push@worldGuide"]                                  = 3,
    ["ovo@push@wantTask"]                                    = 4,
    ["ovo@push@worldAreaInOrOut"]                            = 5,
    ["ovo@push@areaUnitNumChange"]                           = 6,
    ["ovo@push@worldUnitState"]                              = 7, 
    ["ovo@push@worldUnitHpChange"]                           = 8,
    ["ovo@push@nationTaskChange"]                            = 9,
    ["ovo@push@TaskRequestChange"]                           = 10,
    ["ovo@push@edictTaskChange"]                             = 11,
    ["ovo@push@nationTaskPlayerStoneChange"]                 = 12,
    ["ovo@push@nationTaskNationStoneChangecontent"]          = 13,
    ["ovo@push@nationTaskManCityChange"]                     = 14,
    ["ovo@push@nationTaskEnd"]                               = 15,
    ["ovo@push@nationTask"]                                  = 16,
    ["ovo@push@world"]                                       = 17,
    ["ovo@push@areaEvent"]                                   = 19,
    ["ovo@push@worldUnitChange"]                             = 20,
    ["ovo@push@unitDie"]                                     = 21,
    ["ovo@push@battleEvent"]                                 = 22,
    ["ovo@push@campTaskChange"]                              = 23,
    ["ovo@push@worldAreaBattleEnd"]                          = 24,
    ["ovo@push@nationToken"]                                 = 25,
    ["ovo@push@playerArmyKillNum"]                           = 28,
    ["ovo@push@areaHp"]                                      = 29,
    ["ovo@push@gwState"]                                     = 30,
    ["push@forceName"]                                       = 31,
}   

function CFTMsgMgr.Init() 
    CFTMsgMgr.pushlist = {}
    CFTMsgMgr.lock_count = 0
end

function CFTMsgMgr.Start()
    CFTMsgMgr.pushlist = {}
    
    CFTMsgMgr.ReqWldMsg()
end  

function CFTMsgMgr.SetCorssId( cross_id )
    CFTMsgMgr.cross_id = cross_id
end

function CFTMsgMgr.Free() 
    CFTMsgMgr.pushlist = {}   
    CFTMsgMgr.initover = false
    CFTMsgMgr.cross_id = nil
end

function CFTMsgMgr.Over()
    CFTMsgMgr.initover = false
    CFTMsgMgr.cross_id = nil
end

function CFTMsgMgr.ReqWldMsg()
    -- if not CFTMsgMgr.cross_id then
    --     return
    -- end
    AppUser.RemoveUpdate("CFTMsgMgr")
    CFTMsgMgr.initover = false
    UICloudMgr.PreSet(WUIMgr.UILB1) 

    Network.Send_A("ovo@getWorldInfo",{["crossId"] = CFTMsgMgr.cross_id}, function (eventData)
        if PageMgr.IsInCFTScene() == false then return end
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            WLog("recvData.data",recvData.data)
            -- TipsMgr.ShowKfyzTaskStartCD(math.floor(recvData.data.prepareLeftTime/1000), "kfyz_result_info_29")
            -- WCcxlMgr.InitList()
            CFTMgr.SetForce(recvData.data.roleForceId)
            WMiniMgr.InitFogList({})
            WNTaskMgr.InitLevelList(recvData.data["nationLevels"])
            WCityMgr.UpdateCityList(recvData.data["areaList"])
            WXgghMgr.InitInfoList(recvData.data.forceInfo)
            WArmyMgr.InitArmyList(recvData.data["unitList"])
            WViewMgr.ClearCameraPosRecord()
            local armydata = nil
            for i=1,#recvData.data["unitList"] do
                armydata = recvData.data["unitList"][i]
                if armydata then
                    break
                end
            end
            WViewMgr.UpdateCameraPos(nil,armydata.areaId)
            -- WViewMgr.UpdateCameraPos(recvData.data.roleForceId)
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
            WUnionMgr.InitUnionList(nil)
            MainUI.SetCorpBtnVisible(false)
            --观察者就删除手操
            if tonumber(recvData.data.roleForceId) == 1 then
                WHandMgr.RemoveHandView()
            end
            local rankKill = recvData.data.rankKill
            if rankKill then
                MainUI.DelayChangeKillRank( rankKill )
            end
            if PageMgr.IsInBtlMacro() == true then
                WHandMgr.EnterMacBtl(WCityMgr.GetCurAreaId())
            end
            
            CFTMsgMgr.initover = true
            CFTMgr.OnMsgLoadEnd()
            WViewMgr.RefreshMapView()
        else
            MessageInfo.ShowMsgNormal(recvData.data.msg)
        end
        UICloudMgr.Show() 
    end)
end  

function CFTMsgMgr.JoinWldGroup()
    Network.Send_B("ovo@joinWorldGroup",{},function() end)
    AppUser.AddUpdate("CFTMsgMgr",function ()
        CFTMsgMgr.ServerPush2()
    end)
end

function CFTMsgMgr.AddHoldGroup(  )
    print("CFTMsgMgr.AddHoldGroup")
    CFTMsgMgr.lock_count = CFTMsgMgr.lock_count + 1
    print(CFTMsgMgr.lock_count)
end

function CFTMsgMgr.ChecKHoldGroup( )
    print("ChecKHoldGroup")
    print(CFTMsgMgr.lock_count)
    if CFTMsgMgr.lock_count < 1 then
        return false
    end
    CFTMsgMgr.lock_count = CFTMsgMgr.lock_count - 1
    return true
end

function CFTMsgMgr.LeaveWldGroup()
    print("CFTMsgMgr.LeaveWldGroup")

    WHandMgr.Over()
    WViewMgr.ClearCameraPosRecord()
    AppUser.RemoveUpdate("CFTMsgMgr")
    if CFTMsgMgr.ChecKHoldGroup() then
        return
    end
    WGroupMgr.tp = WGroupMgr.NIL
    Network.Send_A("ovo@leaveWorldGroup",{},function() end)
    print("leaveWorldGroup")
end

function CFTMsgMgr.ReConnect()
    --1.引導 2.紅點
    if PageMgr.IsEptScene() then
        if PageMgr.IsEptMgr() == true then
            CFTMsgMgr.ReqWldMsg()
        else
            PageMgr.SetMgrBackGround("CFTMsgMgr",true)          
        end
    end
    Network.Send_A("player@reload",{["types"] = {2,3}}, function (eventData)
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            RedPointMgr.ReloadList(recvData.data["prompts"])
        else
            print("player@reload error: "..recvData.data.msg)
        end
    end)
end

function CFTMsgMgr.ServerPush1()
    if not CFTMsgMgr.initover then return end
    if table.nums(CFTMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(CFTMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = CFTMsgMgr.netlist[cmd]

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
            CFTMsgMgr.WldPush(msg["data"])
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
    CFTMsgMgr.pushlist = {}
end

function CFTMsgMgr.ServerPush2()
    if table.nums(CFTMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(CFTMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = CFTMsgMgr.netlist[cmd]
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
    CFTMsgMgr.pushlist = {}
end
function CFTMsgMgr.WldPush(data)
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
function CFTMsgMgr.handleCFTPush(cmd,msg)
    local data = {}
    data["cmd"] = cmd
    data["msg"] = msg
    table.insert(CFTMsgMgr.pushlist, data)
end

return CFTMsgMgr