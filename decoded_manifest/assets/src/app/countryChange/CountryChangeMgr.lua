CountryChangeMgr = tableEx("CountryChangeMgr")

CountryChangeMgr.nation_type = {WEI = 1, SHU = 2, WU = 3}

function CountryChangeMgr.Init()
end

function CountryChangeMgr.Free()
end

function CountryChangeMgr.Start()
    CountryChangeMgr.view = require("src.app.countryChange.view.CountryChangeView").new()
    CountryChangeMgr.view:Start()
    --
    UITitle.SetTitle("CountryChangeMgr", "country_select.layout", 0, "title_country_select")
    UITitle.HideCoin()
    UITitle.HideOnlyBG()
    -- UITitle.HideBack()

    local function BackCallfunc()
        if PageMgr.IsViewOpened("CountryChangeConfirmView") then
            PageMgr.CloseView()
            -- UITitle.HideBack()
            CountryChangeMgr.view:SetCountryVisible(true)
        else
            PageMgr.CloseMgr()
        end
    end
    UITitle.SetTitleUIBack(BackCallfunc)
end

function CountryChangeMgr.Over()
    if CountryChangeMgr.view then
        CountryChangeMgr.view:Over()
        CountryChangeMgr.view = nil
    end
end

function CountryChangeMgr.SetRoleForceId(id)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --更换国家 退出登陆
            WViewMgr.ClearCameraPosRecord()
            SdkMgr.CallLoginOut()   
        else
            print(recv_data.data.msg)
        end
    end
    Network.Send_A("player@changeKingdom", {toForceId = id}, Recv)
end