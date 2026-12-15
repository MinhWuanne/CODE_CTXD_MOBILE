EmperorCityMgr = tableEx("EmperorCityMgr", EmperorCityMgr)

--常量
EmperorCityData = 
{
    MinOfficialLevel = 1,
    MaxOfficialLevel = 20,
    PriContentSize = 30,
    PriContentPageWidth = 940,
    --建筑物数量
    TotalBuildingNum = 38,
    --规则个数
    MaxRule = 6,
    RuleContentPageWidth = 950,
    RuleContentSize = 30,
    --头像移动速度
    AvatarSpeed = 1500,
}

--是否在皇城界面
EmperorCityMgr.active = nil
EmperorCityMgr.is_data_dirty = true
EmperorCityMgr.self_info = {}
--自己当前在哪个建筑
EmperorCityMgr.self_current_index = 0
--自己之前在哪个建筑
EmperorCityMgr.self_before_index = 0 
--用户点击了哪个建筑
EmperorCityMgr.touch_index = 0
EmperorCityMgr.building_info = {}
EmperorCityMgr.match_info = {}
EmperorCityMgr.privilege = {}
--挑战对手的id和名字
EmperorCityMgr.rivial_officialId = nil
EmperorCityMgr.rivial_name = nil
EmperorCityMgr.battle_result = nil
--rank
EmperorCityMgr.rank_self = nil
EmperorCityMgr.rank_list = nil
--report
EmperorCityMgr.report_list = nil
EmperorCityMgr.report_play_battle = false

EmperorCityMgr.ui_root = nil
EmperorCityMgr.shop_ui_root = nil
EmperorCityMgr.top_ui_root = nil

EmperorCityMgr.main_view = nil

-- 快速战斗
EmperorCityMgr.quick_play_battleId = nil

-- 官品第一次上升时候的奖励
EmperorCityMgr.first_official_reward = nil

-- 是否可以移动
EmperorCityMgr.can_move = true

function EmperorCityMgr.Init()

end

function EmperorCityMgr.Free()
    EmperorCityMgr.battle_result = nil
    EmperorCityMgr.report_play_battle = false
    EmperorCityMgr.self_before_index = 0
end

function EmperorCityMgr.Start()
    EmperorCityMgr.active = true

    EmperorCityMgr.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/emperor_city_new.layout", true)
    EmperorCityMgr.shop_ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/emperor_city_shop_new.layout", true)
    EmperorCityMgr.top_ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/emperor_city_top_new.layout", true)
    --
    AppUser.AddUpdate("EmperorCityMgr", EmperorCityMgr.Update)
    AppUser.AddTouch("EmperorCityMgr", EmperorCityMgr.TouchPress, EmperorCityMgr.TouchRelease, EmperorCityMgr.TouchMove)
    --
    EmperorCityMgr.ShowEmperorCityView()

    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.BattleUI)
    GuideMgr.CheckShow()
    TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueInHczb)
end

function EmperorCityMgr.Over()
    --
    AppUser.RemoveUpdate("EmperorCityMgr")
    AppUser.RemoveTouch("EmperorCityMgr")
    --
    EmperorCityMgr.is_data_dirty = true
    EmperorCityMgr.active = nil
    --EmperorCityMgr.self_info = {}
    EmperorCityMgr.touch_index = 0
    --EmperorCityMgr.building_info = {}
    EmperorCityMgr.match_info = {}
    EmperorCityMgr.privilege = {}
    EmperorCityMgr.rivial_officialId = nil
    EmperorCityMgr.rivial_name = nil
    EmperorCityMgr.rank_self = nil
    EmperorCityMgr.rank_list = nil
    EmperorCityMgr.report_list = nil

    EmperorCityMgr.ui_root = nil
    EmperorCityMgr.shop_ui_root = nil
    EmperorCityMgr.top_ui_root = nil
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/emperor_city_new.layout")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/emperor_city_shop_new.layout")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/emperor_city_top_new.layout")

    EmperorCityMgr.main_view:Over()
    TouchMgr.Over()
end

function EmperorCityMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/emperor_city_new.layout")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/emperor_city_shop_new.layout")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/emperor_city_top_new.layout")

    AppUser.RemoveUpdate("EmperorCityMgr")
    AppUser.RemoveTouch("EmperorCityMgr")
end

function EmperorCityMgr.ShowEmperorCityView()
    EmperorCityMgr.main_view = require("src.app.emperorCity.view.EmperorCityView").new()
    EmperorCityMgr.main_view:Start()
    
    TouchMgr.Start()
    TouchMgr.SetContainer(EmperorCityMgr.main_view.bg, EmperorCityMgr.TouchClick)

    UITitle.SetTitle("EmperorCityMgr", "emperor_city_new.layout", 1, "title_huangcheng")

    local function RefreshEmperorCityInfo()
        EmperorCityMgr.SetCurrentIndex()
        EmperorCityMgr.main_view:ShowMainUI()

        --有战斗结果 显示
        if nil ~= EmperorCityMgr.battle_result then
            --EmperorCityMgr.ShowBattleResultUI()
            EmperorCityMgr.main_view:ResetSelfPicPos()
            EmperorCityMgr.battle_result = nil
        else
            --没有战斗结果，有战报显示战报
            if EmperorCityMgr.report_play_battle then
                EmperorCityMgr.report_play_battle = false
                EmperorCityMgr.ShowReport()
            end
        end
    end

    EmperorCityMgr.GetBaseData(RefreshEmperorCityInfo)
end

function EmperorCityMgr.SetMapMovable(flag)
    EmperorCityMgr.can_move = flag
end

function EmperorCityMgr.ShowPrivilege(index)
    local function CallBack()
        EmperorCityMgr.ShowPrivilegeUI(index)
    end
    
    if nil == EmperorCityMgr.privilege[index] then
        EmperorCityMgr.GetPrivilege(index, CallBack)
    else
        CallBack()
    end
end

function EmperorCityMgr.GetPrivilege(index, callback)
    if nil == EmperorCityMgr.privilege[index] then
        EmperorCityMgr.GetPrivilege(index, callback)
    else
        callback()
    end
end

function EmperorCityMgr.ShowPrivilegeUI(index)
    wolf.UnitUIMgr:GetInstance():ToTop(EmperorCityMgr.top_ui_root)
    PageMgr.OpenView("src.app.emperorCity.view.EmperorCityPrivilege", Common.Pack(index), Common.Pack(nil), false)
end

function EmperorCityMgr.ShowChallenge(callback)
    local officialId =  EmperorCityMgr.building_info[EmperorCityMgr.touch_index].officialId
    EmperorCityMgr.PichHouse(officialId, callback)
end

function EmperorCityMgr.ShowChallengeUI(callback)
    if nil ~= callback then
        callback()
    else
        wolf.UnitUIMgr:GetInstance():ToTop(EmperorCityMgr.top_ui_root)
        PageMgr.OpenView("src.app.emperorCity.view.EmperorCityChallenge", Common.Pack(nil), Common.Pack(nil), false)
    end
end

function EmperorCityMgr.ShowEmperorBattleInfo(targetIndex)
    wolf.UnitUIMgr:GetInstance():ToTop(EmperorCityMgr.top_ui_root)
    PageMgr.OpenView("src.app.emperorCity.view.EmperorBattleInfo", Common.Pack(targetIndex), Common.Pack(nil), true)
end

function EmperorCityMgr.ShowBattleResultUI()
    wolf.UnitUIMgr:GetInstance():ToTop(EmperorCityMgr.top_ui_root)
    PageMgr.OpenView("src.app.emperorCity.view.EmperorBattleResult", Common.Pack(nil), Common.Pack(nil))
end

function EmperorCityMgr.HideBattleResult()
    EmperorCityMgr.main_view:ResetSelfPicPos()
end

function EmperorCityMgr.ShowRule()
    wolf.UnitUIMgr:GetInstance():ToTop(EmperorCityMgr.shop_ui_root)
    PageMgr.OpenView("src.app.emperorCity.view.EmperorCityRule", Common.Pack(nil), Common.Pack(nil))
end

function EmperorCityMgr.ShowRank()
    EmperorCityMgr.GetRankList()
end

function EmperorCityMgr.ShowRankUI()
    PageMgr.OpenView("src.app.emperorCity.view.EmperorCityRank", Common.Pack(EmperorCityMgr.rank_self, EmperorCityMgr.rank_list), Common.Pack(nil))
end

function EmperorCityMgr.ShowReport()
    EmperorCityMgr.GetReportList()
end

function EmperorCityMgr.ShowReportUI()
    wolf.UnitUIMgr:GetInstance():ToTop(EmperorCityMgr.shop_ui_root)
    PageMgr.OpenView("src.app.emperorCity.view.EmperorCityReport", Common.Pack(nil), Common.Pack(nil))
end

function EmperorCityMgr.ShowBuyChallengeTime()
    wolf.UnitUIMgr:GetInstance():ToTop(EmperorCityMgr.shop_ui_root)
    PageMgr.OpenView("src.app.emperorCity.view.EmperorCityBuyTime", Common.Pack(nil), Common.Pack(nil))
end

-- 获得上一品
function EmperorCityMgr.GetBeforeOfficial(index)
    local buildingInfo = EmperorCityMgr.building_info
    for i = index, #buildingInfo do
        if buildingInfo[index].officialLevel < buildingInfo[i].officialLevel then
            return buildingInfo[i].frontName
        end
    end
end

--获取9品官位位置
function EmperorCityMgr:GetOfficial9Btn()
    if EmperorCityMgr.main_view then
        local node = wolf.UnitUIMgr:GetUINode(EmperorCityMgr.ui_root, "Layout_touch/Image_bg/Image_38")
        local rect = node:GetAABBRect()
        local func = function ( ... )
            EmperorCityMgr.touch_index = 38
            EmperorCityMgr.ShowChallenge()
        end
        return rect, func
    end
end

--touch相关
function EmperorCityMgr.Update(delta)
    if nil == EmperorCityMgr.active then return end
    
    if false == EmperorCityMgr.can_move then return end

    TouchMgr.Update(delta)
end

function EmperorCityMgr.TouchPress(x, y)
    if nil == EmperorCityMgr.active then return end

    TouchMgr.TouchPress(x, y)
end

function EmperorCityMgr.TouchRelease(x, y)
    if nil == EmperorCityMgr.active then return end

    TouchMgr.TouchRelease(x, y)
end

function EmperorCityMgr.TouchMove(x, y)
    if nil == EmperorCityMgr.active then return end

    if false == EmperorCityMgr.can_move then return end

    TouchMgr.TouchMove(x, y)
end

function EmperorCityMgr.TouchClick(touchType, touchPos)
    EmperorCityMgr.main_view:CheckClick(touchType, touchPos)
end

function EmperorCityMgr.ShowWaiting()
    wolf.UnitUIMgr:GetUINode(EmperorCityMgr.ui_root, "layout_waiting/waiting"):Show()
end

function EmperorCityMgr.HideWaiting()
    wolf.UnitUIMgr:GetUINode(EmperorCityMgr.ui_root, "layout_waiting/waiting"):Hide()
end

--获得数据的接口
function EmperorCityMgr.GetBaseData(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            EmperorCityMgr.is_data_dirty = false
            EmperorCityMgr.self_info = recv_data.data.self
            EmperorCityMgr.building_info = recv_data.data.houses
            local function OnSort(a, b)
                return a["officialId"] < b["officialId"]
            end
            table.sort(EmperorCityMgr.building_info, OnSort)
            
            callback()
        else
            -- no nothing.
        end
    end

    if EmperorCityMgr.is_data_dirty then
        local net_msg = {}
        Network.Send_A("official@enterImperial", net_msg, Recv)
    else
        callback()
    end
end

function EmperorCityMgr.SetCurrentIndex()
    local selfOfficialId = EmperorCityMgr.self_info.officialId
    local selfOfficialLevel = EmperorCityMgr.self_info.officialLevel
    
    if 0 == selfOfficialId then return end

    if EmperorCityData.MaxOfficialLevel == selfOfficialLevel then 
        EmperorCityMgr.self_before_index = EmperorCityMgr.self_current_index
        EmperorCityMgr.self_current_index = #EmperorCityMgr.building_info
    else
        for index, info in ipairs(EmperorCityMgr.building_info) do
            local nextInfo = EmperorCityMgr.building_info[index+1]
            if selfOfficialLevel == info.officialLevel and selfOfficialId >= info.officialId and selfOfficialId < nextInfo.officialId then
                EmperorCityMgr.self_before_index = EmperorCityMgr.self_current_index
                EmperorCityMgr.self_current_index = index
                return
            end
        end
    end
end

function EmperorCityMgr.PichHouse(officialId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            EmperorCityMgr.match_info.pay = recv_data.data.pay
            EmperorCityMgr.match_info.rivals = recv_data.data.rivals
            EmperorCityMgr.ShowChallengeUI(callback)
        else
            print("error: " .. recv_data.data.msg)
        end
    end

    local net_msg = {}
    net_msg["officialId"] = officialId
    Network.Send_A("official@pickHouse", net_msg, Recv)
end

function EmperorCityMgr.GetPrivilege(index, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local pri = recv_data.data.privileges
            EmperorCityMgr.privilege[index] = pri
            if nil ~= callback then
                callback()
            end
        else
            print("error: " .. recv_data.data.msg)
        end
    end

    local net_msg = {}
    net_msg["level"] = index
    Network.Send_A("official@getPrivilege", net_msg, Recv)
end

function EmperorCityMgr.Challenge(officialId, name)
    local battleArrayData = {}
    battleArrayData.battleType = BattleConstants.BattleType.EmperorCity
    battleArrayData.rivalId = officialId
    battleArrayData.name = name
    battleArrayData.officialLevel = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_" .. EmperorCityMgr.building_info[EmperorCityMgr.touch_index].officialLevel)

    PageMgr.OpenMgr("BattleUIMgr", Common.Pack(battleArrayData, nil))
end

function EmperorCityMgr.QuickChallenge(officialId, name)
    local function BattlePressRecv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- 记录快速战斗的id
            EmperorCityMgr.quick_play_battleId = recv_data.data.battleSnap.battleId
            -- 等待战斗结束的消息 防止用户进一步操作
            EmperorCityMgr.ShowWaiting()
            -- 特殊处理快速战斗
            BattleUIMgr.battle_type = BattleConstants.BattleType.EmperorCityFastBattle
            Network.Send_A("battle@finishBattle", {["battleId"] = recv_data.data.battleSnap.battleId}, nil)
        end
    end

    -- 快速战斗
    local net_msg = {}
    net_msg["rivalId"] = officialId
    net_msg["name"] = name
    net_msg["quickFight"] = true
    Network.Send_A("official@challenge", net_msg, BattlePressRecv)
end

-- 官品第一次上升时候调用
function EmperorCityMgr.FirstOfficialReward(args)
    EmperorCityMgr.first_official_reward = args.reward
end

function EmperorCityMgr.QuickBattleResult(args)
    local battleResult = args.battleRoundList[#args.battleRoundList]
    if EmperorCityMgr.active ~= nil and  battleResult.battleId == EmperorCityMgr.quick_play_battleId and battleResult.type == 1 then
        EmperorCityMgr.HideWaiting()
        EmperorCityMgr.battle_result = battleResult
        --EmperorCityMgr.ShowBattleResultUI()
        -- 刷新次数
        EmperorCityMgr.self_info.times = EmperorCityMgr.self_info.times - 1
        EmperorCityMgr.main_view:RefreshSelfInfo()

        PageMgr.OpenMgr("BattleUIMgr", Common.Pack(nil, battleResult))
    end
end

function EmperorCityMgr.GetRankList()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            EmperorCityMgr.rank_self = recv_data.data.self
            EmperorCityMgr.rank_list = recv_data.data.ranks
            EmperorCityMgr.ShowRankUI()
        else

        end
    end

    local net_msg = {}
    Network.Send_A("official@ranks", net_msg, Recv)
end

function EmperorCityMgr.GetReportList()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            EmperorCityMgr.report_list = recv_data.data.records
            EmperorCityMgr.ShowReportUI()
        else
            print("get report error.......................")
        end
    end

    local net_msg = {}
    Network.Send_A("official@getHistory", net_msg, Recv)
end

function EmperorCityMgr.WatchReplay(vid)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            EmperorCityMgr.report_play_battle = true
            PageMgr.EnterScene("BattleScene", Common.Pack(nil, recv_data.data, nil, BattleConstants.BattleType.Replay))
        else
            
        end
    end

    local net_msg = {}
    net_msg["vid"] = vid
    Network.Send_A("watchReplay", net_msg, Recv)
end

function EmperorCityMgr.SendBuyChallengeTime(times)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
           --购买成功
           EmperorCityMgr.self_info.times = EmperorCityMgr.self_info.times + times
           EmperorCityMgr.main_view:RefreshSelfInfo()
           MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("emperor_buy_times_success"))
        else
            print("buy challenge time error.....")
        end
    end

    local net_msg = {}
    net_msg["num"] = times
    Network.Send_A("official@buyTimes", net_msg, Recv)
end