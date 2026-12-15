local requestInfos = {}
requestInfos.getEnterList = {sign = "dice@getInfo",params = nil}
requestInfos.getMoveData = {sign = "dice@move",params = {value = 0}}
requestInfos.getReward = {sign = "dice@getReward",params = {rewardId = 0}}
requestInfos.resetData = {sign = "dice@reset",params = nil}

local function TimeOut( )
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end
--
local checkRequestParams = function ( request )
    print("checkRequestParams")
    if request.params then
        for k,v in pairs(request.params) do
            print(k)
            print(v)
        end
    end
end

local YunYouShenZhouData = class("YunYouShenZhouData")

function YunYouShenZhouData:SetRequestParams( params )

    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end

end


function YunYouShenZhouData:ctor(type)
    self.enter_datas = nil
    self.reward_list = nil
    self.move_data = nil
    self.reset_data = false
    self.get_reward = false
end

function YunYouShenZhouData:requestEnterDatas( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.enter_datas = recv_data.data
        else
            self.enterDatas = nil
            print(recv_data.data.msg)
        end
        YunYouShenZhouMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getEnterList)
    local ret = Network.Send_A_2(requestInfos.getEnterList.sign,requestInfos.getEnterList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function YunYouShenZhouData:GetEnterDatas()
    return self.enter_datas
end

function YunYouShenZhouData:requestUseDiceReward(net_id)
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.get_reward = true
        else
            self.get_reward = false
            print(recv_data.data.msg)
        end
        YunYouShenZhouMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getReward)
    local ret = Network.Send_A_2(requestInfos.getReward.sign,requestInfos.getReward.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function YunYouShenZhouData:GetUseDiceRewardList()
    return self.reward_list
end

function YunYouShenZhouData:requestMoveData(net_id)
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.move_data = recv_data.data
        else
            self.move_data = nil
            print(recv_data.data.msg)
        end
        YunYouShenZhouMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getMoveData)
    local ret = Network.Send_A_2(requestInfos.getMoveData.sign,requestInfos.getMoveData.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function YunYouShenZhouData:GetMoveData()
    return self.move_data
end

function YunYouShenZhouData:requestResetData(net_id)
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.reset_data = true
        else
            self.reset_data = false
            print("msg"..recv_data.data.msg)
        end
        YunYouShenZhouMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.resetData)
    local ret = Network.Send_A_2(requestInfos.resetData.sign,requestInfos.resetData.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

return YunYouShenZhouData
