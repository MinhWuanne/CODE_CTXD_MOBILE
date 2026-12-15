--菜单管理
PMenuMgr = PMenuMgr or {}
PMenuMgr.__name = "PMenuMgr"

function PMenuMgr.Init()
    PMenuMgr.view = require ("src.app.prewar.view.PMenuView").new()
end

function PMenuMgr.Start()
end

function PMenuMgr.Free() 
end 

function PMenuMgr.Over()
    PMenuMgr.SetVisible(false)
end

function PMenuMgr.SetVisible(visible)
    if visible == false then
        PCityMgr.ResetInCity()
    end
    PMenuMgr.view:SetVisible(visible)
end

function PMenuMgr.IsVisible()
    return PMenuMgr.view:IsVisible()
end

function PMenuMgr.GetWatchBtn()
    return PMenuMgr.view:GetWatchBtn()
end

function PMenuMgr.HandleWatchTip(state)
    return PMenuMgr.view:HandleWatchTip(state)
end

function PMenuMgr.CheckJSHLTimes()
    if PMenuMgr.view then
        PMenuMgr.view:CheckJSHLTimes()
    end
end

function PMenuMgr.OnTouchCity(cityid,callback)
    PCityMgr.touchCity = cityid
    local pos = PRoadMgr.GetCityPos(cityid)
    PreWarMgr.SetUIVisible(false)
    PViewMgr.MoveTo(pos,false,function()
        PMenuMgr.view:ShowTouch(cityid,pos,function()
            local function Recv(recvdata)
                local result = Network.RecvEvt(recvdata)
                if UserDefine.MsgRecvOK == result.state then
                    if callback then callback() end
                    PMenuMgr.view:UpdateTouch(result)
                end
            end
            Network.Send_A_2(("campWorld@getWorldAreaInfo"), {areaId = cityid}, Recv)
        end)
        PCityMgr.ShowArmysLine(cityid)
    end)
end


