AstrologyMgr = tableEx("AstrologyMgr", AstrologyMgr)

function AstrologyMgr.Init()
end

function AstrologyMgr.Free()
end

function AstrologyMgr.Alloc()
	AstrologyMgr.layout = nil
	AstrologyMgr.ui_root = nil
	AstrologyMgr.reward_root = nil
	AstrologyMgr.preview_root = nil
    AstrologyMgr.mask = nil
	--
	AstrologyMgr.astrologyView = nil
	AstrologyMgr.astrologyCtrl = nil
	--
	AstrologyMgr.PrayType = 10
end

function AstrologyMgr.Start()
	AstrologyMgr.Alloc()

	AstrologyMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/astrology_platform.layout")
	AstrologyMgr.ui_root = wolf.UnitUIMgr:GetUINode(AstrologyMgr.layout, "layout/root")
	AstrologyMgr.reward_root = wolf.UnitUIMgr:GetUINode(AstrologyMgr.layout, "layout_reward/root")
	AstrologyMgr.preview_root = wolf.UnitUIMgr:GetUINode(AstrologyMgr.layout, "layout_preview/root")
    AstrologyMgr.mask = wolf.UnitUIMgr:GetUINode(AstrologyMgr.layout, "mask")
	--
	AstrologyMgr.astrologyCtrl = require("src.app.astrology.ctrl.AstrologyCtrl").new()
    AstrologyMgr.astrologyCtrl:Start()
    --
    AstrologyMgr.ShowAstrologyView()
end

function AstrologyMgr.Over()
	if AstrologyMgr.astrologyView then
		AstrologyMgr.astrologyView:Over()
		AstrologyMgr.astrologyCtrl:Over()
        wolf.UnitUIMgr:GetInstance():RemoveUI(AstrologyMgr.layout)
	end
	--
	AstrologyMgr.Alloc()
end

function AstrologyMgr.ShowAstrologyView()
	AstrologyMgr.astrologyView = require("src.app.astrology.view.AstrologyView").new(AstrologyMgr.ui_root)
    AstrologyMgr.astrologyView:Start()
    UITitle.SetTitle("AstrologyMgr", "astrology_platform.layout", 3, "title_astrology")
end

function AstrologyMgr.ActivateTouch()
    if AstrologyMgr.mask then
        AstrologyMgr.mask:Hide()
    end
end

function AstrologyMgr.ForbidTouch()
    if AstrologyMgr.mask then
        AstrologyMgr.mask:Show()
    end
end


function AstrologyMgr.DoPray(times, callback)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	AstrologyMgr.astrologyCtrl:SetPrayInfo(AstrologyMgr.PrayType, recv_data.data.pray)
        	--
        	local rewards = recv_data.data.rewardList
        	local isFree = recv_data.data.isFree
        	local diamond = recv_data.data.diamond
        	local quality = 2
        	for _, reward in ipairs(rewards) do
                if reward.type == 60 then
                    reward.quality = 5
                end
        		if reward.quality > quality then
        			quality = reward.quality
        		end
        	end
        	--
        	if callback then
        		callback(rewards, quality-1)
        	end
        else
            print("---------- server error -------------")
            AstrologyMgr.ActivateTouch()
        end
    end
	Network.Send_A("pray@doPray", {type = AstrologyMgr.PrayType, param =0, times = times}, Recv)
end

function AstrologyMgr.RecruitPreview()
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	PageMgr.OpenView("src.app.astrology.view.AstrologyPreview", Common.Pack(recv_data.data), Common.Pack(AstrologyMgr.preview_root))
        end
    end
	Network.Send_A("heroStar@preview", {}, Recv)
end