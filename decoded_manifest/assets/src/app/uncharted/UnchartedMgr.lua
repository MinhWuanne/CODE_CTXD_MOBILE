UnchartedMgr = tableEx("UnchartedMgr",UnchartedMgr)

function UnchartedMgr.Init(  )
    UnchartedMgr.type = -1
    UnchartedMgr.queMgr = require "src.app.uncharted.data.UnchartedNetWorkQue"
end

function UnchartedMgr.Free( )
    if UnchartedMgr.view then
        UnchartedMgr.Over()
    end
    UnchartedMgr.queMgr = nil
    UnchartedMgr.type = -1
end

function UnchartedMgr.Over( )
    if UnchartedMgr.view then
        UnchartedMgr.view:Over()
        UnchartedMgr.dataMgr:Over()
        UnchartedMgr.queMgr.Clear()
        UnchartedMgr.networkQueue = UnchartedMgr.queMgr.ClearNetWorkQue()
        UnchartedMgr.netId = -1
        UnchartedMgr.view = nil
        UnchartedMgr.dataMgr = nil
    end
end

function UnchartedMgr.Start( )

    UnchartedMgr.view = require("src.app.uncharted.view.UnchartedView").new()
    UnchartedMgr.dataMgr = require("src.app.uncharted.data.UnchartedData").new()
    UnchartedMgr.networkQueue,UnchartedMgr.netId = UnchartedMgr.queMgr.GetNetWorkQue()
    -- local requestDatas = {name = "getBarrageList",type = UnchartedMgr.type}
    -- UnchartedMgr.dataMgr:SetRequestParams(requestDatas)
    UITitle.SetTitle("UnchartedMgr","uncharted.layout",0,"uncharted")
    UnchartedMgr.LoadInfoList()
end

function UnchartedMgr.LoadInfoList()
    UnchartedMgr.networkQueue[#UnchartedMgr.networkQueue + 1] = function ( ... )
        UnchartedMgr.ShowView()
    end
    UnchartedMgr.dataMgr:LoadInfoList(UnchartedMgr.netId)
end

function UnchartedMgr.ShowView(  )
    local datas = UnchartedMgr.dataMgr:GetInfoList()
    if datas then
        UnchartedMgr.view:ShowViewByData(datas)
    end
end

function UnchartedMgr.DoPray( _id )
    local requestDatas = {name = "pray",id = _id}
    UnchartedMgr.dataMgr:SetRequestParams(requestDatas)
    UnchartedMgr.networkQueue[#UnchartedMgr.networkQueue + 1] = function ( ... )
        UnchartedMgr.PlayRewardsAction()
    end
    UnchartedMgr.dataMgr:Pray(UnchartedMgr.netId)
end

function UnchartedMgr.PlayRewardsAction( )
    UnchartedMgr.rwd = UnchartedMgr.dataMgr:GetRewards()
    if UnchartedMgr.rwd then
        UnchartedMgr.view:PlayOpenChestAction()
    else
        UnchartedMgr.LoadInfoList()
    end
end

function UnchartedMgr.ShowRewards( )
    Utils.ShowRewards(UnchartedMgr.rwd,UnchartedMgr.LoadInfoList)
end

function UnchartedMgr.GetLotteryListItem( idx )
    local datas = UnchartedMgr.dataMgr:GetInfoList()
    local data = datas.lotteryList[idx]
    return data
end

function UnchartedMgr.EnterStore(  )
    PageMgr.OpenMgr("StoreMgr",Common.Pack({StoreMgr.GetAllStoreType().GreenSuits}))
end

function UnchartedMgr.CheckNetId( net_id )
    return UnchartedMgr.netId == net_id
end

function UnchartedMgr.NetWorkDidEnd( net_id )
    if not UnchartedMgr.CheckNetId(net_id) then
        return
    end

    if UnchartedMgr.networkQueue[1] then
        local operate = UnchartedMgr.networkQueue[1]
        table.remove(UnchartedMgr.networkQueue,1)
        operate()
    end
end

