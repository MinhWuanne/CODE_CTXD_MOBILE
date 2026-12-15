SuitsChapterMgr = tableEx("SuitsChapterMgr", SuitsChapterMgr)

SuitsChapterViewType = 
{
    View_Chapter  = 1,
    View_Level    = 2,
    View_Battle   = 3,
}

function SuitsChapterMgr.Init()
    SuitsChapterMgr.ViewType    = SuitsChapterViewType.View_Chapter
    SuitsChapterMgr.CurChapter  = nil
    SuitsChapterMgr.CurLevel    = 1
end

function SuitsChapterMgr.Free()
    SuitsChapterMgr.ViewType    = nil
    SuitsChapterMgr.CurChapter  = nil
    SuitsChapterMgr.CurLevel    = nil
end

function SuitsChapterMgr.Start()
    SuitsChapterMgr.ui_layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/suits_chapter.layout", true)

    SuitsChapterMgr.ShowView(SuitsChapterMgr.ViewType, nil, nil, true)
end

function SuitsChapterMgr.Over()
    PageMgr.CloseMgrViews("SuitsChapterMgr")

    if SuitsChapterMgr.ViewType == SuitsChapterViewType.View_Chapter then
        SuitsChapterMgr.DataChapter = nil
    else
        SuitsChapterMgr.ViewType = SuitsChapterViewType.View_Level
        --SuitsChapterMgr.DataChapter = nil
    end

    SuitsChapterMgr.ui_layout   = nil
    
    SuitsChapterMgr.DataLevel   = nil
    SuitsChapterMgr.DataBattle  = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/suits_chapter.layout")
end

function SuitsChapterMgr.OverUI()
    SuitsChapterMgr.ViewType    = SuitsChapterViewType.View_Chapter
    SuitsChapterMgr.CurChapter  = nil
    SuitsChapterMgr.CurLevel    = 1

    SuitsChapterMgr.ui_layout   = nil

    SuitsChapterMgr.DataChapter = nil
    SuitsChapterMgr.DataLevel   = nil
    SuitsChapterMgr.DataBattle  = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/suits_chapter.layout")
end

function SuitsChapterMgr.ShowView(view_type, chapter, level, is_init)
    if chapter == nil then
        chapter = SuitsChapterMgr.CurChapter
    else
        SuitsChapterMgr.CurChapter = chapter
    end
    if level == nil then
        level = SuitsChapterMgr.CurLevel
    else
        SuitsChapterMgr.CurLevel = level
    end
    if is_init ~= nil and is_init == true then
        -- do nothing.
    else
        PageMgr.CloseView()
    end
    SuitsChapterMgr.ViewType = view_type
    --
    print("--->SuitsChapterMgr.ShowView(" .. tostring(view_type).. "," .. tostring(chapter) .. "," .. tostring(level) .. "," .. tostring(is_init) .. ")")

    if     view_type == SuitsChapterViewType.View_Chapter then
        UITitle.SetTitle("SuitsChapterMgr", "suits_chapter.layout", 0, "title_taozhuangfuben")
        PageMgr.OpenView("src.app.suitsChapter.view.SuitsChapterChapter", Common.Pack(chapter), Common.Pack(nil), true)
    elseif view_type == SuitsChapterViewType.View_Level then
        UITitle.SetTitle("SuitsChapterMgr", "suits_chapter.layout", 0, "title_taozhuangfuben", nil, nil, 3)
        PageMgr.OpenView("src.app.suitsChapter.view.SuitsChapterLevel", Common.Pack(chapter), Common.Pack(nil), true)
    elseif view_type == SuitsChapterViewType.View_Battle then
        SuitsChapterMgr.SendGetFightInfo(chapter, level, function ( ... )
            PageMgr.CloseView()
            --
            UITitle.SetTitle("SuitsChapterMgr", "suits_chapter.layout", 0, SuitsChapterMgr.DataLevel.levelList[level].intro, nil, nil, 2)
            PageMgr.OpenView("src.app.suitsChapter.view.SuitsChapterBattle", Common.Pack(chapter, level), Common.Pack(nil), true)
        end)
    end
end

-- 获取当前功勋值
function SuitsChapterMgr.GetCurItemNumber(rewards)
    local count = 0

    for idx = 1, #rewards do
        if rewards[idx].type == 66 or rewards[idx].type == 64 then
            count = rewards[idx].num
            break
        end
    end

    return count
end

-- 获取最大功勋值
function SuitsChapterMgr.GetMaxItemNumber(rewards)
    local count = 0

    for idx = 1, #rewards do
        if rewards[idx].type == 65 then
            count = rewards[idx].num
            break
        end
    end

    return count
end

--///////////////////////////////////////////////////////////////////协议/////////////////////////////////////////////////////////////////////////////--
-- 获取章节信息
function SuitsChapterMgr.SendGetChapter(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            SuitsChapterMgr.DataChapter = recv_data.data
            table.sort(SuitsChapterMgr.DataChapter.sectionList, function(a, b)
                return a.section < b.section
            end)
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    Network.Send_A("series@getAllInfo", net_msg, Recv)
end

-- 获取关卡信息
function SuitsChapterMgr.SendGetLevel(chapter, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            SuitsChapterMgr.DataLevel = recv_data.data
            table.sort(SuitsChapterMgr.DataLevel.levelList, function(a, b)
                return a.level < b.level
            end)
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    Network.Send_A("series@getSectionInfo", net_msg, Recv)
end

-- 快速通关
function SuitsChapterMgr.SendSweepLevel(chapter, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            SuitsChapterMgr.SendGetChapter(function ( ... )
                if callback ~= nil then callback(recv_data.data) end
            end)
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    Network.Send_A("series@sweep", net_msg, Recv)
end

-- 获取对阵信息
function SuitsChapterMgr.SendGetFightInfo(chapter, level, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            SuitsChapterMgr.DataBattle = recv_data.data
            --
            if callback ~= nil then callback() end
        else
            SuitsChapterMgr.ViewType = SuitsChapterViewType.View_Level
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    net_msg["level"]   = level
    Network.Send_A("series@preBattlePanel", net_msg, Recv)
end

-- 获取当个武将信息
function SuitsChapterMgr.SendGetHeroInfo(heroVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["hvid"] = heroVid
    Network.Send_A("series@getHeroInfo", net_msg, Recv)
end

-- 设置玩家的阵容
-- heros    {{pos,id}, {pos,id}, {pos,id}}
-- helpers  {pos,id}
function SuitsChapterMgr.SendSetBattleInfo(heros, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["formation"] = heros
    Network.Send_A("series@formation", net_msg, Recv)
end

-- 挑战
function SuitsChapterMgr.SendStartBattle(chapter, level)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleMgr.SetPreloadData(recv_data.data)
            --
            SuitsChapterMgr.DataChapter.curSection = chapter
            SuitsChapterMgr.ViewType = SuitsChapterViewType.View_Level
            --
            BattleMgr.extraInfo.boundlessDungeonLimit = SuitsChapterMgr.DataLevel.levelList[level].passLimit
            PageMgr.EnterScene("BattleScene", Common.Pack(nil, recv_data.data, nil, BattleConstants.BattleType.SuitsChapter))
            --
            --TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.BoundlessBattleBegin)
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    net_msg["level"]   = level
    Network.Send_A("series@fight", net_msg, Recv)
end

-- 领取章节奖励
function SuitsChapterMgr.SendGetChapterReward(chapter, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["section"] = chapter
    Network.Send_A("series@firstReward", net_msg, Recv)
end

-- 重置
function SuitsChapterMgr.SendReset(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    Network.Send_A("series@reset", net_msg, Recv)
end

-- 结算
function SuitsChapterMgr.SendFinish(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            SuitsChapterMgr.SendGetChapter(function ( ... )
                if callback ~= nil then callback(recv_data.data) end
            end)
        end
    end

    local net_msg = {}
    Network.Send_A("series@calculate", net_msg, Recv)
end