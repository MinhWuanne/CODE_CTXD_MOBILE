ThreeKindomBattleMgr = tableEx("ThreeKindomBattleMgr", ThreeKindomBattleMgr,PCore.ACTIVE.HIDE)


--由进入该模块的其他模块设置其他模块设置
ThreeKindomBattleMgr.enter_code = nil

ThreeKindomBattleMgr.Constant = 
{
    UnitNum = 10, --小组数量
    ScoreBarMaxNum = 50000, --积分条总长度对应积分
    MapMoveSpeed = 2000, --地图移动速度
}

-- 段位
ThreeKindomBattleMgr.StageLv = {
    King = 1,
    Master = 2,
    Diamond = 3,
    Platinum = 4,
    Gold = 5,
    Silver = 6,
    Bronze = 7,
}

function ThreeKindomBattleMgr.Init()
    ThreeKindomBattleMgr.map_pos = nil
    ThreeKindomBattleMgr.push_contend = nil --积分变化推送
end

function ThreeKindomBattleMgr.Free()
    ThreeKindomBattleMgr.map_pos = nil
    ThreeKindomBattleMgr.push_contend = nil
end

function ThreeKindomBattleMgr.Alloc()
    ThreeKindomBattleMgr.active = nil
    ThreeKindomBattleMgr.is_data_dirty = true
    ThreeKindomBattleMgr.kindomView = nil
    ThreeKindomBattleMgr.group_info = nil
    ThreeKindomBattleMgr.ui_root = nil
end

function ThreeKindomBattleMgr.Start()
    ThreeKindomBattleMgr.Alloc()

    -- print(debug.traceback())
    --
    ThreeKindomBattleMgr.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/threeKindomBattle_new.layout")

    --这里需要注册所有的controller
    ThreeKindomBattleMgr.KindomReportCtrl = require("src.app.threeKindomBattle.ctrl.KindomReportCtrl").new()
    ThreeKindomBattleMgr.KindomReportCtrl:Start()
    ThreeKindomBattleMgr.KindomRankCtrl = require("src.app.threeKindomBattle.ctrl.KindomRankCtrl").new()
    ThreeKindomBattleMgr.KindomRankCtrl:Start()

    ChatMgr.AddToView(ThreeKindomBattleMgr.ui_root, 6, ChatMode.THREE_KINDLE_BATTLE)
    ThreeKindomBattleMgr.GetChatTextDatas() 

    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.BattleUI)

    AppUser.AddTouch("ThreeKindomBattleMgr", 
        ThreeKindomBattleMgr.TouchPress, 
        ThreeKindomBattleMgr.TouchRelease, 
        ThreeKindomBattleMgr.TouchMove)

    AppUser.AddUpdate("ThreeKindomBattleMgr", ThreeKindomBattleMgr.Update)
    --
    AppUser.AddPush("push@contendRestart", "ThreeKindomBattleMgr", function(pushData) ThreeKindomBattleMgr.PushKindomRestart(pushData) end)

    --
    ThreeKindomBattleMgr.ShowThreeKindomBattleView()
end

function ThreeKindomBattleMgr.Over()
    if ThreeKindomBattleMgr.kindomView then
        --保存地图所在的位置
        ThreeKindomBattleMgr.kindomView:Over()
        --移除controller
        ThreeKindomBattleMgr.KindomReportCtrl:Over()
        ThreeKindomBattleMgr.KindomRankCtrl:Over()
        --
        TouchMgr.Over()
        --
        AppUser.RemoveTouch("ThreeKindomBattleMgr")
        AppUser.RemoveUpdate("ThreeKindomBattleMgr")
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/threeKindomBattle_new.layout")
    end
    AppUser.RemovePush("push@contendRestart", "ThreeKindomBattleMgr")
    ThreeKindomBattleMgr.push_contend = nil
    ThreeKindomBattleMgr.Alloc()
end

function ThreeKindomBattleMgr.Intent()
    if ThreeKindomBattleMgr.kindomView ~= nil then
        ThreeKindomBattleMgr.kindomView:FreshRedPoint() 
    end
end

function ThreeKindomBattleMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/threeKindomBattle_new.layout")
    AppUser.RemoveUpdate("ThreeKindomBattleMgr")
end

function ThreeKindomBattleMgr.ShowThreeKindomBattleView()
    ThreeKindomBattleMgr.kindomView = require("src.app.threeKindomBattle.view.ThreeKindomBattleView").new(ThreeKindomBattleMgr.ui_root)
    ThreeKindomBattleMgr.kindomView:Start()
end

-- 清除CD确认框
function ThreeKindomBattleMgr.ShowClearCdUI(cdCost, callback)
    local msg_data = Common.DialogBox_Str(
        "kindom_battle_dialogbox_info_8", 
        Common.DialogBox_pic(ResourceSign.diamond, cdCost))
    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("buy_tips", msg_data, nil, nil, callback), 
        Common.Pack(nil), 
        false)
end
--
function ThreeKindomBattleMgr.GetDWIdxByLevel(level)
    local _tDuanWeiLv = {
        [1] = {23, 24, 25},
        [2] = {20, 21, 22},
        [3] = {17, 18, 19},
        [4] = {14, 15, 16},
        [5] = {10, 11, 12, 13},
        [6] = {6, 7, 8, 9},
        [7] = {1, 2, 3, 4, 5},
    }
    for i, _tLv in ipairs(_tDuanWeiLv) do
        if false ~= table.indexof(_tLv, level) then
            return i
        end
    end
    return 1
end
-- 获取段位icon
function ThreeKindomBattleMgr.GetImageByLevel(level)
    local idx = ThreeKindomBattleMgr.GetDWIdxByLevel(level)
    return "icon_duanwei_"..idx
end

--touch相关
function ThreeKindomBattleMgr.Update(delta)
    if nil == ThreeKindomBattleMgr.active then return end

    TouchMgr.Update(delta)
end

function ThreeKindomBattleMgr.TouchPress(x, y)
    if nil == ThreeKindomBattleMgr.active then return end

    TouchMgr.TouchPress(x, y)
end

function ThreeKindomBattleMgr.TouchRelease(x, y)
    if nil == ThreeKindomBattleMgr.active then return end

    TouchMgr.TouchRelease(x, y)
end

function ThreeKindomBattleMgr.TouchMove(x, y)
    if nil == ThreeKindomBattleMgr.active then return end

    TouchMgr.TouchMove(x, y)
end

function ThreeKindomBattleMgr.TouchClick(touchType, touchPos)
    ThreeKindomBattleMgr.kindomView:CheckClick(touchType, touchPos)
end


-----------------------------服务器数据-----------------------------
--数据
function ThreeKindomBattleMgr.GetBaseData(callback) --进入三国争霸
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            ThreeKindomBattleMgr.is_data_dirty = false
            ThreeKindomBattleMgr.group_info = recv_data.data
            --
            if callback then
                callback()
            end
        else            
        end
    end

    if ThreeKindomBattleMgr.is_data_dirty then
        local net_msg = {}
        Network.Send_A("contend@getGroups", net_msg, Recv)
    else
        callback()
    end
end

--获得不能进入三国争霸的提示信息
function ThreeKindomBattleMgr.GetTips()
    local net_msg = {}
    Network.Send_A("contend@getGroups", net_msg, Recv)
end

function ThreeKindomBattleMgr.GetUnitInfo(forceId, unitId)
    return ThreeKindomBattleMgr.group_info.groups[tostring(forceId)].units[unitId]
end

--挑战
function ThreeKindomBattleMgr.ChangeBattle(forceId, unitId)
    local battleArrayData = {}
    battleArrayData.battleType = BattleConstants.BattleType.ThreeKindomBattle
    battleArrayData.forceId = forceId
    battleArrayData.unitId = unitId

    PageMgr.OpenMgr("BattleUIMgr", Common.Pack(battleArrayData, nil))
end

--清除CD时间
function ThreeKindomBattleMgr.ClearCd(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            ThreeKindomBattleMgr.group_info.remainTime = 0 --本地修改一下这个数据
            callback()
        else

        end
    end

    local net_msg = {}
    Network.Send_A("contend@clearCD", net_msg, Recv)
end

-- 领取排行榜中的奖励
function ThreeKindomBattleMgr.GetRewards(rankType, lv, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            Utils.ShowRewards(recv_data.data.reward)
            if callback then
                callback()
            end
        else
        end
    end
    Network.Send_A("contend@getRewards", {rewardType = rankType, level = lv}, Recv)    
end

-- 获得聊天信息
function ThreeKindomBattleMgr.GetChatTextDatas()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            for _, data in pairs(recv_data.data) do
--                ChatMgr.RecvChatTextData(data)
            end
        else
        end
    end
    Network.Send_A("contend@getLeavedMessage", {}, Recv)
end

--积分变化推送
function ThreeKindomBattleMgr.PushContend(data)
    ThreeKindomBattleMgr.push_contend = data
end

function ThreeKindomBattleMgr.PushKindomRestart(pushData)
    ThreeKindomBattleMgr.kindomView:ReStart()
end