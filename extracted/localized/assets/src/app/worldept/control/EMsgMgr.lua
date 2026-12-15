--世界消息管理
EMsgMgr = EMsgMgr or {}
EMsgMgr.__name = "EMsgMgr"

EMsgMgr.netlist = {
    ["yz@push@worldAreaState"]                              = 1,                                        --世界城池发生变化
    ["yz@push@worldToken"]                                  = 2,
    ["yz@push@worldGuide"]                                  = 3,
    ["yz@push@wantTask"]                                    = 4,
    ["yz@push@worldAreaInOrOut"]                            = 5,
    ["yz@push@areaUnitNumChange"]                           = 6,
    ["yz@push@worldUnitState"]                              = 7, 
    ["yz@push@worldUnitHpChange"]                           = 8,
    ["yz@push@nationTaskChange"]                            = 9,
    ["yz@push@nationTaskRequestChange"]                     = 10,
    ["yz@push@edictTaskChange"]                             = 11,
    ["yz@push@nationTaskPlayerStoneChange"]                 = 12,
    ["yz@push@nationTaskNationStoneChangecontent"]          = 13,
    ["yz@push@nationTaskManCityChange"]                     = 14,
    ["yz@push@nationTaskEnd"]                               = 15,
    ["yz@push@nationTask"]                                  = 16,
    ["yz@push@world"]                                       = 17,
    ["yz@push@areaEvent"]                                   = 19,
    ["yz@push@worldUnitChange"]                             = 20,
    ["yz@push@unitDie"]                                     = 21,
    ["yz@push@battleEvent"]                                 = 22,
    ["yz@push@campTaskChange"]                              = 23,
    ["yz@push@worldAreaBattleEnd"]                          = 24,
    ["yz@push@nationToken"]                                 = 25,
    ["yz@push@playerArmyKillNum"]                           = 28,
    ["yz@push@areaHp"]                                      = 29,
    ["yz@push@gwState"]                                     = 30,
    ["push@forceName"]                                      = 31,
}   

function EMsgMgr.Init() 
    EMsgMgr.pushlist = {}   
end

function EMsgMgr.Start()
    EMsgMgr.pushlist = {}
    EMsgMgr.ReqWldMsg()
end  

function EMsgMgr.Free() 
    EMsgMgr.pushlist = {}   
    EMsgMgr.initover = false
end

function EMsgMgr.Over()
    EMsgMgr.initover = false
end

function EMsgMgr.ReqWldMsg()
    AppUser.RemoveUpdate("EMsgMgr")
    EMsgMgr.initover = false
    UICloudMgr.PreSet(WUIMgr.UILB1) 

    Network.Send_A("yz@getWorldInfo",{}, function (eventData)
        if PageMgr.IsInEptScene() == false then return end
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            WLog("recvData.data",recvData.data)
            TipsMgr.ShowKfyzTaskStartCD(math.floor(recvData.data.prepareLeftTime/1000), "kfyz_result_info_29")
            WCcxlMgr.InitList()
            EptMgr.SetForce(recvData.data.roleForceId)
            WMiniMgr.InitFogList({})
            WNTaskMgr.InitLevelList(recvData.data["nationLevels"])
            WCityMgr.UpdateCityList(recvData.data["areaList"])
            WXgghMgr.InitInfoList(recvData.data.forceInfo)
            WArmyMgr.InitArmyList(recvData.data["unitList"])
            WViewMgr.ClearCameraPosRecord()
            WViewMgr.UpdateCameraPos(WKfyzMgr.IsInDef() == false and 4 or nil)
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
            local rankKill = recvData.data.rankKill
            if rankKill then
                MainUI.DelayChangeKillRank( rankKill )
            end
            if PageMgr.IsInBtlMacro() == true then
                WHandMgr.EnterMacBtl(WCityMgr.GetCurAreaId())
            end
            
            EMsgMgr.initover = true
            EptMgr.OnMsgLoadEnd()
            WViewMgr.RefreshMapView()
        else
            MessageInfo.ShowMsgNormal(recvData.data.msg)
        end
        UICloudMgr.Show() 
    end)
end  

function EMsgMgr.JoinWldGroup()
    Network.Send_B("yz@joinWorldGroup",{},function() end)
    AppUser.AddUpdate("EMsgMgr",function ()
        EMsgMgr.ServerPush2()
    end)
end

function EMsgMgr.LeaveWldGroup()
    WHandMgr.Over()
    WViewMgr.ClearCameraPosRecord()
    AppUser.RemoveUpdate("EMsgMgr")
    Network.Send_A("yz@leaveWorldGroup",{},function() end)
     print("yz@leaveWorldGroup")
end

function EMsgMgr.ReConnect()
    --1.引導 2.紅點
    if PageMgr.IsEptScene() then
        if PageMgr.IsEptMgr() == true then
            EMsgMgr.ReqWldMsg()
        else
            PageMgr.SetMgrBackGround("EptMgr",true)          
        end
    end
    Network.Send_A("player@reload",{["types"] = {2,3}}, function (eventData)
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            RedPointMgr.ReloadList(recvData.data["prompts"])
            WKfyzMgr.PushKfyzData(recvData.data["yzObject"])
        else
            print("player@reload error: "..recvData.data.msg)
        end
    end)
end

function EMsgMgr.ServerPush1()
    if not EMsgMgr.initover then return end
    if table.nums(EMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(EMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = EMsgMgr.netlist[cmd]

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
            EMsgMgr.WldPush(msg["data"])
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
    EMsgMgr.pushlist = {}
end

function EMsgMgr.ServerPush2()
    if table.nums(EMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(EMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = EMsgMgr.netlist[cmd]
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
    EMsgMgr.pushlist = {}
end
function EMsgMgr.WldPush(data)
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
function EMsgMgr.handleEptPush(cmd,msg)
    local data = {}
    data["cmd"] = cmd
    data["msg"] = msg
    table.insert(EMsgMgr.pushlist, data)
end

return EMsgMgr
