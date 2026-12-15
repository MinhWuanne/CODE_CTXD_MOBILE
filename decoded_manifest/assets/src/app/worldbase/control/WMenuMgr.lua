--菜单管理
WMenuMgr = WMenuMgr or {}
WMenuMgr.__name = "WMenuMgr"

function WMenuMgr.Init()
    WMenuMgr.view = require ("src.app.worldbase.view.WMenuView").new()
end

function WMenuMgr.Start()
end

function WMenuMgr.Free() 
end 

function WMenuMgr.Over()
    WMenuMgr.SetVisible(false)
end

function WMenuMgr.SetVisible(visible)
    WMenuMgr.view:SetVisible(visible)
end

function WMenuMgr.IsVisible()
    return WMenuMgr.view:IsVisible()
end

function WMenuMgr.GetWatchBtn()
    return WMenuMgr.view:GetWatchBtn()
end

function WMenuMgr.HandleWatchTip(state)
    return WMenuMgr.view:HandleWatchTip(state)
end

function WMenuMgr.CheckJSHLTimes()
    if WMenuMgr.view then
        WMenuMgr.view:CheckJSHLTimes()
    end
end

function WMenuMgr.OnTouchCity(cityid,callback,just_update)
    if just_update then
        local function Recv(recvdata)
            local result = Network.RecvEvt(recvdata)
            if UserDefine.MsgRecvOK == result.state then
                if callback then callback() end
                WMenuMgr.view:UpdateTouch(result)
            end
        end
        Network.Send_A_2(WPack("getWorldAreaInfo"), {areaId = cityid}, Recv)
        return
    end

    local pos = WRoadMgr.GetCityPos(cityid)
    WorldMgr.SetUIVisible(false)
    WViewMgr.MoveTo(pos,false,function()
        WMenuMgr.view:ShowTouch(cityid,pos,function()
            local function Recv(recvdata)
                local result = Network.RecvEvt(recvdata)
                if UserDefine.MsgRecvOK == result.state then
                    if callback then callback() end
                    WMenuMgr.view:UpdateTouch(result)
                end
            end
            Network.Send_A_2(WPack("getWorldAreaInfo"), {areaId = cityid}, Recv)
        end)
        WCityMgr.ShowArmysLine(cityid)
    end)
end

--使用军令
function WMenuMgr.UseToken(tp,cityid,callback)
    local function Recv(recvdata)
        local result = Network.RecvEvt(recvdata)
        if UserDefine.MsgRecvOK == result.state then
            MessageInfo.ShowMsgNormal("world_order_15")
           if callback then callback() end
        else
            if result.data then
                MessageInfo.ShowMsgNormal(result.data)
            end
        end
    end
    Network.Send_A_2(WPack("token@useToken"), {areaId = cityid,tokenType = tp}, Recv)
end

