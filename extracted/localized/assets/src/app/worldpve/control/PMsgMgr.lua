--世界消息管理
PMsgMgr = PMsgMgr or {}
PMsgMgr.__name = "PMsgMgr"

PMsgMgr.netlist = {
    ["push@worldAreaState@camp"]                         = 1,                                        --世界城池发生变化
    ["push@worldToken@camp"]                             = 2,
    ["push@worldGuide@camp"]                             = 3,
    ["push@wantTask@camp"]                               = 4,
    ["push@worldAreaInOrOut@camp"]                       = 5,
    ["push@areaUnitNumChange@camp"]                      = 6,
    ["push@worldUnitState@camp"]                         = 7,
    ["push@worldUnitHpChange@camp"]                      = 8,
    ["push@nationTaskChange@camp"]                       = 9,
    ["push@nationTaskRequestChange@camp"]                = 10,
    ["push@edictTaskChange@camp"]                        = 11,
    ["push@nationTaskPlayerStoneChange"]                 = 12,
    ["push@nationTaskNationStoneChangecontent"]          = 13,
    ["push@nationTaskManCityChange@camp"]                = 14,
    ["push@nationTaskEnd@camp"]                          = 15,
    ["push@nationTask@camp"]                             = 16,
    ["push@world@camp"]                                  = 17,
    ["push@worldRoadTreasure"]                           = 18,
    ["push@areaEvent"]                                   = 19,
    ["push@worldUnitChange@camp"]                        = 20,
    ["push@unitDie@camp"]                                = 21,
    ["push@battleEvent@camp"]                            = 22,
    ["push@campTaskChange@camp"]                         = 23,
    ["push@worldAreaBattleEnd@camp"]                     = 24,
    ["push@nationToken@camp"]                            = 25,
    ["push@counsellorToken@camp"]                        = 26,
    ["push@league@camp"]                                 = 27,
    ["push@campNewId"]                                   = 28,
    ["push@campFog"]                                     = 29,
    ["push@campFogUpdate"]                               = 30,
}   

function PMsgMgr.Init() 
    PMsgMgr.pushlist = {}   
end

function PMsgMgr.Start()
    PMsgMgr.initover = false
    PMsgMgr.JoinWld()
end  

function PMsgMgr.Free() 
    PMsgMgr.pushlist = {}   
    PMsgMgr.initover = false
end

function PMsgMgr.Over()
    PMsgMgr.initover = false
end

--Join世界组
function PMsgMgr.JoinWld()
    Network.Send_A("campWorld@enterWorld",{worldId = PGroupMgr.GetPveId()}, function (eventData)
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            PFogMgr.InitFogList(recvData.data.fogList)
            -- GuideMgr.InitTaskList(recvData.data.guideTasks)
            PCityMgr.UpdateCityList(recvData.data.areaList)
            PArmyMgr.InitArmyList(recvData.data.unitList)
            PHandMgr.UpdateHandView()
            PEvtMgr.InitEventList(recvData.data.areaList)
            if PageMgr.IsInBtlMacro() == true then
                PHandMgr.EnterMacBtl(WCityMgr.GetInCity())
            end
            PViewMgr.RefreshMapView()
            PreWarMgr.ReqEnd()
            PMsgMgr.initover = true
        else
            print("XP:campWorld@enterWorld error:"..recvData.data.msg)
        end
    end)
    --
    GuideMgr.TaskListGet()
end  

--Leave世界组
function PMsgMgr.ExitWld()
    -- 服务器声明不需要调用
    -- Network.Send_A("campWorld@leaveWorld",{},function() end)
    -- print("@world:leaveWorldGroup")
end

--网络重连
function PMsgMgr.ReConnect()
    --1.引導 2.紅點
    if PageMgr.IsInPreWarScene() then
       PMsgMgr.Start()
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

--服务器推送
function PMsgMgr.ServerPush()
    if not PMsgMgr.initover then return end
    if table.nums(PMsgMgr.pushlist) == 0 then return end
    
    for var, data in pairs(PMsgMgr.pushlist) do
        local cmd,msg = data["cmd"],data["msg"]
        local idx = PMsgMgr.netlist[cmd]

        if idx == 1 then
            PCityMgr.UpdateCityState(msg)
        end
        if idx == 2 then
            --
        end
        if idx == 3 then
            --
        end
        if idx == 4 then
            WFuncMgr.PushTJL(msg["data"])
        end
        if idx == 5 then
            --
        end
        if idx == 6 then
            PCityMgr.UpdateCityArmyChange(msg)
        end
        if idx == 7 then
            PArmyMgr.UpdateArmysState(msg)
            PHandMgr.UpdateArmyState(msg.data)
        end
        if idx == 8 then
            PArmyMgr.UpdateArmyHP(msg["data"])
        end
        if idx == 9 then
           --
        end
        if idx == 10 then
            --
        end
        if idx == 11 then
            --
        end
        
        if idx == 12 then
            --
        end
        if idx == 13 then
           --
        end
        if idx == 14 then
            --
        end
        if idx == 15 then
            --
        end
        if idx == 16 then
            --
        end
        if idx == 17 then
            --
        end
        if idx == 18 then
            --
        end
        if idx == 19 then
            PEvtMgr.PushEvents(msg["data"])
        end
        if idx == 20 then
            if GroupMgr.IsInWar() == true then
                PArmyMgr.InitArmyList(msg.data.unitList)
                PHandMgr.UpdateHandView()
            end
        end
        if idx == 21 then
            --
        end
        if idx == 22 then
            --
        end
        if idx == 23 then
            --
        end
        if idx == 24 then
            PCityMgr.UpdateCityBattleEnd(msg)
        end
        if idx == 25 then
            --
        end
        if idx == 26 then
            --
        end
        if idx == 27 then
            --
        end
        if idx == 28 then
            GroupMgr.SetWarIdx(msg.data.campId)
        end
        if idx == 29 then
            PFogMgr.RecvFogPush(msg.data)
        end
        if idx == 30 then
            PFogMgr.RecvFogUpdatePush(msg.data)
        end
    end
    PMsgMgr.pushlist = {}
end

--消息列表
function PMsgMgr.handleWldPush(cmd,msg)
    local data = {}
    data["cmd"] = cmd
    data["msg"] = msg
    table.insert(PMsgMgr.pushlist, data)
end

return PMsgMgr
