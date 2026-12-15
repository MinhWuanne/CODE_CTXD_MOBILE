--世界消息管理
RMsgMgr = RMsgMgr or {}
RMsgMgr.__name = "RMsgMgr"

RMsgMgr.netlist = {
    ["push@worldAreaState"]                              = 1,                                        
    ["push@worldToken"]                                  = 2,
    ["push@worldGuide"]                                  = 3,
    ["push@wantTask"]                                    = 4,
    ["push@worldAreaInOrOut"]                            = 5,
    ["push@areaUnitNumChange"]                           = 6,
    ["push@worldUnitState"]                              = 7,
    ["push@worldUnitHpChange"]                           = 8,
    ["push@nationTaskChange"]                            = 9,
    ["push@nationTaskRequestChange"]                     = 10,
    ["push@edictTaskChange"]                             = 11,
    ["push@nationTaskPlayerStoneChange"]                 = 12,
    ["push@nationTaskNationStoneChangecontent"]          = 13,
    ["push@nationTaskManCityChange"]                     = 14,
    ["push@nationTaskEnd"]                               = 15,
    ["push@nationTask"]                                  = 16,
    ["push@world"]                                       = 17,
    ["push@worldRoadTreasure"]                           = 18,
    ["push@areaEvent"]                                   = 19,
    ["push@worldUnitChange"]                             = 20,
    ["push@unitDie"]                                     = 21,
    ["push@battleEvent"]                                 = 22,
    ["push@campTaskChange"]                              = 23,
    ["push@worldAreaBattleEnd"]                          = 24,
    ["push@nationToken"]                                 = 25,
    ["push@counsellorToken"]                             = 26,
    ["push@league"]                                      = 27,
    ["push@playerArmyKillNum"]                           = 28,
    ["push@redHeroTaskChange"]                           = 29,
    ["push@resArmyClearUp"]                              = 30,
    ["push@resStart"]                                    = 31,
    ["push@resEnd"]                                      = 32,
    ["push@redHeroExchanged"]                            = 33,
    ["push@resAreaAdd"]                                  = 34,
    ["push@resAreaStateChange"]                          = 35,
    ["push@seasonChange"]                                = 36,
    ["push@escortTroop"]                                 = 37,
    ["push@killEscortTroop"]                             = 38,
    ["push@vehicleTaskStateChange"]                      = 39,
    ["push@vehicleStateChange"]                          = 40,
    ["push@forbiddenToken"]                              = 41,
    ["push@teamMemberOut"]                               = 42,
    ["push@teamMemberJoin"]                              = 43,
    ["push@teamInfo"]                                    = 44,
    ["push@teamTaskChange"]                              = 45,
    ["yz@push@gwState"]                                  = 46,
    ["push@teamNewApply"]                                = 47,
    ["push@legionAreaChange"]                            = 48,
    ["push@legionUnitChange"]                            = 49,
    ["push@legionIconShow"]                              = 50,
    ["push@legionTips"]                                  = 51,
    ["push@forceName"]                                   = 52,
    ["push@coliseumRankChange"]                          = 53,
}


function RMsgMgr.Init() 
    RMsgMgr.pushlist = {}   
end

function RMsgMgr.Start()
    RMsgMgr.ReqWldMsg()
end  

function RMsgMgr.Free() 
    RMsgMgr.pushlist = {}   
    RMsgMgr.initover = false
end

function RMsgMgr.Over()
    RMsgMgr.initover = false
end

function RMsgMgr.ReqWldMsg()
    AppUser.RemoveUpdate("RMsgMgr")
    RMsgMgr.initover = false
    UICloudMgr.PreSet(WUIMgr.UILB1) 

    Network.Send_A("getWorldInfo",{}, function (eventData)
        if PageMgr.IsInWorldScene() == false then return end
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            WViewMgr.UpdateCameraPos()
            WFogMgr.InitFogList(recvData.data.fogList)
            WMiniMgr.InitFogList(recvData.data.fogList)
            GuideMgr.InitTaskList(recvData.data.guideTasks)
            WNTaskMgr.InitLevelList(recvData.data.nationLevels)
            WCityMgr.UpdateCityList(recvData.data.areaList)
            WXgghMgr.InitInfoList(recvData.data.forceInfo)
            WZdrwMgr.InitZdrwIcon()
            WZdrwMgr.InitTeamTask(recvData.data.teamInfo)
            WArmyMgr.InitArmyList(recvData.data.unitList)
            WZybdMgr.InitZybdList(recvData.data.resourceArmy)
            WHandMgr.UpdateHandView()
            WJtxtMgr.InitJtxtInfo(recvData.data.legionInfo)
            WNTaskMgr.InitTask(recvData.data.nationTask)
            WTJXRMgr.InitTJXRList(recvData.data.nationTask)
            WMiniMgr.UpdateNTFlags(recvData.data.nationTask)
            WGsccMgr.InitJshlList(recvData.data.nationTask)
            WBoxMgr.InitBoxList(recvData.data.treasureRoads)
            WEvtMgr.InitEventList(recvData.data.areaList)
            WUnionMgr.InitUnionList(recvData.data.league)
            WMzTipMgr.InitLockList(recvData.data.freshmanLockAreas)
            WTokenMgr.InitTokenList(recvData.data.tokenList)
            WGzksMgr.InitGzksList(recvData.data.nextTaskCd)
            WJshlMgr.InitJshlList(recvData.data.counsellorOrder)
            WRwjxMgr.InitRwjxList(recvData.data.worldGuideTasks[1])
            WHjrwMgr.InitHjrwList(recvData.data.redHeroTaskList)
            WHszcMgr.InitHszcTask(recvData.data.vehicleTask)
            WYsbdMgr.InitYsbdList(recvData.data.escortTroop)
            WTipMgr.PushJzlState(recvData.data.forbiddenToken,true)
            WBuffMgr.InitBuffList(recvData.data.nationBuffs)
            if PageMgr.IsInBtlMacro() == true then
                WHandMgr.EnterMacBtl(WCityMgr.GetCurAreaId())
            end
            local rankKill = recvData.data.rankKill
            if rankKill then
                MainUI.DelayChangeKillRank( rankKill )
            end
            RMsgMgr.initover = true
            WorldMgr.OnMsgLoadEnd()
            WViewMgr.RefreshMapView()
            UICloudMgr.Show() 
            --
            -- 报错时保证世界主流程不会被阻塞
            if recvData.data.coliseumInfo then
                SecretArenaMgr.SetSecretArenaIcon(recvData.data.coliseumInfo.isOpen)
            end
        else
            print("getWorldInfo error: "..recvData.data.msg)
        end
    end)
end  

function RMsgMgr.JoinWldGroup()
    Network.Send_B("joinWorldGroup",{},function() end)
    AppUser.AddUpdate("RMsgMgr",function ()
        RMsgMgr.ServerPush2()
    end)
end

function RMsgMgr.LeaveWldGroup()
    WHandMgr.Over()
    AppUser.RemoveUpdate("RMsgMgr")
    Network.Send_A("leaveWorldGroup",{},function() end)
    print("@world:leaveWorldGroup")
end

function RMsgMgr.ReConnect()
    --1.引導 2.紅點
    if PageMgr.IsInWorldScene() == true then
        if PageMgr.IsInWorldMgr() == true then
            RMsgMgr.ReqWldMsg()
        else
            PageMgr.SetMgrBackGround("WorldMgr",true)          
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

function RMsgMgr.ServerPush1()
    if RMsgMgr.initover == false then return end
    if table.nums(RMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(RMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = RMsgMgr.netlist[cmd]

        if idx == 1 then
            WCityMgr.UpdateCityState(msg)
        end
        if idx == 2 then
            if msg and msg.data then
                WTipMgr.PushTip(msg.data)
                WTokenMgr.PushToken(msg.data)
                WCardsMgr.PushCard(msg.data.areaId)
            end
        end
        if idx == 3 then
            WRwjxMgr.PushRwjxMsg(msg.data)
        end
        if idx == 4 then
            WFuncMgr.PushTJL(msg.data)
        end
        if idx == 5 then
            WSpriteMgr.PushSprite(msg.data)
        end
        if idx == 6 then
            WCityMgr.UpdateCityArmyChange(msg)
        end
        if idx == 7 then
            if msg.data.type == WTag.TYPE_HSZC then
                WHszcMgr.PushHszcMsg(msg.data)
            else
                WArmyMgr.UpdateArmysState(msg)
                WHandMgr.UpdateArmyState(msg.data)
            end
        end
        if idx == 8 then
            WArmyMgr.UpdateArmyHP(msg.data)
        end
        if idx == 9 then
            WMiniMgr.UpdateNTFlags(msg.data)
            WTJXRMgr.InitTJXRList(msg.data)
            WTokenMgr.UpdateNationTask(msg.data)
            WGsccMgr.UpdateNationTask(msg.data)
            WZybdMgr.OnNationTaskChange(msg.data)
        end
        if idx == 10 then
            WMiniMgr.UpdateNTFlags(msg.data)
            WTJXRMgr.InitTJXRList(msg.data)
        end
        if idx == 11 then
            --
        end
        
        if idx == 12 then
            WMiniMgr.UpdateNTFlags(msg.data)
            WTJXRMgr.InitTJXRList(msg.data)
        end
        if idx == 13 then
            WMiniMgr.UpdateNTFlags(msg.data)
            WTJXRMgr.InitTJXRList(msg.data)
        end
        if idx == 14 then
            WMiniMgr.UpdateNTFlags(msg.data)
            WTJXRMgr.InitTJXRList(msg.data)
        end
        if idx == 15 then
            WMiniMgr.FreeNTFlags()
            WTJXRMgr.FreeTJXRList()
        end
        if idx == 16 then
            WMiniMgr.UpdateNTFlags(msg.data)
            WTJXRMgr.InitTJXRList(msg.data)
            WTokenMgr.UpdateNationTask(msg.data)
            WGsccMgr.UpdateNationTask(msg.data)
        end
        if idx == 17 then
            RMsgMgr.WldPush(msg.data)
        end
        if idx == 18 then
            WBoxMgr.PushRewards(msg.data)
        end
        if idx == 19 then
            WEvtMgr.PushEvents(msg.data)
        end
        if idx == 20 then
            if PageMgr.IsInWorldScene() then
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
        if idx == 23 then
            WarTaskMgr.PushTaskList(msg)
        end
        if idx == 24 then
            WCityMgr.UpdateCityBattleEnd(msg)
        end
        if idx == 25 then
            WJlzbMgr.NationToken(msg.data)
        end
        if idx == 26 then
            WJshlMgr.PushJshl(msg.data)
        end
        if idx == 27 then
            WUnionMgr.PushUnion(msg.data)
        end
        if idx == 28 then
            WHandMgr.UpdateKillNum(msg.data)
        end
        if idx == 29 then
            WHjrwMgr.PushHjrw(msg.data)
        end
        if idx == 30 then
            WZybdMgr.PushZybdDead(msg.data)
        end
        if idx == 31 then
            WZybdMgr.PushActivityStart(msg.data)
        end
        if idx == 32 then
            WZybdMgr.PushActivityEnd(msg.data)
        end
        if idx == 33 then
            WHjrwMgr.PushHjrwEnd(msg.data)
        end
        if idx == 34 then
            WZybdMgr.PushZybdAdd(msg.data)
        end
        if idx == 35 then
            WZybdMgr.PushZybdChange(msg.data)
        end
        if idx == 36 then
            WJjbhMgr.PushChange(msg.data.season)
        end
        if idx == 37 then
            WYsbdMgr.PushYsbd(msg.data)
        end
        if idx == 38 then
            WYsbdMgr.PushYsbdRwd(msg.data)
        end
        if idx == 39 then
            WHszcMgr.PushTaskState(msg.data)
        end
        if idx == 40 then
            WHszcMgr.PushHszcState(msg.data)
        end
        if idx == 41 then
            WTipMgr.PushJzlState(msg.data)
        end
        if idx == 42 then
            WZdrwMgr.OnTeamMemberOut(msg.data)
        end
        if idx == 43 then
            WZdrwMgr.OnTeamMemberJoin(msg.data)
        end
        if idx == 44 then
            WZdrwMgr.InitTeamTask(msg.data.teamInfo)
        end
        if idx == 45 then
            WZdrwMgr.TeamTaskChange(msg.data)
        end
        if idx == 46 then
            WKfyzMgr.PushKfyzData(msg.data.yzObject)
        end
        if idx == 47 then
            WZdrwMgr.UpdateRp2State(true)
        end
        if idx == 48 then
            WJtxtMgr.UpdateLegionAreas(msg.data)
        end
        if idx == 49 then
            WArmyMgr.UpdateLegionUnits(msg.data)
        end
        if idx == 50 then
            WJtxtMgr.ShowLegionIcon(msg.data)
        end
        if idx == 51 then
            WJtxtMgr.ShowLegionLeadMsg(msg.data)
        end
        if idx == 52 then
            WXgghMgr.InitInfoList(msg.data.forceInfo)
        end
        if idx == 53 then
            WArmyMgr.UpdateArmysColiseumRank(msg.data)
        end
    end
    RMsgMgr.pushlist = {}
end

function RMsgMgr.ServerPush2()
    if table.nums(RMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(RMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = RMsgMgr.netlist[cmd]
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
    RMsgMgr.pushlist = {}
end

function RMsgMgr.WldPush(data)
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

function RMsgMgr.handleWldPush(cmd,msg)
    local data = {}
    data["cmd"] = cmd
    data["msg"] = msg
    table.insert(RMsgMgr.pushlist, data)
end

--国战状态(开始[包含正在进行]&结束)
function RMsgMgr.OnNationTaskState(state)
    WJtxtMgr.OnNationTaskState(state)
end

return RMsgMgr
