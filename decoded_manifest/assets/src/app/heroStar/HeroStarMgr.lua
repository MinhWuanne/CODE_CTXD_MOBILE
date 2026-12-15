HeroStarMgr = tableEx("HeroStarMgr", HeroStarMgr)

require("src.app.heroStar.ctrl.HeroStarConfig")

function HeroStarMgr.Init()
end

function HeroStarMgr.Free()
end

function HeroStarMgr.Alloc()
	HeroStarMgr.layout = nil
	HeroStarMgr.ui_root = nil
	HeroStarMgr.ui_detail = nil
	--
	HeroStarMgr.heroStarView = nil
	HeroStarMgr.heroStarCtrl = nil
	HeroStarMgr.heroStarDetailCtrl = nil
	HeroStarMgr.heroStarCompCtrl = nil
    --
    HeroStarMgr.heroStarIconCtrl = nil
    HeroStarMgr.heroStarLineCtrl = nil
	--
	HeroStarMgr.CONST_COST = 1 -- 每个将星坑消耗数量
	HeroStarMgr.attrActivateList = {}
end

function HeroStarMgr.Start()
	HeroStarMgr.Alloc()

	HeroStarMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/jiangxinglu.layout")
	HeroStarMgr.ui_root = wolf.UnitUIMgr:GetUINode(HeroStarMgr.layout, "layout_main/root")
	HeroStarMgr.ui_detail = wolf.UnitUIMgr:GetUINode(HeroStarMgr.layout, "layout_detail/root")

	HeroStarMgr.heroStarCtrl = require("src.app.heroStar.ctrl.HeroStarCtrl").new()
    HeroStarMgr.heroStarCtrl:Start()
	HeroStarMgr.heroStarDetailCtrl = require("src.app.heroStar.ctrl.HeroStarDetailCtrl").new()
    HeroStarMgr.heroStarDetailCtrl:Start()
	HeroStarMgr.heroStarCompCtrl = require("src.app.heroStar.ctrl.HeroStarCompCtrl").new()
    HeroStarMgr.heroStarCompCtrl:Start()
    --
    HeroStarMgr.heroStarIconCtrl = require("src.app.heroStar.ctrl.HeroStarIconCtrl").new()
    HeroStarMgr.heroStarIconCtrl:Start()
    HeroStarMgr.heroStarLineCtrl = require("src.app.heroStar.ctrl.HeroStarLineCtrl").new()
    HeroStarMgr.heroStarLineCtrl:Start()
	--
	HeroStarMgr.ShowHeroStarView()
end

function HeroStarMgr.Over()
    if HeroStarMgr.layout then
    	HeroStarMgr.heroStarCtrl:Over()
    	HeroStarMgr.heroStarDetailCtrl:Over()
    	HeroStarMgr.heroStarCompCtrl:Over()
    	HeroStarMgr.heroStarView:Over()
        HeroStarMgr.heroStarIconCtrl:Over()
        HeroStarMgr.heroStarLineCtrl:Over()
        wolf.UnitUIMgr:GetInstance():RemoveUI(HeroStarMgr.layout)
    end
    HeroStarMgr.Alloc()
end

function HeroStarMgr.Intent()
	if HeroStarMgr.heroStarView then
		HeroStarMgr.heroStarView:Intent()
	end
end

function HeroStarMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/jiangxinglu.layout")
    HeroStarMgr.Alloc()
end

function HeroStarMgr.ShowHeroStarView()
    HeroStarMgr.heroStarView = require("src.app.heroStar.view.HeroStarView").new(HeroStarMgr.ui_root)
    HeroStarMgr.heroStarView:Start()
    -- UITitle.SetTitle("HeroStarMgr", "jiangxinglu.layout", 0, "title_heroStarRecord")
end

function HeroStarMgr.ShowHeroStarDetail(section, stage, cnt, callback)
	PageMgr.OpenView("src.app.heroStar.view.HeroStarDetailView", Common.Pack(section, stage, cnt, callback), Common.Pack(HeroStarMgr.ui_detail))
    -- UITitle.SetTitle("HeroStarDetailView", "jiangxinglu.layout", 0, "title_heroStarRecord")
end


---------------------------------------------------------------------------------------

function HeroStarMgr.ActiveStar(sectionId, lv, itemId, callback)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	HeroStarMgr.heroStarDetailCtrl:SetOnePtActivate(sectionId, lv, itemId)
        	HeroStarMgr.heroStarCompCtrl:SetOnePtActivate(sectionId, lv, itemId)
            HeroStarMgr.heroStarCtrl:ResetStarInfo()
        	--
        	if callback then
        		callback()
        	end
        end
	end
	Network.Send_A("heroStar@activateStar", {sectionId = sectionId, lv = lv, itemId = itemId}, Recv)
end

function HeroStarMgr.GetAttrRewards(reset, callback)
	if not reset and 0 ~= #HeroStarMgr.attrActivateList then
    	if callback then
    		callback(HeroStarMgr.attrActivateList)
    	end
	else
		local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	        	HeroStarMgr.attrActivateList = TreasureHallMgr.GetRewards(recv_data.data)
	        	if callback then
	        		callback(HeroStarMgr.attrActivateList)
	        	end
	        end
		end
		Network.Send_A("heroStar@getDeltaInfo", {}, Recv)
	end
end

function HeroStarMgr.RequestActiveAttrComp(section, lv, callback)
    if HeroStarMgr.ActiveAttrInfo then
        local _tActive = string.split(HeroStarMgr.ActiveAttrInfo.activatedDelta, ";")
        local _tUnActive = string.split(HeroStarMgr.ActiveAttrInfo.inactivatedDelta, ";")
        --
        if callback then
            callback(_tActive, _tUnActive)
        end
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                HeroStarMgr.ActiveAttrInfo = recv_data.data
                local _tActive = string.split(recv_data.data.activatedDelta, ";")
                local _tUnActive = string.split(recv_data.data.inactivatedDelta, ";")
                --
                if callback then
                    callback(_tActive, _tUnActive)
                end
            end
        end
        Network.Send_A("heroStar@getLvDeltaInfo", {sectionId = section, lv = lv}, Recv)
    end
end