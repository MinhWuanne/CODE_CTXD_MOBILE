--战斗开始和战斗结算的UI管理界面
BattleUIMgr = tableEx("BattleUIMgr",BattleUIMgr)

BattleUIMgr.BattleUIExitCode = 
{ 
    Cancle = 1, --取消挑战
    Success = 2, --挑战成功
    Failure = 3, --挑战失败
}

BattleUIMgr.battle_type = nil
BattleUIMgr.battle_array_data = nil
BattleUIMgr.battle_preview_data = nil
BattleUIMgr.battle_result_data = nil

function BattleUIMgr.Init()
end

function BattleUIMgr.Free()
end

function BattleUIMgr.Alloc()
    BattleUIMgr.ui_array_root = nil
    BattleUIMgr.ui_result_root = nil

    BattleUIMgr.arrayView = nil
    BattleUIMgr.resultView = nil

    BattleUIMgr.battle_array_data = nil
    BattleUIMgr.battle_preview_data = nil
    BattleUIMgr.battle_result_data = nil
end

local data = {     
     id  = 4,
     defScore  =0,
     attScore = 2,
     defWin  = 0,
     result = {
          isWin = true,
          terrain = 0,
          defender = {
               curHp = 0,
               fightPower = 335,
               maxHp = 2412,
               playerInfo = {
                    level = 18,
                    pic = "caiwenji",
                    force = 1,
                    name = "谈雨华",
               },
               troopFightPower = {445.48},
               generals = {
                   [1] = {
                            {
                                 level = 1,
                                 star = 3,
                                 playerId  =31,
                                 heroId =413,
                                 pic = "zhangliang",
                                 role = 2,
                                 location = 2,
                                 name  = "张梁",
                                 terrainType = 1,
                            },
                            {
                                 level = 1,
                                 star = 3,
                                 playerId  =31,
                                 heroId =413,
                                 pic = "zhangliang",
                                 role = 2,
                                 location = 2,
                                 name  = "张梁",
                                 terrainType = 1,
                            },
                        },
                    },
               },
          attacker = {
               curHp = 0,
               fightPower = 335,
               maxHp = 2412,
               playerInfo = {
                    level = 18,
                    pic = "caiwenji",
                    force = 1,
                    name = "谈雨华",
               },
               troopFightPower = {445.48},
               generals = {
                   [1] = {
                            {
                                 level = 1,
                                 star = 3,
                                 playerId  =31,
                                 heroId =413,
                                 pic = "zhangliang",
                                 role = 2,
                                 location = 2,
                                 name  = "张梁",
                                 terrainType = 1,
                            },
                            {
                                 level = 1,
                                 star = 3,
                                 playerId  =31,
                                 heroId =413,
                                 pic = "zhangliang",
                                 role = 2,
                                 location = 2,
                                 name  = "张梁",
                                 terrainType = 1,
                            },
                    },
                },
          },
     },
     attGlory = 60,
     defSectionResult = {
          [1] = {
               result = 1,
               champId = 5,
               section =1,
          },
          [2] = {
               result = 1,
               champId = 5,
               section =1,
          },
     },
     defPlayerId = 31,
     battleResult = 1,
     attGloryExt = 10,
     attWin = 2,
     defGlory = 30,
     type = 1,
     attSectionResult = {
          [1] = {
               result = 1,
               champId = 5,
               section = 1,
          },
          [2] = {
               result = 1,
               champId = 5,
               section = 1,
          },
     },
     attPlayerId = 23,
     defGloryExt = 10,
     battleType = 11,
}

function BattleUIMgr.Start(battleArrayData, battleResultData, previewBattleData)
    BattleUIMgr.Alloc()

    BattleUIMgr.battle_preview_data = previewBattleData

    --
    -- battleResultData = data

    if battleArrayData then
        BattleUIMgr.ChangeBattle(battleArrayData.battleType, battleArrayData)
    elseif battleResultData then
        BattleUIMgr.battle_result_data = battleResultData
        if battleResultData.battleType ~= nil then
            BattleUIMgr.battle_type = battleResultData.battleType
        end
        BattleUIMgr.ShowBattleResultView()
        -- 埋点
        if BattleConstants.BattleType.BoundlessDungeon == BattleUIMgr.battle_type then
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BoundlessBattleEnd, {ValueModify.GetValue(ValueModify.type.player_lv), ValueModify.GetValue(ValueModify.type.player_vip)})
        end
    end
end

function BattleUIMgr.Over()
    if BattleUIMgr.arrayView then
        BattleUIMgr.arrayView:Over()
    end
    if BattleUIMgr.resultView then
        BattleUIMgr.resultView:Over()
    end
    if BattleUIMgr.ui_array_root then
        BattleUIMgr.ui_array_root = nil
        BattleUIMgr.battle_preview_data = nil
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/battle_begin.layout")
    end
    if BattleUIMgr.ui_result_root then
        BattleUIMgr.ui_result_root = nil
        BattleUIMgr.battle_result_data = nil
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/battle_result.layout")
    end
    BattleUIMgr.Alloc()
end

function BattleUIMgr.ShowBattleArrayView()
    BattleUIMgr.ui_array_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/battle_begin.layout")
    UITitle.SetTitle("BattleUIMgr", "battle_begin.layout", 0, "", nil, nil, 3)

    wolf.UnitUIMgr:GetInstance():ShowUI(BattleUIMgr.ui_array_root)
    wolf.UnitUIMgr:GetInstance():ToTop(BattleUIMgr.ui_array_root)
    BattleUIMgr.arrayView = require("src.app.battleUIMgr.view.BattleArrayView").new(BattleUIMgr.ui_array_root)
    BattleUIMgr.arrayView:Start(BattleUIMgr.battle_type, BattleUIMgr.battle_array_data, BattleUIMgr.battle_preview_data)
    GuideMgr.CheckShow(true)
end
--显示战斗结果
function BattleUIMgr.ShowBattleResultView()
    --print( "BattleUIMgr.ShowBattleResultView()--------------------------------" )
    BattleUIMgr.ui_result_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/battle_result.layout")

    if nil ~= BattleUIMgr.battle_result_data then
        wolf.UnitUIMgr:GetInstance():ShowUI(BattleUIMgr.ui_result_root)
        wolf.UnitUIMgr:GetInstance():ToTop(BattleUIMgr.ui_result_root)
        BattleUIMgr.resultView = require("src.app.battleUIMgr.view.BattleResultView").new(BattleUIMgr.ui_result_root)
        BattleUIMgr.resultView:Start(BattleUIMgr.battle_type, BattleUIMgr.battle_result_data)
    end
end

function BattleUIMgr.BackPressCallback(exitCode, data)
    if BattleUIMgr.BattleUIExitCode.Cancle == exitCode then
        PageMgr.CloseMgr()
    else
        --返回对应的界面 传入一个状态参数 代表取消挑战
        if BattleConstants.BattleType.EmperorCity == BattleUIMgr.battle_type then
            EmperorCityMgr.battle_result = data
        elseif BattleConstants.BattleType.ThreeKindomBattle == BattleUIMgr.battle_type then
            ThreeKindomBattleMgr.enter_code = exitCode
        elseif BattleConstants.BattleType.Fog == BattleUIMgr.battle_type then        
        elseif BattleConstants.BattleType.Replica == BattleUIMgr.battle_type then        
        elseif BattleConstants.BattleType.EquipmentReplica == BattleUIMgr.battle_type then
        elseif BattleConstants.BattleType.BoundlessDungeonOther == BattleUIMgr.battle_type then
            if GuideMgr.IsFirstBQZBack() then
                BattleMgr.Quit(false)
                return 
            end
        elseif BattleConstants.BattleType.EmperorCityFastBattle == BattleUIMgr.battle_type or
            BattleConstants.BattleType.ColiseumFastBattle == BattleUIMgr.battle_type then
            PageMgr.CloseMgr()
            return
        elseif BattleConstants.BattleType.WorldDuel == BattleUIMgr.battle_type then
            BattleMgr.Quit(data.result.isWin)
            return
        end
        BattleMgr.Quit()
    end
end

--第一个参数是战斗类型 第二个参数是需要的参数，作为一个table表传递过来
function BattleUIMgr.ChangeBattle(battleType, battleArrayData)
    BattleUIMgr.battle_type = battleType
    BattleUIMgr.battle_array_data = battleArrayData
    
    BattleUIMgr.ShowBattleArrayView()
    -- BattleUIMgr.PreviewBattle(battleType, battleArrayData)
end

-- 战斗准备阵营预览
function BattleUIMgr.PreviewBattle(battleType, battleArrayData, callback)
    if BattleUIMgr.battle_preview_data then
        if callback then
            callback(BattleUIMgr.battle_preview_data)
        end
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                BattleUIMgr.battle_preview_data = recv_data.data
                -- BattleUIMgr.ShowBattleArrayView()
                if callback then
                    callback(BattleUIMgr.battle_preview_data)
                end
            else    
                PageMgr.CloseMgr()
            end 
        end
        --根据不同的战斗类型，发送不同的数据
        local net_msg = {}
        if BattleConstants.BattleType.EmperorCity == battleType then
            net_msg["rivalId"] = battleArrayData.rivalId
            net_msg["name"] = battleArrayData.name
            Network.Send_A("official@preview", net_msg, Recv)
        elseif BattleConstants.BattleType.ThreeKindomBattle == battleType then
            net_msg["forceId"] = battleArrayData.forceId
            net_msg["unitId"] = battleArrayData.unitId
            Network.Send_A("contend@preview", net_msg, Recv)
        elseif BattleConstants.BattleType.Replica == battleType 
            or BattleConstants.BattleType.BoundlessDungeonOther == battleType then
            net_msg["type"] = battleArrayData.type
            net_msg["section"] = battleArrayData.section
            net_msg["level"] = battleArrayData.level
            Network.Send_A("previewDungeons", net_msg, Recv)
        elseif BattleConstants.BattleType.EquipmentReplica == battleType then
            net_msg["id"] = battleArrayData.id
            Network.Send_A("tumulus@previewFight", net_msg, Recv)
        elseif BattleConstants.BattleType.Fog == battleType then
            net_msg["fogId"] = battleArrayData.fogId
            Network.Send_A("previewFog", net_msg, Recv)
        elseif BattleConstants.BattleType.Arena == battleType then
            net_msg = {}
            Network.Send_A("previewArenaBattle", net_msg, Recv)
        elseif BattleConstants.BattleType.CrossArena == battleType then
            net_msg = {}
            Network.Send_A("cross@previewArenaBattle", net_msg, Recv)
        end
    end
end

--调整出场顺序
function BattleUIMgr.BattleArray(arrayString)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then            
        else
        end
    end
    local net_msg = {}
    net_msg["formation"] = arrayString
    Network.Send_A("setPveFormation", net_msg, Recv)
end

-- 设置擂台奖励加成
function BattleUIMgr.SetArenaRewardBuff(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        else
        end
    end
    if BattleConstants.BattleType.Arena == BattleUIMgr.battle_type then
        Network.Send_A("setArenaRewardBuff", {}, Recv)
    else
        Network.Send_A("cross@setArenaRewardBuff", {}, Recv)
    end
end

-- 擂台准备
function BattleUIMgr.SetArenaBattleReady(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        else
        end
    end
    Network.Send_A("ready", {}, Recv)
end

-- 开战
function BattleUIMgr.StartBattle(battleType, battleArrayData)
    local function BattlePressRecv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            PageMgr.CloseStackMgr("BattleUIMgr")
            if BattleConstants.BattleType.Arena == battleType then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ArenaBattleEnter)
            end
            BattleMgr.SetPreloadData(recv_data.data)
            PageMgr.EnterScene("BattleScene", Common.Pack(nil, recv_data.data, nil, battleType))
        else
            PageMgr.CloseMgr()
        end
    end

    local net_msg = {}
    if BattleConstants.BattleType.EmperorCity == battleType then
        net_msg["rivalId"] = battleArrayData.rivalId
        net_msg["name"] = battleArrayData.name
        Network.Send_A("official@challenge", net_msg, BattlePressRecv)
    elseif BattleConstants.BattleType.ThreeKindomBattle == battleType then
        net_msg["forceId"] = battleArrayData.forceId
        net_msg["unitId"] = battleArrayData.unitId
        -- Network.Send_A("contend@attack", net_msg, BattlePressRecv)
        --
        PageMgr.CloseStackMgr("BattleUIMgr")
        PageMgr.EnterScene("BattleScene", Common.Pack(nil, nil, {"contend@attack", net_msg}, battleType))
    elseif BattleConstants.BattleType.Fog == battleType then
        net_msg["fogId"] = battleArrayData.fogId
        Network.Send_A("attackFog", net_msg, BattlePressRecv)
    elseif BattleConstants.BattleType.Replica == battleType then
        net_msg.type = battleArrayData.type
        net_msg.section = battleArrayData.section
        net_msg.level = battleArrayData.level
        ChapterMgr.last_data.state = "begain"
        ChapterMgr.SendChapterInfo(ChapterMgr.last_data,ChapterMgr.last_data.chapter_type)
        local seq = Network.Send_A("fightDungeons", net_msg, BattlePressRecv)
    elseif BattleConstants.BattleType.BoundlessDungeonOther == battleType then
        net_msg.type = battleArrayData.type
        net_msg.section = battleArrayData.section
        net_msg.level = battleArrayData.level
        local seq = Network.Send_A("fightDungeons", net_msg, BattlePressRecv)
    elseif BattleConstants.BattleType.EquipmentReplica == battleType then
        net_msg.id = battleArrayData.id
        local seq = Network.Send_A("tumulus@fight", net_msg, BattlePressRecv)
    elseif BattleConstants.BattleType.Arena == battleType then
        net_msg = {}
        local seq = Network.Send_A("enterFight", net_msg, BattlePressRecv)
    elseif BattleConstants.BattleType.CrossArena == battleType then
        net_msg = {}
        local seq = Network.Send_A("cross@enterFight", net_msg, BattlePressRecv)
    end
end

function BattleUIMgr.FormatResultData(battleResultData)
    local resultData = {}
    if PlayData.id == battleResultData.defPlayerId then
    elseif PlayData.id == battleResultData.attPlayerId then
    end
end



-------------------------------------
--talkingdata使用
local _result = nil

function BattleUIMgr.SetReslut( result )
    _result = result
end

function BattleUIMgr.GetReslut( )
    local result = _result
    BattleUIMgr.SetReslut(nil)
    return result
end

