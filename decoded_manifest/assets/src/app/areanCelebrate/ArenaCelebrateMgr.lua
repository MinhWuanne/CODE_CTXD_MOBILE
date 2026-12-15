ArenaCelebrateMgr = tableEx("ArenaCelebrateMgr", ArenaCelebrateMgr)

function ArenaCelebrateMgr.Init()
    ArenaCelebrateMgr.TOASTLIST = {}
    AppUser.AddPush("cross@push@toast", "ArenaCelebrateMgr", function(pushData)
        table.insert(ArenaCelebrateMgr.TOASTLIST, pushData.data)
    end)
    AppUser.AddPush("push@celebrationEnd", "ArenaCelebrateMgr", function(pushData) ArenaCelebrateMgr.PushFunc(pushData) end)
end

function ArenaCelebrateMgr.Free()
    AppUser.RemovePush("cross@push@toast", "ArenaCelebrateMgr")
    AppUser.RemovePush("push@celebrationEnd", "ArenaCelebrateMgr")
    ArenaCelebrateMgr.TOASLIST = {}
end

function ArenaCelebrateMgr.Alloc()
    ArenaCelebrateMgr.layout = nil
    ArenaCelebrateMgr.ui_root = nil
    ArenaCelebrateMgr.ui_detail = nil
    ArenaCelebrateMgr.ui_rank = nil
    ArenaCelebrateMgr.ui_reward = nil
    --
    ArenaCelebrateMgr.sixteenCtrl = nil
    ArenaCelebrateMgr.celebrateCtrl = nil
    ArenaCelebrateMgr.buzzRewardCtrl = nil
    --
    ArenaCelebrateMgr.celebrateView = nil
end

function ArenaCelebrateMgr.Start()
    ArenaCelebrateMgr.Alloc()
    ArenaCelebrateMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/arenaCelebrate.layout")
    ArenaCelebrateMgr.ui_root = wolf.UnitUIMgr:GetUINode(ArenaCelebrateMgr.layout, "layout_main/root")
    ArenaCelebrateMgr.ui_detail = wolf.UnitUIMgr:GetUINode(ArenaCelebrateMgr.layout, "layout_detail/root")
    ArenaCelebrateMgr.ui_rank = wolf.UnitUIMgr:GetUINode(ArenaCelebrateMgr.layout, "layout_rank/root")
    ArenaCelebrateMgr.ui_reward = wolf.UnitUIMgr:GetUINode(ArenaCelebrateMgr.layout, "layout_reward/root")
    --
    ArenaCelebrateMgr.sixteenCtrl = require("src.app.areanCelebrate.ctrl.ArenaSixteenCtrl").new()
    ArenaCelebrateMgr.sixteenCtrl:Start()
    ArenaCelebrateMgr.celebrateCtrl = require("src.app.areanCelebrate.ctrl.ArenaCelebrateCtrl").new()
    ArenaCelebrateMgr.celebrateCtrl:Start()
    ArenaCelebrateMgr.buzzRewardCtrl = require("src.app.areanCelebrate.ctrl.ArenaBuzzRewardCtrl").new()
    ArenaCelebrateMgr.buzzRewardCtrl:Start()
    --
    ArenaCelebrateMgr.ShowCelebrateView()
end

function ArenaCelebrateMgr.Over()
    if ArenaCelebrateMgr.celebrateView then
        ArenaCelebrateMgr.celebrateView:Over()
        --
        ArenaCelebrateMgr.sixteenCtrl:Over()
        ArenaCelebrateMgr.celebrateCtrl:Over()
        ArenaCelebrateMgr.buzzRewardCtrl:Over()
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/arenaCelebrate.layout")
        --
        ArenaCelebrateMgr.Alloc()
    end
end

function ArenaCelebrateMgr.Intent()
    if ArenaCelebrateMgr.celebrateView then
        ArenaCelebrateMgr.celebrateView:Intent()
    end
end

function ArenaCelebrateMgr.ShowCelebrateView()
    ArenaCelebrateMgr.celebrateView = require("src.app.areanCelebrate.view.ArenaCelebrateView").new(ArenaCelebrateMgr.ui_root)
    ArenaCelebrateMgr.celebrateView:Start()
    -- UITitle.SetTitle("ArenaCelebrateMgr", "arenaCelebrate.layout", 0, "title_arenaCelebrate")
end

function ArenaCelebrateMgr.ShowCelebrateDetailView(id, backFunc)
    PageMgr.OpenView("src.app.areanCelebrate.view.ArenaCelebrateDetailView", Common.Pack(id, backFunc), Common.Pack(ArenaCelebrateMgr.ui_detail))
    -- UITitle.SetTitle("ArenaCelebrateDetailView", "arenaCelebrate.layout", 0, "title_arenaCelebrate")
end

----------------------------------------------

function ArenaCelebrateMgr.ToastWine(uniqueId, num, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.ShowRewards(recv_data.data)
            if callback then
                callback(recv_data.data)
            end
        end
    end    
    Network.Send_A("celebration@toast", {uniqueId = uniqueId, num = num}, Recv)
end

function ArenaCelebrateMgr.GetBuzzRank(uid, from, to, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback(recv_data.data.rankList)
            end
        end
    end    
    Network.Send_A("rank@times", {teToastedUid = uid, fromRank = from, toRank = to}, Recv)
end

function ArenaCelebrateMgr.GetBuyTimes(itemId, callback)
    -- if not ArenaCelebrateMgr.buyTimes then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                ArenaCelebrateMgr.buyTimes = recv_data.data.buyNum
                if callback then
                    callback(ArenaCelebrateMgr.buyTimes)
                end
            end
        end    
        Network.Send_A("celebration@getBuyTimes", {itemId = itemId}, Recv)
    -- else
    --     if callback then
    --         callback(ArenaCelebrateMgr.buyTimes)
    --     end
    -- end
end


function ArenaCelebrateMgr.PushFunc(pushData)
    MainUI.RemoveActivety(2050)
end