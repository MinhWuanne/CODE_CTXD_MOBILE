local requestInfos = {}
requestInfos.getInfo = {sign = "seriesLottery@getInfo",params = nil}
requestInfos.pray = {sign = "seriesLottery@pray",params = {id = 1}}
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

local UnchartedData = class("UnchartedData")

function UnchartedData:SetRequestParams( params )
    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
        print("+++++++++++++++++++++++++++++++++")
        print(params)
        print(target)
    end
end

function UnchartedData:ctor(  )
    self.listDatas = nil
    self.lists = {}
end

function UnchartedData:Over( )
    -- body
end

function UnchartedData:Clear(  )

end

function UnchartedData:LoadInfoList( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetInfoList(data)
        else
            self.listDatas = nil
            print(recv_data.data.msg)
            
        end
        UnchartedMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getInfo)
    local ret = Network.Send_A_2(requestInfos.getInfo.sign,requestInfos.getInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function UnchartedData:SetInfoList( datas )
    -- self.listDatas = {}
    -- for i=1,#datas do
    --     local temp = datas[i]
    --     local data = {}
    --     data.name = temp.serverName.."-"..temp.playerName
    --     data.content = temp.contend
    --     self.listDatas[#self.listDatas + 1] = data
    -- end
    self.listDatas = datas
end

function UnchartedData:GetInfoList( )
    return self.listDatas
end

function UnchartedData:ShowBox( msg )
    local tips = Utils.GenerateHtmlStr({msg,"new_common",24})
    PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tips,self.listDatas.myResource[1].type,self.listDatas.myResource[1]))
end

function UnchartedData:Pray( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetRewards(data.rewardList)
        else
            local msg_data = recv_data.data.msg

            self:ShowBox(msg_data)
            self.rewards = nil
        end
        UnchartedMgr.NetWorkDidEnd( net_id )
    end
    checkRequestParams(requestInfos.pray)
    local ret = Network.Send_A_2(requestInfos.pray.sign,requestInfos.pray.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function UnchartedData:SetRewards( rwd )
    self.rewards = rwd
end

function UnchartedData:GetRewards( )
    return self.rewards
end

function UnchartedData:GetDataByIdx( idx )
    return self.listDatas.hero_infos[idx]
end

function UnchartedData:GetDataById( id )
    local data = nil
    for i=1,#self.listDatas do
        data = self.listDatas[i]
        if data.chariotId == id then
            break
        end
    end
    return data
end

return UnchartedData
