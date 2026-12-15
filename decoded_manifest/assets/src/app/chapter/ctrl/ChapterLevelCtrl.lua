local ChapterLevelCtrl = class("ChapterLevelCtrl")

function ChapterLevelCtrl:ctor()
    self.mLevels = {}
end

function ChapterLevelCtrl:Start()
    local function Response(args)
        self:ResponseChapterLevel(args)
    end
    DoEvent.AddListenEvent(Evt.Evt_Chapter_Level_Info, Response)
end

function ChapterLevelCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Chapter_Level_Info)
end

function ChapterLevelCtrl:FindLevel(type, section, level)
    for i, c in pairs(self.mLevels) do
        if(c.type == type and c.section == section and c.level == level) then
            return i
        end
    end
    return 0
end

function ChapterLevelCtrl:ResponseChapterLevel(net_msg)
    local function OnRecvGetLevelInfo(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            local index = self:FindLevel(data.type, data.section, data.level)
            if index ~= 0 then
                table.remove(self.mLevels, index)
            end

            local level_data = require("src.app.chapter.data.ChapterLevelData").new(data)
            table.insert(self.mLevels, level_data)
            DoEvent.ResponseEvent(Evt.Evt_Chapter_Level_Info, level_data)
        else
            --MessageBox.ShowMsg(recv_data.data.msg)  
            DoEvent.ResponseEvent(Evt.Evt_Chapter_Level_Info)  
        end
    end

    local index = self:FindLevel(net_msg.type, net_msg.section, net_msg.level)
    if index == 0 then -- 没有本地数据
        local seq = Network.Send_A("getDungeonsLevelInfo", net_msg, OnRecvGetLevelInfo)
        if Network.NET_SEQ_NULL == seq then
            MessageBox.ShowMsg("服务器异常", "")
        end
    else
        local level_data = self.mLevels[index] or {}
        DoEvent.ResponseEvent(Evt.Evt_Chapter_Level_Info, level_data)
    end
end

function ChapterLevelCtrl:GetStarRewards(type, section, level)
    local index = self:FindLevel(type, section, level)
    assert(index ~= 0)
    local list = {}
    for _, _t in ipairs(self.mLevels[index].starRewards) do
        for _, v in ipairs(_t) do
            table.insert(list, v)
        end
    end
    return list
end

function ChapterLevelCtrl:GetRewardList(type, section, level)
    local index = self:FindLevel(type, section, level)
    assert(index ~= 0)
    if #(self.mLevels[index].rewardList) <= 3 then
        return self.mLevels[index].rewardList
    else
        local list = {}
        local index = 1
        for k, v in pairs(self.mLevels[index].rewardList) do
            if index > 3 then
                return list
            end
            list[k] = v
            index = index + 1
        end
    end
end

function ChapterLevelCtrl:GetCostList(type, section, level)
    local index = self:FindLevel(type, section, level)
    assert(index ~= 0)
    return self.mLevels[index].costList
end

function ChapterLevelCtrl:ResetFightTimes(type, section, level, times)
    local index = self:FindLevel(type, section, level)
    assert(index ~= 0)
    times = times or 0
    self.mLevels[index].fightTimes = times
    return self.mLevels[index].fightTimes
end

return ChapterLevelCtrl
