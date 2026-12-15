ChapterMgr = tableEx("ChapterMgr",ChapterMgr)

require("src.app.chapter.ChapterConfig")

ChapterMgr.Constant = 
{
    ChapterType_Zhuxian = 1, -- 普通副本
    ChapterType_Elite 	= 2, -- 精英副本

    Section_NONE        = -1,
    Section_Default     = 0,

    Level_NONE          = -1,
    Level_Default       = 0,
}

ChapterMgr._Items_Gap_X_Small = 84
ChapterMgr._Items_Gap_X_Mopup = 140
ChapterMgr._Items_Gap_X_120 = 180
ChapterMgr._Items_Gap_X_Chest = 140

ChapterMgr.DelayTime = 0.1

function ChapterMgr.Alloc()
    ChapterMgr.rootNode = nil
    ChapterMgr.ui_chapter = nil
    ChapterMgr.ui_zhuxian = nil
    ChapterMgr.ui_elite = nil
    ChapterMgr.ui_saodang = nil
    ChapterMgr.stage_root  = nil

    ChapterMgr.chapterView = nil

    ChapterMgr.ChapterSectionCtrl = nil
    ChapterMgr.ChapterLevelCtrl = nil
end

function ChapterMgr.Init()
end

function ChapterMgr.Free()
    ChapterMgr.last_data = nil
end

function ChapterMgr.Start(chapter_type, section, level)
    ChapterMgr.Alloc()

    --TD使用
    if ChapterMgr.last_data then
        local reslut = BattleUIMgr.GetReslut()

        if reslut then
            ChapterMgr.last_data.reslut = reslut
            ChapterMgr.last_data.state = "other"
            ChapterMgr.SendChapterInfo(ChapterMgr.last_data,chapter_type)
        end
    end

    ChapterMgr.rootNode = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/chapter.layout", true)
    wolf.UnitUIMgr:GetInstance():ShowUI(ChapterMgr.rootNode)

    ChapterMgr.ui_chapter = wolf.UnitUIMgr:GetUINode(ChapterMgr.rootNode, "layout_chapter/root")
    -- ChapterMgr.ui_zhuxian = wolf.UnitUIMgr:GetUINode(ChapterMgr.rootNode, "layout_zhuxian/root")
    -- ChapterMgr.ui_elite = wolf.UnitUIMgr:GetUINode(ChapterMgr.rootNode, "layout_elite/root")
    -- ChapterMgr.ui_saodang = wolf.UnitUIMgr:GetUINode(ChapterMgr.rootNode, "layout_saodang/root")
    ChapterMgr.ui_chapter:Hide()
    -- ChapterMgr.ui_zhuxian:Hide()
    -- ChapterMgr.ui_elite:Hide()
    -- ChapterMgr.ui_saodang:Hide()
    ChapterMgr.stage_root  = wolf.UnitUIMgr:GetUINode(ChapterMgr.rootNode, "rootview/root")
    -- ChapterMgr.stage_pic   = wolf.UnitUIMgr:GetUINode(ChapterMgr.rootNode, "pic")
    ChapterMgr.stage_root:Hide()
    -- ChapterMgr.stage_pic:Hide()

    ChapterMgr.ChapterSectionCtrl = require("src.app.chapter.ctrl.ChapterSectionCtrl").new()
    ChapterMgr.ChapterSectionCtrl:Start()
    ChapterMgr.ChapterLevelCtrl = require("src.app.chapter.ctrl.ChapterLevelCtrl").new()
    ChapterMgr.ChapterLevelCtrl:Start()
    
    ChapterMgr.ShowChapterView(chapter_type, section, level)
    TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueInNzsg)
end

function ChapterMgr.Over()
    if ChapterMgr.ChapterSectionCtrl then
        ChapterMgr.ChapterSectionCtrl:Over()
        ChapterMgr.ChapterLevelCtrl:Over()
    end
    if ChapterMgr.chapterView then
        ChapterMgr.chapterView:Over()
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/chapter.layout")
    ChapterMgr.Alloc()
end

function ChapterMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/chapter.layout")
    ChapterMgr.Alloc()
end

function ChapterMgr.ShowChapterView(chapter_type, section, level)
    ChapterMgr.chapterView = (require "src.app.chapter.view.NChapterView").new(ChapterMgr.ui_chapter)
    ChapterMgr.chapterView:Start(chapter_type, section, level)
    ChapterMgr.SetChapterTitle(chapter_type)
end

function ChapterMgr.SetChapterTitle(chapter_type)
    if chapter_type == ChapterMgr.Constant.ChapterType_Elite then
        UITitle.SetTitle("ChapterMgr", "chapter.layout", 1, "title_jingyingguanqia")
    else
        UITitle.SetTitle("ChapterMgr", "chapter.layout", 1, "title_zhuxianguanqia")
    end
end

function ChapterMgr.ShowStageInfoView(chapter_type, section, level, callback)
    PageMgr.OpenView("src.app.chapter.view.ChapterStageInfoView", Common.Pack(chapter_type, section, level))
end

function ChapterMgr.ShowLevelView(chapter_type, section, level, callback)
    if chapter_type == ChapterMgr.Constant.ChapterType_Zhuxian then
        PageMgr.OpenView("src.app.chapter.view.ChapterZhuxianView", Common.Pack(chapter_type, section, level), Common.Pack(ChapterMgr.ui_zhuxian))
    elseif chapter_type == ChapterMgr.Constant.ChapterType_Elite then
        PageMgr.OpenView("src.app.chapter.view.ChapterEliteView", Common.Pack(chapter_type, section, level, callback), Common.Pack(ChapterMgr.ui_elite))
    end
end

function ChapterMgr.ShowMopupView(type, section, level, times, callback)
    PageMgr.OpenView("src.app.chapter.view.ChapterMopupView", Common.Pack(type, section, level, times, callback), Common.Pack(ChapterMgr.ui_saodang))
end


----------------------------------------------------------------

function ChapterMgr.FightLevel(type, section, level, levelName)
    --进入战斗准备页面
    local battleArrayData = {}
    battleArrayData.battleType = BattleConstants.BattleType.Replica
    battleArrayData.type = type
    battleArrayData.section = section
    battleArrayData.level = level
    battleArrayData.levelName = levelName

    PageMgr.OpenMgr("BattleUIMgr", Common.Pack(battleArrayData, nil))
end

function ChapterMgr.GetChest(chapter_type, section, levelData, rewardList, callback)
    local str = string.format(wolf.TranslateMgr:GetInstance():GetText("chapter_chest_pass_get"), levelData.name)
    if levelData.hasPass then
        if levelData.hasGetChest then
            PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.received, "mission_reward_chest", str, DialogSign.none))
        else
            local function GetChest()
                local function Recv(evt_data)
                    local recv_data = Network.RecvEvt(evt_data)
                    if UserDefine.MsgRecvOK == recv_data.state then
                        Utils.ShowRewards(recv_data.data.rewardList)
                        ChapterMgr.ChapterSectionCtrl:SetStageChestGet(chapter_type, section, levelData.level)
                        if callback then
                            callback()
                        end
                    end
                end
                Network.Send_A("getDungeonsChest", {type = chapter_type, section = section, level = levelData.level}, Recv)
            end
            GetChest()
            -- PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.available, "mission_reward_chest", str, DialogSign.none, GetChest))
        end
    else
        PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.unavailable, "mission_reward_chest", str, DialogSign.none))
    end
end

function ChapterMgr.MopUpLevel(type, section, level, times, callback)
    local function OnRecvMopUpLevel(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- 扫荡结果列表
            ChapterMgr.vitality = ChapterMgr.vitality - recv_data.data.succTimes
            if ChapterMgr.vitality < 0 then
                ChapterMgr.vitality = 0
            end
            if recv_data.data.succTimes == 0 then
                MessageBox.ShowMsg(recv_data.data.failReason)
            else
                if callback then
                    callback(recv_data.data, type, section, level)
                end
            end
        end
    end
    local net_msg = {}
    net_msg.type = type
    net_msg.section = section
    net_msg.level = level
    net_msg.times = times
    Network.Send_A("mopUpDungeons", net_msg, OnRecvMopUpLevel)
end

function ChapterMgr.GetPlayerVitalityInfo(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                ChapterMgr.vitality = recv_data.data.vitality
                callback(recv_data.data.vitality)
            end
        end
    end
    Network.Send_A("getPlayerVitalityInfo", {}, Recv)
end

function ChapterMgr.BuyVitalityCostInfo(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local buyTimes = recv_data.data.buyTimes
            local maxBuyTimes = recv_data.data.maxBuyTimes
            local msg_data = Common.DialogBox_Str(
                "chapter_buy_token_confirm", 
                Common.DialogBox_pic(12, recv_data.data.cost), 
                Common.DialogBox_num(recv_data.data.gain))
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("chapter_buy_token", msg_data, nil, nil, function()
                    ChapterMgr.BuyVitality(callback, recv_data.data.gain)
                    return DialogBox.BTN_NOT_CLOSE
                end))
        end
    end
    Network.Send_A("getBuyVitalityCost", {}, Recv)
end

function ChapterMgr.BuyVitality(callback, num)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            ChapterMgr.vitality = ChapterMgr.vitality + num
            if callback then
                MessageInfo.ShowMsgError("store_buy_suc_tip")
                callback(ChapterMgr.vitality)
            end
        end
    end
    Network.Send_A("buyVitality", {}, Recv)
end

function ChapterMgr.ShowResetView(type, section, level, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- 获得清除次数的花费
            local cost = recv_data.data.cost
            local cost_times = recv_data.data.buyTimes
            local limit_times = recv_data.data.maxBuyTimes
            local next_times = recv_data.data.nextVipMaxBuyTimes or 0
            if limit_times > cost_times then
                local msg_data = Common.DialogBox_Str(
                    "chapter_reset_stage_cost", 
                    Common.DialogBox_pic(12, cost))
                local str = Common.DialogBox_Str2(string.format(Utils.GetString("chapter_reset_continue"), cost_times))
                PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                    Common.Pack("chapter_reset_stage_title", msg_data, str, nil, function()
                        if cost > ValueModify.GetValue(ValueModify.type.diamond) then                          
                            local msg_data = Common.DialogBox_Str("sacrifice_tip_charge")
                            Utils.Delay(function() PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                                Common.Pack("message_box_title", msg_data, nil, nil, function()
                                    Utils.Delay(function()
                                        PageMgr.GetCurPage():ReturnUserNode()
                                        PageMgr.CloseStackViews()
                                        -- PageMgr.OpenMgr("ChargeMgr", Common.Pack(ChargeMgr.types.Charge))
                                    end, 0.25)
                                end))
                            end, 0.25)
                        else
                            ChapterMgr.ClearTimesLevel(type, section, level, callback)
                        end
                    end))          
            else
                local vip_lv = ValueModify.GetValue(ValueModify.type.player_vip)
                local str = string.format(Utils.GetString("chapter_tip_vip_1"), vip_lv, limit_times)
                local html_str = Utils.GenerateHtmlStr({str, "new_common_24"})
                local msg_data = Common.DialogBox_Str(html_str)
                local str2 = Common.DialogBox_Str2(string.format(Utils.GetString("chapter_tip_vip_2"), vip_lv+1, next_times))
                PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                    Common.Pack("message_box_title", msg_data, str2, "sacrifice_show_vip", function()
                        Utils.Delay(function()
                            PageMgr.GetCurPage():ReturnUserNode()
                            PageMgr.CloseView()
                            -- PageMgr.OpenMgr("ChargeMgr", Common.Pack(ChargeMgr.types.Vip))
                        end, 0.25)
                    end))
            end
        end
    end
    Network.Send_A("getClearFightTimesCost", {type = type, section = section, level = level}, Recv)
end

function ChapterMgr.ClearTimesLevel(type, section, level, callback)
    local function OnRecvClearTimesLevel(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        end
    end
    local net_msg = {}
    net_msg.type = type
    net_msg.section = section
    net_msg.level = level
    Network.Send_A("clearFightTimes", net_msg, OnRecvClearTimesLevel)
end

--获取主线副本挑战的按钮
function ChapterMgr.GetChallengeBtn()
    return PageMgr.GetCurPage():GetConfirmBtn()
end

function ChapterMgr.GetStage1()
    return ChapterMgr.chapterView:GetChapterStageNode(1)
end

function ChapterMgr.GetEliteBtn()
    return PageMgr.GetCurPage():GetFightBtn()
end

--talkingdata统计事件
--[[
+level [2]
+star [0]
+catelog [1]
+dialogue [来者何人？]
+hasChest [false]
+pic [yanliang]
+hasPass [false]
+firstShow [false]
+chestRewardList
+name [逃出洛阳]
+hasGetChest [false] 
]]
local function TransformTaskInfo( info,type )
    local data = TrackerMgr.GetTaskTemplateData()

    if info.state == "begain" then
        data.state = TrackerMgr.TrackerMissionState.Begin

        if info.firstShow then
            data.des = wolf.TranslateMgr:GetInstance():GetText("Frist")
        end

    elseif info.reslut == "win" then
        data.state = TrackerMgr.TrackerMissionState.Success
    else
        data.state = TrackerMgr.TrackerMissionState.Failure
        data.reason = wolf.TranslateMgr:GetInstance():GetText("TD_Beated")
    end

    if type == ChapterMgr.Constant.ChapterType_Zhuxian then
        data.des = wolf.TranslateMgr:GetInstance():GetText("main_replica")..data.des.." :"
    else
        data.des = wolf.TranslateMgr:GetInstance():GetText("elite_replica")..data.des.." :"
    end

    data.id = info.level
    data.name = info.name

    return data
end
function ChapterMgr.SendChapterInfo( info,type )
    local task_info = TransformTaskInfo(info,type)
    TrackerMgr.RecordingTask( task_info )
end

