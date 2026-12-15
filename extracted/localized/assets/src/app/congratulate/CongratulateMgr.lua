CongratulateMgr = tableEx("CongratulateMgr", CongratulateMgr)

function CongratulateMgr.Init()
    -- CongratulateMgr.SchieldStatus = RoleLocalData.GetValueForKey("SHIELD_BARRAGE", "")
    -- if "" == CongratulateMgr.SchieldStatus then
    --     CongratulateMgr.SchieldStatus = 0
    -- else
    --     CongratulateMgr.SchieldStatus = tonumber(CongratulateMgr.SchieldStatus)
    -- end
    --
    CongratulateMgr.congratulateListCtrl = nil
    CongratulateMgr.congratulateListCtrl = require("src.app.congratulate.ctrl.CongratulateListCtrl").new()
    CongratulateMgr.congratulateListCtrl:Start()
    --
    AppUser.AddPush("push@newRedHeroBless", "CongratulateMgr", function(pushData) CongratulateMgr.PushFunc(pushData, "BLESS") end)
    AppUser.AddPush("push@blessAnimation", "CongratulateMgr", function(pushData) CongratulateMgr.PushFunc(pushData, "ANIMATION") end)
end

function CongratulateMgr.Free()
    -- RoleLocalData.SetValueForKey("SHIELD_BARRAGE", tostring(CongratulateMgr.SchieldStatus))
    -- CongratulateMgr.SchieldStatus = 0
    --
    CongratulateMgr.congratulateListCtrl:Over()
    CongratulateMgr.congratulateListCtrl = nil
    --
    AppUser.RemovePush("push@newRedHeroBless", "CongratulateMgr")
    AppUser.RemovePush("push@blessAnimation", "CongratulateMgr")
end

function CongratulateMgr.Alloc()
    CongratulateMgr.layout = nil
    CongratulateMgr.ui_root = nil
    --
    CongratulateMgr.view = nil
    CongratulateMgr.congratulateInfoCtrl = nil
end

function CongratulateMgr.Start(vid)
    CongratulateMgr.Alloc()

    CongratulateMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/congratulate.layout")
    CongratulateMgr.ui_root = wolf.UnitUIMgr:GetUINode(CongratulateMgr.layout, "layout/root")
    --
    CongratulateMgr.congratulateInfoCtrl = require("src.app.congratulate.ctrl.CongratulateInfoCtrl").new()
    CongratulateMgr.congratulateInfoCtrl:Start()
    --
    CongratulateMgr.ShowCongratulateView(vid)
end

function CongratulateMgr.Over()
    if CongratulateMgr.view then
        CongratulateMgr.view:Over()
        CongratulateMgr.congratulateInfoCtrl:Over()
        wolf.UnitUIMgr:GetInstance():RemoveUI(CongratulateMgr.layout)
    end
    CongratulateMgr.Alloc()    
end

function CongratulateMgr.ShowCongratulateView(vid)
    CongratulateMgr.view = require("src.app.congratulate.view.CongratulateView").new(CongratulateMgr.ui_root)
    CongratulateMgr.view:Start(vid)
    UITitle.SetTitle("CongratulateMgr", "congratulate.layout", 0, "title_congratulate")
end

function CongratulateMgr.ShowCongratulateList(visible)
    if not CongratulateMgr.congratulateList and visible then
        CongratulateMgr.congratulateList = require("src.app.congratulate.view.CongratulateListView").new()
        CongratulateMgr.congratulateList:SetParent(TipsMgr.TIPS_ROOT)
        local item = MainUI.GetActivityItem(3001)
        local wPos = item:GetWorldPos()
        CongratulateMgr.congratulateList:SetPos(cc.pSub(TipsMgr.TIPS_ROOT:PosWorld2Local(wPos), item:GetSize()))
    end
    if CongratulateMgr.congratulateList then
        if visible then
            CongratulateMgr.congratulateList:Start()
        else
            CongratulateMgr.congratulateList:Over()
        end
    end 
end

function CongratulateMgr.SetShieldStatus(vid, isOpen, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            CongratulateMgr.congratulateListCtrl:SetBlessStatusByID(vid)
            if callback then
                callback()
            end
        else
        end
    end
    Network.Send_A("bless@setUpBarrage", {blessVid = vid, isOpen = isOpen}, Recv)
end


function CongratulateMgr.DoBless(vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            CongratulateMgr.congratulateListCtrl:SetBlessStatusByID(vid)
            if callback then
                callback()
            end
        else
        end
    end
    Network.Send_A("bless@doBless", {blessVid = vid}, Recv)
end

-- 加入弹幕频道
function CongratulateMgr.JoinChatChannel(channelName, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            print("-- join success --")
            if callback then
                callback()
            end
        else
        end
    end
    Network.Send_A("joinNationReportChatChannel", {channelName = channelName}, Recv)
end
-- 离开弹幕频道
function CongratulateMgr.LeaveChatChannel(channelName)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            print("-- leave success --")
        else
        end
    end
    Network.Send_A("leaveNationReportChatChannel", {channelName = channelName}, Recv)
end

function CongratulateMgr.PushFunc(pushData, tag)
    if "BLESS" == tag then
        local function SetActivity(data)
            local item = MainUI.GetActivityItem(3001)
            if item then
                local btn_active = wolf.UnitUIMgr:GetUINode(item, "item/btn_active")
                local label = wolf.UnitUIMgr:GetUINode(btn_active, "label")
                local label_tip =  wolf.UnitUIMgr:GetUINode(item, "label_tip")
                local img_red = wolf.UnitUIMgr:GetUINode(item, "img_red")
                --
                img_red:SetImageInfo("gonghe_tx_tanhao")
                img_red:SetVisible(data.isFlag)
            else
                print("------------SetActivity------------")
            end
        end
        if pushData.data.isHas then
            local item = MainUI.GetActivityItem(3001)
            if not item then
                local data = {}
                data.update_func = function()
                    SetActivity(pushData.data)
                end
                MainUI.AddActivetyQue(3001, data)
            end
            SetActivity(pushData.data)
        else
            MainUI.RemoveActivety(3001)
        end
    elseif "ANIMATION" == tag then
        TipsMgr.ShowMsgRemind("congratulate_new_red_remind")
    end
end