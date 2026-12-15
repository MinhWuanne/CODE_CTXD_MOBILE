--通缉令
WCatchMgr = tableEx("WCatchMgr",WCatchMgr)
--通缉令界面管理
function WCatchMgr.Init()
    WCatchMgr.tasklist = {}
    local list = Config.GetData("wanted_task_group")
    for k,v in pairs(list) do
        WCatchMgr.tasklist[v.id] = v
    end
end

function WCatchMgr.Start() 
    WCatchMgr.view = WCatchView.new()
    WCatchMgr.ReqCatchInfo(function (result)
        WCatchMgr.view:UpdateData(result)
    end)
end

function WCatchMgr.Free() 
    WCatchMgr.tasklist = {}
end 

function WCatchMgr.Over()
    if  WCatchMgr.view then
         WCatchMgr.view:Free()
    end
end

function WCatchMgr.GetWantedCfg(wantedid)
    local item = WCatchMgr.tasklist[wantedid]
    if item then
        return item
    else
        print("wantedid not find.wantedid="..wantedid)
    end
end

function WCatchMgr.ReqCatchInfo(cb)
    Network.Send_A(WPack("want@getInfo"),{}, function ( eventData )
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
            if cb then cb(recvData.data) end
        else
            print("want@getInfo error: "..recvData.data.msg)
        end
    end)
end

