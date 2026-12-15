DecoSetsMgr = tableEx("DecoSetsMgr", DecoSetsMgr)

function DecoSetsMgr.Init()
end

function DecoSetsMgr.Free()
end

function DecoSetsMgr.Alloc()
	DecoSetsMgr.layout = nil
	DecoSetsMgr.ui_root = nil
	DecoSetsMgr.ui_various = nil
	--
	DecoSetsMgr.heroCtrl = nil
	DecoSetsMgr.decoListCtrl = nil
	DecoSetsMgr.decoSetsCtrl = nil
	DecoSetsMgr.view = nil
end

function DecoSetsMgr.Start(heroVid)
	DecoSetsMgr.Alloc()
	DecoSetsMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/deco_manager.layout")
	DecoSetsMgr.ui_root = wolf.UnitUIMgr:GetUINode(DecoSetsMgr.layout, "layout/root")
	DecoSetsMgr.ui_various = wolf.UnitUIMgr:GetUINode(DecoSetsMgr.layout, "layout_deco_various/root")
	--
	DecoSetsMgr.heroCtrl = require("src.app.hero.ctrl.HeroCtrl").new()
    DecoSetsMgr.heroCtrl:Start()
    DecoSetsMgr.decoListCtrl = require("src.app.suits.ctrl.SuitsDecoListCtrl").new()
    DecoSetsMgr.decoListCtrl:Start()
    DecoSetsMgr.decoSetsCtrl = require("src.app.decoSetsManager.ctrl.DecoSetsCtrl").new()
    DecoSetsMgr.decoSetsCtrl:Start()
	--
	DecoSetsMgr.ShowDcoSetsView(heroVid)
end

function DecoSetsMgr.Over()
	if DecoSetsMgr.view then
		DecoSetsMgr.heroCtrl:Over()
		DecoSetsMgr.decoListCtrl:Over()
		DecoSetsMgr.decoSetsCtrl:Over()
		DecoSetsMgr.view:Over()
	end
	wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/deco_manager.layout")
	DecoSetsMgr.Alloc()
end

function DecoSetsMgr.ShowDcoSetsView(heroVid)
	DecoSetsMgr.view = require("src.app.decoSetsManager.view.DecoSetsView").new(DecoSetsMgr.ui_root)
	DecoSetsMgr.view:Start(heroVid)
    UITitle.SetTitle("DecoSetsMgr", "deco_manager.layout", 0, "title_decoManager")
end

-------------------------------------------------

function DecoSetsMgr.SwitchDeco(sHeroVid, dHeroVid, pos, callback)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        else  
        end
	end
	Network.Send_A("set@switchDecoration", {sHeroVid = sHeroVid, dHeroVid = dHeroVid, position = pos}, Recv)
end