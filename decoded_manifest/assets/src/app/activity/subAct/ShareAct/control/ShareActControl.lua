local ShareActControl = class("ShareActControl")

function ShareActControl:ctor(idx)
    self.idx           = idx
    self.activity_id   = ActivityMgr.dataMgr:GetDataByIdx(idx).activityId
    self.activity_info = nil
    self.view          = nil
    self:Start()
end

function ShareActControl:Start()
    self.view = require("src.app.activity.subAct.ShareAct.view.ShareActView").new(self)
    self:CallGetShareTaskInfo(function ()
        self:ShowView()
    end)
end

function ShareActControl:Over()
    if self.view then
        self.view:Over()
    end
    self.activity_info = nil
    self.view          = nil
end

function ShareActControl:ShowView(datas)
    self.view:Start(self.activity_info)
    ActivityMgr.view:ShowActivityView()
end

------------------------------------------------------------------------------------------------------------
-- 获取任务进度
function ShareActControl:CallGetShareTaskInfo(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.activity_info = recv_data.data
            --
            if callback ~= nil then callback(self.activity_info) end
        end
    end

    local net_msg = {}
    net_msg["activityId"] = self.activity_id
    Network.Send_A("share@getActivityInfo", net_msg, Recv)
end

-- 领取奖励
function ShareActControl:CallGetReward(task_id, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.activity_info = recv_data.data
            --
            for idx = 1, #self.activity_info.taskList do
                if self.activity_info.taskList[idx].taskId == task_id then
                    Utils.ShowRewards(recv_data.data.taskList[idx].rewardList)
                    break
                end
            end
            --
            if callback ~= nil then callback() end
        end
    end

    local net_msg = {}
    net_msg["activityId"] = self.activity_id
    net_msg["taskId"] = task_id
    Network.Send_A("share@receiveReward", net_msg, Recv)
end

-- 同步分享次数
-- 0 分享游戏宣传图 （默认）
-- 1 分享小地图
-- 2 分享获得新英雄
-- 3 分享跨服国战
-- 4 分享任务 4,taskid
function ShareActControl:CallSetShareTimes(type, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self:CallGetShareTaskInfo(callback)
        end
    end

    local net_msg = {}
    net_msg["type"] = tostring(type)
    Network.Send_A("share@shareRecord", net_msg, Recv)
end

return ShareActControl