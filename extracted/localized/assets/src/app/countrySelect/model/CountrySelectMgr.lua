CountrySelectMgr = tableEx("CountrySelectMgr")

CountrySelectMgr.force_list = {}
CountrySelectMgr.random_reward = {}
CountrySelectMgr.random_force = nil

CountrySelectMgr.isSelView = false
CountrySelectMgr.current_select  = 4 --默认选择的是随机

-- CountrySelectMgr.nation_status = {Common = 0, Select = 1, Full = 2}
CountrySelectMgr.nation_status = {Common = 0, Full = 1}
CountrySelectMgr.nation_select = {WEI = 0, SHU = 1, WU = 2, RANDOM = 3}
--
CountrySelectMgr.GutID = {"11954", "11955", "11956"}

function CountrySelectMgr.Init()
end

function CountrySelectMgr.Free()
end

function CountrySelectMgr.Start()
    -- 埋点
    CountrySelectMgr.GetCanChooseForceInfo()
end

function CountrySelectMgr.ShowView()
    CountrySelectMgr.view = require("src.app.countrySelect.view.CountrySelectView").new()
    CountrySelectMgr.view:Start()
    --
    UITitle.SetTitle("CountrySelectMgr", "country_select.layout", 2, "title_country_select")
    UITitle.HideCoin()
    UITitle.HideOnlyBG()
    UITitle.HideBack()

    local function BackCallfunc()
        if PageMgr.IsViewOpened("CountryConfirmView") then
            PageMgr.CloseView()
            UITitle.HideBack()
            CountrySelectMgr.view:SetCountryVisible(true)
        else
            PageMgr.BackScene()
        end
    end
    UITitle.SetTitleUIBack(BackCallfunc)
end

function CountrySelectMgr.ShowOnlyTitleBack()
end

function CountrySelectMgr.Over()
    CountrySelectMgr.force_list = {}
    CountrySelectMgr.random_reward = {}
    CountrySelectMgr.random_force = nil
    --
    if CountrySelectMgr.view then
        CountrySelectMgr.view:Over()
        CountrySelectMgr.view = nil
    end
end

--获得数据的接口
function CountrySelectMgr.GetCanChooseForceInfo()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            CountrySelectMgr.random_reward = recv_data.data.randomReward
            CountrySelectMgr.force_list = recv_data.data.forceList
            CountrySelectMgr.random_force = recv_data.data.randomForce
            CountrySelectMgr.ShowView()
        else            
        end
    end

    local net_msg = {}
    Network.Send_A("getCanChooseForceInfo", net_msg, Recv)
end

function CountrySelectMgr.SetRoleForceId(id, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
            TrackerMgr.SendUserEvent( TrackerMgr.UserEventKey.CountrySelectWhat )
        else
            print(recv_data.data.msg)
        end
    end
    Network.Send_A("setRoleForce", {forceId = id}, Recv)
    TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueSelectForce)
end

function CountrySelectMgr.GetRoleInfo(player_id)
    PlayerData.id = player_id

    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            PlayerData.Init(recv_data["data"])
            --
            ValueModify.Init(recv_data["data"]["updateData"])
            --
            ValueConst.Init(recv_data["data"]["constantsData"])
            --
            UnLockMgr.InitList(recv_data["data"]["funcList"])
            --
            SdkMgr.SetPayInfos(recv_data["data"]["payInfos"])
            --
            -- SdkMgr.CallSubmitData("enterServer")
            --
            local loginday = recv_data["data"]["loginDays"]
            if ProductLine.useEfun == true and loginday ~= nil then
                if loginday > 0 then
                    TrackerMgr.SendEfunTrace(TrackerMgr.UserEventKey.LoginDay,loginday)
                end
            end
            
            if nil == ClientLocalData.UserInfo["auto_play_voice"] then
                ChatMgr.auto_play_voice = PlayerData.player_lv >= 13
            end
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ChangeRoleName)--印尼创角统计
            SdkMgr.CheckPayStore()
            WorldMgr.SetFromLogin(true)
            --进入世界前显示登录后的广告
            SdkMgr.CallAddWall(false,function()
                PageMgr.EnterScene("WorldScene")
            end)
        else
            print(recv_data.data.msg)
        end
    end

    local net_msg = {}
    -- net_msg["playerId"] = player_id
    Network.Send_A("getRoleInfo", net_msg, Recv)
end
