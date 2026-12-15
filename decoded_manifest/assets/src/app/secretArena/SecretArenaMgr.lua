SecretArenaMgr = tableEx("SecretArenaMgr", SecretArenaMgr)

function SecretArenaMgr.Init()
    SecretArenaMgr.myRank = -1
    SecretArenaMgr.HASRED = true
    AppUser.AddPush("push@coliseumOpen", "SecretArenaMgr", function(pushInfo) SecretArenaMgr.PushFunc(pushInfo) end)
end

function SecretArenaMgr.Free()
    SecretArenaMgr.myRank = -1
    SecretArenaMgr.HASRED = true
    AppUser.RemovePush("push@coliseumOpen", "SecretArenaMgr")
end

function SecretArenaMgr.Alloc()
	SecretArenaMgr.layout 	= nil
	SecretArenaMgr.ui_root 	= nil
	SecretArenaMgr.ui_title = nil
	SecretArenaMgr.ui_battle= nil
	SecretArenaMgr.ui_king  = nil
	SecretArenaMgr.ui_rank 	= nil
    SecretArenaMgr.ui_times = nil
    SecretArenaMgr.view = nil
    --
    SecretArenaMgr.secretArenaCtrl = nil
    SecretArenaMgr.secretArenaRankCtrl = nil
    --
    SecretArenaMgr.quick_play_battleId = nil -- 快速战斗战斗id
    SecretArenaMgr.FIGHT_TYPE = {COMMON = 0, QUICK = 1}
end

function SecretArenaMgr.Start()
    SecretArenaMgr.Alloc()
    --
    SecretArenaMgr.layout 	= wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/secretArena.layout")
    SecretArenaMgr.ui_root 	= wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout/root")
    SecretArenaMgr.ui_title = wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout_title/root")
    SecretArenaMgr.ui_battle= wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout_battle/root")
    SecretArenaMgr.ui_king  = wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout_king/root")
    SecretArenaMgr.ui_rank 	= wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout_rank/root")
    SecretArenaMgr.ui_times = wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout_buy_time/root")
    SecretArenaMgr.ui_hero  = wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout_hero/root")
    --
    SecretArenaMgr.secretArenaCtrl = require("src.app.secretArena.ctrl.SecretArenaCtrl").new()
    SecretArenaMgr.secretArenaCtrl:Start()
    SecretArenaMgr.secretArenaRankCtrl = require("src.app.secretArena.ctrl.SecretArenaRankCtrl").new()
    SecretArenaMgr.secretArenaRankCtrl:Start()
    --
    SecretArenaMgr.ShowSecretArenaView()
    --
    PageMgr.SetTitleMode(4)
end

function SecretArenaMgr.Over()
    SecretArenaMgr.secretArenaCtrl:Over()
    SecretArenaMgr.secretArenaRankCtrl:Over()
    SecretArenaMgr.view:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/secretArena.layout")
    SecretArenaMgr.Alloc()
end

function SecretArenaMgr.OverUI()
    SecretArenaMgr.secretArenaCtrl:Over()
    SecretArenaMgr.secretArenaRankCtrl:Over()
    SecretArenaMgr.view:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/secretArena.layout")
    SecretArenaMgr.Alloc()
end

function SecretArenaMgr.ShowSecretArenaView()
    SecretArenaMgr.view = require("src.app.secretArena.view.SecretArenaView").new(SecretArenaMgr.ui_root)
    SecretArenaMgr.view:Start()
    --
    UITitle.SetTitle("SecretArenaMgr", "secretArena.layout", 0, "emperor_bat_challenge", nil, nil, 4)
end

function SecretArenaMgr.ShowBattleView(defUid, defRank, isKing)
    PageMgr.OpenView("src.app.secretArena.view.SecretArenaBattleView", Common.Pack(defUid, defRank, isKing), Common.Pack(SecretArenaMgr.ui_battle))
    UITitle.SetTitle("SecretArenaMgr", "secretArena.layout", 0, "emperor_bat_challenge", nil, nil, TitleType.sp)
    UITitle.SetTitleUIBack(function()
        PageMgr.CloseStackViews("SecretArenaBattleView")
        UITitle.SetTitle("SecretArenaMgr", "secretArena.layout", 0, "emperor_bat_challenge", nil, nil, 4)
        -- if isKing then
        --     PageMgr.OpenView("src.app.secretArena.view.SecretArenaChallengeKing", Common.Pack(nil), Common.Pack(SecretArenaMgr.ui_king))
        -- else
        --     UITitle.SetTitle("SecretArenaMgr", "secretArena.layout", 0, "emperor_bat_challenge", nil, nil, 4)
        -- end
    end)
end

function SecretArenaMgr.ShowWaiting()
    wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout_waiting/waiting"):Show()
end

function SecretArenaMgr.HideWaiting()
    wolf.UnitUIMgr:GetUINode(SecretArenaMgr.layout, "layout_waiting/waiting"):Hide()
end

------------------------------------------------------------------

function SecretArenaMgr.QuickBattleResult(args)
    local battleResult = args.battleRoundList[#args.battleRoundList]
    if "SecretArenaMgr" == PageMgr.GetCurMgrName() and  battleResult.battleId == SecretArenaMgr.quick_play_battleId and battleResult.type == 1 then
        SecretArenaMgr.HideWaiting()
        SecretArenaMgr.battle_result = battleResult
        -- 刷新次数
        -- SecretArenaMgr.secretArenaCtrl:AddChallengeTimes(-1)
        -- if SecretArenaMgr.view then
        --     SecretArenaMgr.view:UpdateChallengeTimes()
        --     SecretArenaMgr.view:RefreshHeros()
        -- end

        PageMgr.OpenMgr("BattleUIMgr", Common.Pack(nil, battleResult))
    end
end

------------------------------------------------------------------

function SecretArenaMgr.RefreshColisem(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local info = SecretArenaMgr.secretArenaCtrl:RefreshHerosList(recv_data.data)
            if callback then
                callback(info)
            end
        end
    end
    Network.Send_A("refreshColisem", {}, Recv)
end

function SecretArenaMgr.AddChallengeTimes(times, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            SecretArenaMgr.secretArenaCtrl:AddChallengeTimes(times)
            MessageInfo.ShowMsgNormal("emperor_buy_times_success")
            if SecretArenaMgr.view then
                SecretArenaMgr.view:UpdateChallengeTimes()
            end
        end
    end
    Network.Send_A("coliseum@buyTimes", {times = times}, Recv)
end

function SecretArenaMgr.GetFormationInfo(defUid, defRank, isKing, callback)
    local function RecvA(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local armyHeros = recv_data.data
            local function RecvB(evt_data)
                local recv_data = Network.RecvEvt(evt_data)
                if UserDefine.MsgRecvOK == recv_data.state then
                    local previewData = recv_data.data
                    if callback ~= nil then callback(armyHeros, previewData) end
                else
                    PageMgr.CloseStackViews("SecretArenaBattleView")
                    UITitle.SetTitle("SecretArenaMgr", "secretArena.layout", 0, "emperor_bat_challenge", nil, nil, 4)
                end
            end
            if isKing then
                Network.Send_A("coliseum@fightKingPreview", {}, RecvB)
            else
                Network.Send_A("coliseum@fightPreview", {defUid = defUid, defRank = defRank}, RecvB)
            end
        else
            PageMgr.CloseStackViews("SecretArenaBattleView")
            UITitle.SetTitle("SecretArenaMgr", "secretArena.layout", 0, "emperor_bat_challenge", nil, nil, 4)
        end
    end
    Network.Send_A("getColiseumBattleHeros", {}, RecvA) 
end

-- 设置玩家的阵容
function SecretArenaMgr.SendSetBattleInfo(heros, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            if callback ~= nil then callback() end
        end
    end
    Network.Send_A("setColiseumFormation", {formation = heros}, Recv)
end

function SecretArenaMgr.StartBattle(defUid, defRank, quickFight, isKing, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- 记录快速战斗的id
            if SecretArenaMgr.FIGHT_TYPE.QUICK == quickFight then
                -- 等待战斗结束的消息 防止用户进一步操作
                SecretArenaMgr.ShowWaiting()
                -- 特殊处理快速战斗
                SecretArenaMgr.quick_play_battleId = recv_data.data.battleSnap.battleId
                BattleUIMgr.battle_type = BattleConstants.BattleType.ColiseumFastBattle
            else
                BattleMgr.SetPreloadData(recv_data.data)
                --
                PageMgr.CloseView()
                --
                PageMgr.EnterScene("BattleScene", Common.Pack(nil, recv_data.data, nil, BattleConstants.BattleType.ColiseumBattle))
            end
        end
    end
    if isKing then
        Network.Send_A("coliseum@fightKing", {}, Recv)
    else
        Network.Send_A("coliseum@fight", {defUid = defUid, defRank = defRank, quickFight = quickFight}, Recv)
    end
end


function SecretArenaMgr.GetRewards(rewardId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            Utils.ShowRewards(recv_data.data.rewards)
            if callback then
                callback()
            end
        else
        end
    end
    Network.Send_A("coliseum@getRankReward", {rewardId = rewardId}, Recv) 
end

function SecretArenaMgr.GetKingRecords(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback(recv_data.data)
            end
        else
        end
    end
    Network.Send_A("coliseum@getKingRecords", {}, Recv) 
end

---------------------------------------------

function SecretArenaMgr.PushFunc(pushInfo)
    SecretArenaMgr.SetSecretArenaIcon(true)
end

function SecretArenaMgr.SetSecretArenaIcon(isOpen)
    if isOpen then
        MainUI.AddActivetyQue(3069)
    else
        MainUI.RemoveActivety(3069)
    end
end