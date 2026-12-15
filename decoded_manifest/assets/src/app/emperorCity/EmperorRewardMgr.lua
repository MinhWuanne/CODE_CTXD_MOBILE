EmperorRewardMgr = tableEx("EmperorRewardMgr", EmperorRewardMgr)

EmperorRewardMgr.ui_root = nil
EmperorRewardMgr.main_view = nil
EmperorRewardMgr.calBack = nil

EmperorRewardMgr.rewardInfo = nil

-- 奖励领取状态 可领取 无法领取 已领取
EmperorRewardMgr.RewardState = {
    CanGet = 0,
    CanotGet = 1,
    Geted = 2,
}

function EmperorRewardMgr.Init()

end

function EmperorRewardMgr.Free()

end

function EmperorRewardMgr.Start(args)
    EmperorRewardMgr.calBack = args[1]

    EmperorRewardMgr.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/emperor_city_reward.layout")

    UITitle.SetTitle("EmperorRewardMgr", "emperor_city_reward.layout", 0, "emperor_reward")

    EmperorRewardMgr.main_view = require("src.app.emperorCity.view.EmperorRewardView").new()
    EmperorRewardMgr.main_view:Start()

    EmperorRewardMgr.GetRewardInfo()
end

function EmperorRewardMgr.Over()
    if EmperorRewardMgr.calBack then
    	EmperorRewardMgr.calBack()
    end
    
    EmperorRewardMgr.calBack = nil
    EmperorRewardMgr.rewardInfo = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/emperor_city_reward.layout")
end

function EmperorRewardMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/emperor_city_reward.layout")
end

-- 对奖励数据进行排序
function EmperorRewardMgr.RankRewardInfo()
    local getRewardList = EmperorRewardMgr.rewardInfo.getRewardIds
    local myScore = EmperorRewardMgr.rewardInfo.myScore

    -- 判断是否领取过
    local function IsGetRewarded(id)
        if nil == getRewardList then
            return false
        end
        if nil == string.find(getRewardList, id) then
            return false
        else
            return true
        end
    end

    -- 自己标记状态
    for _, info in ipairs(EmperorRewardMgr.rewardInfo.rewards) do
        if true == IsGetRewarded(info.id) then
            info.rewardState = EmperorRewardMgr.RewardState.Geted
        elseif info.needScore <= myScore then
            info.rewardState = EmperorRewardMgr.RewardState.CanGet
        else
            info.rewardState = EmperorRewardMgr.RewardState.CanotGet
        end
    end

    local function RewardSort(info1, info2)
        if info1.rewardState == info2.rewardState then
            return info1.needScore < info2.needScore
        else
            return info1.rewardState < info2.rewardState
        end
    end
    table.sort(EmperorRewardMgr.rewardInfo.rewards, RewardSort)
end

-- 数据
function EmperorRewardMgr.GetRewardInfo()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            EmperorRewardMgr.rewardInfo = recv_data.data
            EmperorRewardMgr.RankRewardInfo()
            EmperorRewardMgr.main_view:RefreshMainUI()
        else
            
        end
    end

    local net_msg = {}
    Network.Send_A("official@getScoreRewardInfo", net_msg, Recv)
end

-- 领取积分奖励
function EmperorRewardMgr.GetReward(rewardId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- 更新数据
            EmperorRewardMgr.GetRewardInfo()

            if nil ~= callback then
                callback()
            end
        else
            
        end
    end

    local net_msg = {}
    net_msg["id"] = rewardId
    Network.Send_A("official@getScoreReward", net_msg, Recv)
end