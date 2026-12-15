BoundlessDungeonMgr = tableEx("BoundlessDungeonMgr", BoundlessDungeonMgr)

BoundlessDungeonViewType = 
{
    View_Chapter  = 1,
    View_Level    = 2,
    View_Info     = 3,
    View_Battle   = 4,
    View_Other    = 5,
}

function BoundlessDungeonMgr.Init()
    BoundlessDungeonMgr.ViewType    = BoundlessDungeonViewType.View_Chapter
    BoundlessDungeonMgr.CurChapter  = nil
    BoundlessDungeonMgr.CurLevel    = 1
    BoundlessDungeonMgr.CurLimit    = ""  --通关条件

    BoundlessDungeonMgr.DataChapter = nil --全部的章节信息
    BoundlessDungeonMgr.DataLevel   = nil --章节的关卡信息
    BoundlessDungeonMgr.DataInfo    = nil --关卡详细信息
    BoundlessDungeonMgr.DataBattle  = nil --对阵信息
    BoundlessDungeonMgr.DataArmy    = nil --阵容信息
end

function BoundlessDungeonMgr.Free()
    BoundlessDungeonMgr.ViewType    = nil
    BoundlessDungeonMgr.CurChapter  = nil
    BoundlessDungeonMgr.CurLevel    = nil
    BoundlessDungeonMgr.CurLimit    = nil

    BoundlessDungeonMgr.DataChapter = nil
    BoundlessDungeonMgr.DataLevel   = nil
    BoundlessDungeonMgr.DataInfo    = nil
    BoundlessDungeonMgr.DataBattle  = nil
    BoundlessDungeonMgr.DataArmy    = nil
end

function BoundlessDungeonMgr.Start()
    BoundlessDungeonMgr.ui_layout    = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/boundless_dungeon.layout", true)
    BoundlessDungeonMgr.rank_root    = wolf.UnitUIMgr:GetUINode(BoundlessDungeonMgr.ui_layout, "Layout_rank/root")

    BoundlessDungeonMgr.DataChapter = nil
    BoundlessDungeonMgr.DataLevel   = nil
    BoundlessDungeonMgr.DataInfo    = nil
    BoundlessDungeonMgr.DataBattle  = nil
    BoundlessDungeonMgr.DataArmy    = nil

    BoundlessDungeonMgr.ShowView(BoundlessDungeonMgr.ViewType, nil, nil, true)
end

function BoundlessDungeonMgr.Over()
    PageMgr.CloseMgrViews("BoundlessDungeonMgr")

    if BoundlessDungeonMgr.ViewType ~= BoundlessDungeonViewType.View_Chapter then
        BoundlessDungeonMgr.ViewType= BoundlessDungeonViewType.View_Level
    end

    BoundlessDungeonMgr.ui_layout   = nil

    BoundlessDungeonMgr.DataChapter = nil
    BoundlessDungeonMgr.DataLevel   = nil
    BoundlessDungeonMgr.DataInfo    = nil
    BoundlessDungeonMgr.DataBattle  = nil
    BoundlessDungeonMgr.DataArmy    = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/boundless_dungeon.layout")
end

function BoundlessDungeonMgr.OverUI()
    BoundlessDungeonMgr.ViewType    = BoundlessDungeonViewType.View_Chapter
    BoundlessDungeonMgr.CurChapter  = nil
    BoundlessDungeonMgr.CurLevel    = 1
    BoundlessDungeonMgr.CurLimit    = ""  --通关条件

    BoundlessDungeonMgr.ui_layout   = nil

    BoundlessDungeonMgr.DataChapter = nil
    BoundlessDungeonMgr.DataLevel   = nil
    BoundlessDungeonMgr.DataInfo    = nil
    BoundlessDungeonMgr.DataBattle  = nil
    BoundlessDungeonMgr.DataArmy    = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/boundless_dungeon.layout")
end

function BoundlessDungeonMgr.ShowView(view_type, chapter, level, is_init)
    if chapter == nil then
        chapter = BoundlessDungeonMgr.CurChapter
    else
        BoundlessDungeonMgr.CurChapter = chapter
    end
    if level == nil then
        level = BoundlessDungeonMgr.CurLevel
    else
        BoundlessDungeonMgr.CurLevel = level
    end
    if is_init ~= nil and is_init == true then
        -- do nothing.
    else
        PageMgr.CloseView()
    end
    BoundlessDungeonMgr.ViewType = view_type
    --
    print("--->BoundlessDungeonMgr.ShowView(" .. tostring(view_type).. "," .. tostring(chapter) .. "," .. tostring(level) .. "," .. tostring(is_init) .. ")")

    if     view_type == BoundlessDungeonViewType.View_Chapter then
        UITitle.SetTitle("BoundlessDungeonMgr", "boundless_dungeon.layout", 0, "title_zhuxianguanqia")
        PageMgr.OpenView("src.app.boundlessDungeon.view.BoundlessDungeonChapter", Common.Pack(chapter), Common.Pack(nil), true)
    elseif view_type == BoundlessDungeonViewType.View_Level then
        UITitle.SetTitle("BoundlessDungeonMgr", "boundless_dungeon.layout", 0, "title_zhuxianguanqia")
        PageMgr.OpenView("src.app.boundlessDungeon.view.BoundlessDungeonLevel", Common.Pack(chapter), Common.Pack(nil), true)
    elseif view_type == BoundlessDungeonViewType.View_Info then
        UITitle.SetTitle("BoundlessDungeonMgr", "boundless_dungeon.layout", 0, BoundlessDungeonMgr.DataLevel.levelList[level].intro, nil, nil, 2)
        PageMgr.OpenView("src.app.boundlessDungeon.view.BoundlessDungeonInfo", Common.Pack(chapter, level), Common.Pack(nil), true)
    elseif view_type == BoundlessDungeonViewType.View_Battle then
        UITitle.SetTitle("BoundlessDungeonMgr", "boundless_dungeon.layout", 0, BoundlessDungeonMgr.DataLevel.levelList[level].intro, nil, nil, 2)
        PageMgr.OpenView("src.app.boundlessDungeon.view.BoundlessDungeonBattle", Common.Pack(chapter, level), Common.Pack(nil), true)
    elseif view_type == BoundlessDungeonViewType.View_Other then
        UITitle.SetTitle("BoundlessDungeonMgr", "boundless_dungeon.layout", 0, BoundlessDungeonMgr.DataLevel.specialLevelInfo.name, nil, nil, 2)
        PageMgr.OpenView("src.app.boundlessDungeon.view.BoundlessDungeonInfo", Common.Pack(chapter, level, BoundlessDungeonMgr.DataLevel.specialLevelInfo), Common.Pack(nil), true)
    end
end

--///////////////////////////////////////////////////////////////////协议/////////////////////////////////////////////////////////////////////////////--
-- 获取章节信息
function BoundlessDungeonMgr.SendGetChapter(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BoundlessDungeonMgr.DataChapter = recv_data.data
            table.sort(BoundlessDungeonMgr.DataChapter.sectionList, function(a, b)
                return a.section < b.section
            end)
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    Network.Send_A("sectionInfos", net_msg, Recv)
end

-- 获取关卡信息
function BoundlessDungeonMgr.SendGetLevel(chapter, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BoundlessDungeonMgr.DataLevel = recv_data.data
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    Network.Send_A("sectionInfo", net_msg, Recv)
end

-- 获取关卡详细信息
function BoundlessDungeonMgr.SendGetInfo(chapter, level, callback)
    local dataList = BoundlessDungeonMgr.DataLevel.levelList
    for idx = 1, #dataList do
        if dataList[idx].level == level then
            BoundlessDungeonMgr.DataInfo = dataList[idx]
            --
            if callback ~= nil then callback() end
            break
        end
    end
end

-- 获取队伍信息
function BoundlessDungeonMgr.SendGetBattleInfo(chapter, level, callback)
    local getDataA = false
    local getDataB = false

    local function RecvA(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            getDataA = true
            BoundlessDungeonMgr.DataBattle = recv_data.data
            --
            if getDataA and getDataB then
                if callback ~= nil then callback() end
            end
        end
    end
    local function RecvB(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            getDataB = true
            BoundlessDungeonMgr.DataArmy = recv_data.data
            --
            if getDataA and getDataB then
                if callback ~= nil then callback() end
            end
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    net_msg["level"]   = level
    Network.Send_A("preFightEndless", net_msg, RecvA)
    Network.Send_A("getEndlessBattleHeros", net_msg, RecvB)
end

-- 获取对阵信息
function BoundlessDungeonMgr.SendGetFightInfo(chapter, level, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            getDataA = true
            BoundlessDungeonMgr.DataBattle = recv_data.data
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    net_msg["level"]   = level
    Network.Send_A("preFightEndless", net_msg, Recv)
end

-- 设置玩家的阵容
-- heros    {{pos,id}, {pos,id}, {pos,id}}
-- helpers  {pos,id}
function BoundlessDungeonMgr.SendSetBattleInfo(chapter, level, heros, helpers, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["section"]       = chapter
    net_msg["level"]         = level
    net_msg["formation"]     = heros
    net_msg["helpFormation"] = helpers
    Network.Send_A("setEndlessFormation", net_msg, Recv)
end

-- 挑战
function BoundlessDungeonMgr.SendStartBattle(chapter, level)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleMgr.SetPreloadData(recv_data.data)
            --
            BoundlessDungeonMgr.ViewType = BoundlessDungeonViewType.View_Level
            BoundlessDungeonMgr.CurLimit = BoundlessDungeonMgr.DataInfo.passLimit
            --
            BattleMgr.extraInfo.boundlessDungeonLimit = BoundlessDungeonMgr.DataInfo.passLimit
            PageMgr.EnterScene("BattleScene", Common.Pack(nil, recv_data.data, nil, BattleConstants.BattleType.BoundlessDungeon))
            --
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BoundlessBattleBegin)
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    net_msg["level"]   = level
    Network.Send_A("fightEndless", net_msg, Recv)
end

-- 一键通关
function BoundlessDungeonMgr.SendFastPassChapter(chapter, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            Utils.ShowRewards(recv_data.data.rewardList)
            --
            if callback ~= nil then callback() end
            --
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BoundlessBattleBegin)
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    Network.Send_A("fastPassSection", net_msg, Recv)
end

-- 领取章节奖励
function BoundlessDungeonMgr.SendGetChapterReward(chapter, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            Utils.ShowRewards(recv_data.data.rewardList)
            --
            BoundlessDungeonMgr.DataChapter.sectionList[chapter].sectionRewardState = 1
            --
            BoundlessDungeonMgr.SendGetLevel(chapter, function()
                local has_reward = false
                for idx = 1, #BoundlessDungeonMgr.DataLevel do
                    if BoundlessDungeonMgr.DataLevel[idx].passed and BoundlessDungeonMgr.DataLevel[idx].levelExtRewardState == 0 then
                        has_reward = true
                        break
                    end
                end
                BoundlessDungeonMgr.DataLevel = nil
                BoundlessDungeonMgr.DataChapter.sectionList[chapter].hasLevelReward = has_reward
                --
                if callback ~= nil then callback() end
            end)
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    Network.Send_A("sectionReward", net_msg, Recv)
end

-- 领取关卡额外奖励
function BoundlessDungeonMgr.SendGetLevelReward(chapter, level, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            Utils.ShowRewards(recv_data.data.rewardList)
            --
            for idx = 1, #BoundlessDungeonMgr.DataLevel.levelList do
                if BoundlessDungeonMgr.DataLevel.levelList[idx].level == level then
                    BoundlessDungeonMgr.DataLevel.levelList[idx].levelExtRewardState = 1
                    break
                end
            end
            BoundlessDungeonMgr.DataChapter = nil
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    net_msg["level"]   = level
    Network.Send_A("levelExtReward", net_msg, Recv)
end