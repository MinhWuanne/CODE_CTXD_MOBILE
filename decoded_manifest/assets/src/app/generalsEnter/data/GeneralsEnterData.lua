local requestInfos = {}
requestInfos.getListInfo = {sign = "hero@enterHeroStore",params = {storeType = 0}} --1：红将阁,2：金将阁
requestInfos.checkDarkGoldEnterList = {sign = "hero@getGoldCanEvolveHero",params = nil}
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

local GeneralsEnterData = class("GeneralsEnterData")

function GeneralsEnterData:SetRequestParams( params )

    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end

end

function GeneralsEnterData:ctor(  )
    self.listDatas = nil
    self.lists = {}
end

function GeneralsEnterData:LoadListDatas( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

      --  print( "-------------------- GeneralsEnterData:LoadListDatas  " )
      --  print(  recv_data.data )

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetListDatas(data)
        else
            self.listDatas = nil
            print(recv_data.data.msg)
        end
        GeneralsEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getListInfo)
    local ret = Network.Send_A_2(requestInfos.getListInfo.sign,requestInfos.getListInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function GeneralsEnterData:SetListDatas( datas )
    self.listDatas = datas
end

function GeneralsEnterData:GetListDatas(  )
    return self.listDatas
end

function GeneralsEnterData:CheckDarkGoldEnterList( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data.redHeros
            if #data > 0 then
                self.result = true
            else
                self.result = false
            end
            -- self:RequestAllRedHeros(net_id)
        else
            self.result = false
            --print(recv_data.data.msg)
        end
        GeneralsEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.checkDarkGoldEnterList)
    local ret = Network.Send_A_2(requestInfos.checkDarkGoldEnterList.sign,requestInfos.checkDarkGoldEnterList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end

end

function GeneralsEnterData:GetCheckResult( result )
    return self.result
end

return GeneralsEnterData
