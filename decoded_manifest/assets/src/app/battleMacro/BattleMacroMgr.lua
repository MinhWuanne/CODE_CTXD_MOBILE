BattleMacroMgr = tableEx("BattleMacroMgr", BattleMacroMgr)

require "src.app.battle.BattleConstants"
require "src.app.battle.BattleHelper"
require "src.app.battle.BattleClasses"
require "src.app.battle.resManager.BattleEffectResLoader"
require "src.app.battle.display.BattleStage"
require "src.app.battle.utils.delayCall.DelayCallMgr"
require "src.app.battle.utils.funcChain.FuncChainMgr"

require "src.app.battleMacro.action.BMActFactory"
require "src.app.battleMacro.player.BMPlayerFactory"

require "src.app.battleMacro.specificBattle.cityBattle.CityBattleConfig"
require "src.app.battleMacro.specificBattle.cityBattle.CityBattleUI"

require "src.app.battleMacro.specificBattle.storyBattle.StoryBattleConfig"
require "src.app.battleMacro.specificBattle.storyBattle.StoryBattleUI"

function BattleMacroMgr.Init()
    BattleMacroMgr.ratio = 1

    BattleStage.Init()

    BattleMacroMgr.isIn = false
end

function BattleMacroMgr.Free()
    BattleStage.Free()
end

function BattleMacroMgr.Start(cityId, scriptFile)
    if true == BattleMacroMgr.isIn then return end

    BattleHelper.Trace("BattleMacroMgr Start")

    BattleMgrCur = BattleMacroMgr

    BattleMacroMgr.startArgs = Common.Pack(cityId, scriptFile)

    BattleMgrCur.eventDispatcher = (require "src.app.battle.utils.EventDispatcher").new()
    BattleMgrCur.eventDispatcher:Init(BattleMgrCur)

    if nil ~= cityId then
        BattleMacroMgr.battleType = BattleConstants.BattleMacroType.CityBattle

        BattleMacroMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/battle_macro_city.layout")
        BattleMgr.OverrideBattleConfig_(CityBattleConfig)

    elseif nil ~= scriptFile then
        BattleMacroMgr.battleType = BattleConstants.BattleMacroType.StoryBattle

        BattleMacroMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/battle_macro_story.layout")
        BattleMgr.OverrideBattleConfig_(StoryBattleConfig)
    end

    wolf.UnitUIMgr:GetInstance():ToTop(BattleMacroMgr.layout)

    BattleHelper.Start()
    BattleEffectResLoader.Start()

    BattleMacroMgr.wolfNodePool = BattleCls.CBattleWolfNodePool.new()
    BattleMacroMgr.wolfNodePool:InitPool(BattleConstants.NodeType.NODE, 400)
    BattleMacroMgr.wolfNodePool:InitPool(BattleConstants.NodeType.DRAGON_BONES, 20)
    BattleMacroMgr.wolfNodePool:InitPool(BattleConstants.NodeType.ACTION, 200)

    DelayCallMgr.Start()
    FuncChainMgr.Start()

    BattleTextNodePool.Start()
        BattleStage.Start(
            BattleMacroMgr.layout,
            {   fieldOfView = 30,
                pos = cc.vec3(1541, -1503, 1596),
                rotate = 0,
                scaleBase = 0.7,
                scaleByDistance = true,
                scaleRatio = 0.0001,
                heightRatio = 0.8,
                lookAt = cc.p(0, -100)
            }
    )

    BattleMacroMgr.SetBattleRatio(1)
    BattleMacroMgr.paused = false

    BattleMacroMgr.frame = 0

    if BattleConstants.BattleMacroType.CityBattle == BattleMacroMgr.battleType then
        CityBattleUI.Start(BattleMacroMgr.layout)
        BattleMacroMgr.ui = CityBattleUI

        if  BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
            ChatMgr.AddToView(BattleMacroMgr.layout, 2, ChatMode.ALL_STAR_GAME)
        else
            ChatMgr.AddToView(BattleMacroMgr.layout, 2, ChatMode.BATTLE)
        end

        UICloudMgr.PlayShow(BattleMacroMgr.layout)

        BattleMacroMgr.WatchCityBattle(cityId)
            
    elseif BattleConstants.BattleMacroType.StoryBattle == BattleMacroMgr.battleType then
        StoryBattleUI.Start(BattleMacroMgr.layout)
        BattleMacroMgr.ui = StoryBattleUI

        BattleMacroMgr.PlayScript(scriptFile)
    end

    AppUser.AddUpdate("BattleMacroMgr", BattleMacroMgr.Update)

    BattleMacroMgr.net = true

    BattleMacroMgr.isIn = true
end

function BattleMacroMgr.Over()
    if false == BattleMacroMgr.isIn then return end

    AppUser.RemoveUpdate("BattleMacroMgr")

    wolf.UnitUIMgr:GetInstance():RemoveUI(BattleMacroMgr.layout)
    BattleMacroMgr.layout = nil

    if nil ~= BattleMacroMgr.scheduler then
        BattleMacroMgr.scheduler:End()
        BattleMacroMgr.scheduler = nil
    end

    if nil ~= BattleMacroMgr.troopMgr then
        BattleMacroMgr.troopMgr:End()
        BattleMacroMgr.troopMgr = nil
    end

    if BattleConstants.BattleMacroType.CityBattle == BattleMacroMgr.battleType then
        CityBattleUI.End()
    
    elseif BattleConstants.BattleMacroType.StoryBattle == BattleMacroMgr.battleType then
        StoryBattleUI.End()
    end

    BattleMacroMgr.ui = nil

    BattleStage.End()
    BattleTextNodePool.End()

    FuncChainMgr.End()
    DelayCallMgr.End()
    
    BattleMacroMgr.eventDispatcher:Dispose()
    BattleMacroMgr.eventDispatcher = nil

    BattleMacroMgr.wolfNodePool:Dispose()
    BattleMacroMgr.wolfNodePool = nil

    BattleEffectResLoader.End()
    BattleHelper.End()

    BattleMacroMgr.startArgs = nil

    BattleMgrCur = {}

    BattleMacroMgr.battleType = nil

    if BattleConstants.BattleMacroType.CityBattle == BattleMacroMgr.battleType then
        MainUI.AddChatUI()
    end

    BattleHelper.Trace("BattleMacroMgr Over")

    BattleMacroMgr.isIn = false
end

function BattleMacroMgr.Update(delta)
    if BattleMacroMgr.paused then return end

    BattleMacroMgr.frame = BattleMacroMgr.frame + 1

    delta = delta * BattleMacroMgr.ratio
    
    DelayCallMgr.Update(delta)

    if nil ~= BattleMacroMgr.scheduler then
        BattleMacroMgr.scheduler:Update(delta)
    end

    if nil ~= BattleMacroMgr.troopMgr then
        BattleMacroMgr.troopMgr:Update(delta)
    end

    BattleStage.Update(delta)

    if BattleConstants.BattleMacroType.CityBattle == BattleMacroMgr.battleType then
        CityBattleUI.Update(delta)
    end
end

--------------------------------------------------------------

function BattleMacroMgr.Restart()
    local startArgs = table.copy(BattleMacroMgr.startArgs)

    BattleMacroMgr.Over()
    BattleMacroMgr.Start(Common.Unpack(startArgs))
end

function BattleMacroMgr.AppResume()
    if false == BattleMacroMgr.isIn then return end

    BattleMacroMgr.scheduler:FixPushMessage()
end

--------------------------------------------------------------

function BattleMacroMgr.Pause()
    BattleMacroMgr.paused = true
end

function BattleMacroMgr.Resume()
    BattleMacroMgr.paused = false
end

--------------------------------------------------------------

function BattleMacroMgr.GetTroopMgr()
    return BattleMacroMgr.troopMgr
end

function BattleMacroMgr.GetWolfNodePool()
    return BattleMacroMgr.wolfNodePool
end

function BattleMacroMgr.SetBattleRatio(ratio)
    if BattleMacroMgr.ratio ~= tatio then
        BattleMacroMgr.ratio = ratio

        BattleMacroMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_RATIO_CHANGED, BattleMacroMgr.ratio)
    end
end

function BattleMacroMgr.GetBattleRatio()
    return BattleMacroMgr.ratio
end

--------------------------------------------------------------

function BattleMacroMgr.WatchBattle(battleId)
    PageMgr.CloseStackMgr("BattleMacroMgr")
    PageMgr.EnterScene("BattleScene", Common.Pack(battleId, nil, nil, BattleConstants.BattleType.World))
end

-----------------------CITY_BATTLE---------------------------

function BattleMacroMgr.WatchCityBattle(cityId)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleMacroMgr.troopMgr = BattleCls.CCityBattleTroopMgr.new()
            BattleMacroMgr.troopMgr:Start(recv_data.data, cityId)

            BattleMacroMgr.scheduler = BattleCls.CCityBattleScheduler.new()
            BattleMacroMgr.scheduler:Start(recv_data.data, cityId)

            WHandMgr.EnterMacBtl(cityId)
        
        else
            PageMgr.CloseMgr()
        end
    end

    Network.Send_A("battle@watchWar", {["areaId"] = cityId}, Recv)
end

function BattleMacroMgr.StopWatchCityBattle()
    Network.Send_C("stopWatchBattle", {["battleId"] = BattleMacroMgr.scheduler.battleId})
end

function BattleMacroMgr.GetCityBattleQueue(side, pageNo)
    local function Recv(evt_data)
        if false == BattleMacroMgr.isIn then return end

        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleMacroMgr.scheduler:HandleBattleQueueData(side, pageNo, recv_data.data)

            BattleMacroMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_QUEUE_DATA_UPDATED, side, pageNo)
        end
    end

    local isAtt = true
    if BattleConstants.Side.DEF == side then
        isAtt = false
    end

    Network.Send_B("getBattleQueue", {["battleId"] = BattleMacroMgr.scheduler.battleId, ["isAtt"] = isAtt, ["pageNo"] = pageNo}, Recv)
end

function BattleMacroMgr.GetCityBattleAreaId()
    return BattleMacroMgr.scheduler.cityId
end

function BattleMacroMgr.RecvCityBattleSnapData(data)
    if not BattleMacroMgr.net or not BattleMacroMgr.isIn then return end
    if nil == BattleMacroMgr.scheduler then return end
    if not BattleMacroMgr.scheduler:CheckPushData(data) then return end

    BattleMacroMgr.scheduler:OnBattleStarted(data.snap)
end

function BattleMacroMgr.RecvCityBattleEndData(data)
    if not BattleMacroMgr.net or not BattleMacroMgr.isIn then return end
    if nil == BattleMacroMgr.scheduler then return end
    if not BattleMacroMgr.scheduler:CheckPushData(data) then return end

    BattleMacroMgr.scheduler:HandleBattleEndData(data)

    BattleHelper.Trace(data, "Original Data")
end

function BattleMacroMgr.RecvCityBattleActionsData(data)
    if not BattleMacroMgr.net or not BattleMacroMgr.isIn then return end
    if nil == BattleMacroMgr.scheduler then return end
    if not BattleMacroMgr.scheduler:CheckPushData(data) then return end

    BattleMacroMgr.scheduler:HandleBattleActionsData(data)

    BattleHelper.Trace(data, "Original Data")
end

function BattleMacroMgr.RecvCityBattleWaitCountData(data)
    if not BattleMacroMgr.net or not BattleMacroMgr.isIn then return end
    if nil == BattleMacroMgr.scheduler then return end
    if not BattleMacroMgr.scheduler:CheckPushData(data) then return end

    BattleMacroMgr.scheduler:HandleWaitCountData(data)
end

function BattleMacroMgr.RecvCityBattleOccupyCDData(data)
    if not BattleMacroMgr.net or not BattleMacroMgr.isIn then return end
    if nil == BattleMacroMgr.scheduler then return end
    if not BattleMacroMgr.scheduler:CheckPushData(data) then return end

    if "OCCUPY_CD" == data["actType"] then
        BattleMacroMgr.scheduler:HandleOccupyCDData(data)
    elseif "OCCUPY_CD_RM" == data["actType"] then
        BattleMacroMgr.scheduler:HandleOccupyCDRemoveData(data)
    end
end

function BattleMacroMgr.FixCityBattlePushMessage(battleId, pushIdx, onRecv)
    local function Recv(evt_data)
        if not BattleMacroMgr.isIn then return end
        if not BattleMacroMgr.net then return end

        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if nil ~= onRecv then onRecv(recv_data.data) end
        end
    end

    Network.Send_A("battle@battleMessageFix", {["battleId"] = battleId, ["maxId"] = pushIdx or 0, ["messageState"] = 2}, Recv)
end

function BattleMacroMgr.OnHeroStateChanged(heroStates)
    if BattleConstants.BattleMacroType.CityBattle == BattleMacroMgr.battleType and BattleMacroMgr.scheduler then
        BattleMacroMgr.scheduler:OnHeroStateChanged(heroStates)
    end
end

function BattleMacroMgr.OnArmyFriendTip(armyData, tipType)
    if BattleConstants.BattleMacroType.CityBattle == BattleMacroMgr.battleType and BattleMacroMgr.scheduler then
        BattleMacroMgr.scheduler:OnTroopFriendTip(armyData, tipType)
    end
end

function BattleMacroMgr.CanDuel()
    if BattleConstants.BattleMacroType.CityBattle == BattleMacroMgr.battleType and BattleMacroMgr.scheduler then
        if PlayerData.force == BattleMacroMgr.scheduler.cityForce then
            return BattleMacroMgr.scheduler.forceMap[BattleConstants.Side.ATT].num > 1
        else
            return BattleMacroMgr.scheduler.forceMap[BattleConstants.Side.DEF].num > 1 
        end
    else
        return false
    end
end

-----------------------STORY_BATTLE---------------------------

function BattleMacroMgr.PlayScript(scriptFile)
    BattleMacroMgr.troopMgr = BattleCls.CStoryBattleTroopMgr.new()
    BattleMacroMgr.troopMgr:Start(scriptFile)

    BattleMacroMgr.scheduler = BattleCls.CStoryBattleScheduler.new()
    BattleMacroMgr.scheduler:Start(scriptFile)

    BattleEffectResLoader.PreloadByEffectConfig(scriptFile)
end

function BattleMacroMgr.PlayStoryBattle()
    local function Recv(evt_data)
        if false == BattleMacroMgr.isIn then return end

        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            STeachMgr.CloseJump()
            PageMgr.CloseStackMgr("BattleMacroMgr")
            PageMgr.EnterScene("BattleScene", Common.Pack(nil, recv_data.data, nil, BattleConstants.BattleType.Story))
        end
    end

    Network.Send_A("story@fight", {}, Recv)
end