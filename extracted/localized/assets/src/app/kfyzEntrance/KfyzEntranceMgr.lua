KfyzEntranceMgr = tableEx("KfyzEntranceMgr", KfyzEntranceMgr)

function KfyzEntranceMgr.Init()
end

function KfyzEntranceMgr.Free()
end

function KfyzEntranceMgr.Alloc()
	KfyzEntranceMgr.layout = nil
	KfyzEntranceMgr.ui_root = nil
	KfyzEntranceMgr.ui_book = nil
	KfyzEntranceMgr.ui_perpare = nil
	--
	KfyzEntranceMgr.needIntent = false -- 是否需要调用Intent方法
	--
	KfyzEntranceMgr.view = nil
	KfyzEntranceMgr.stateCtrl = nil
	--
	KfyzEntranceMgr.lock = false
end

function KfyzEntranceMgr.Start()
	KfyzEntranceMgr.Alloc()
	KfyzEntranceMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/kfyz_entrance.layout")
	KfyzEntranceMgr.ui_root = wolf.UnitUIMgr:GetUINode(KfyzEntranceMgr.layout, "layout/root")
	KfyzEntranceMgr.ui_book = wolf.UnitUIMgr:GetUINode(KfyzEntranceMgr.layout, "layout_book/root")
	KfyzEntranceMgr.ui_perpare = wolf.UnitUIMgr:GetUINode(KfyzEntranceMgr.layout, "layout_prepare/root")
	--
	KfyzEntranceMgr.stateCtrl = require("src.app.kfyzEntrance.ctrl.KfyzStateCtrl").new()
	KfyzEntranceMgr.stateCtrl:Start()
	--
	KfyzEntranceMgr.ShowEntranceView()
end

function KfyzEntranceMgr.Over()
	if KfyzEntranceMgr.view then
		KfyzEntranceMgr.view:Over()
		KfyzEntranceMgr.stateCtrl:Over()
	end
	wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/kfyz_entrance.layout")
	KfyzEntranceMgr.Alloc()
end

function KfyzEntranceMgr.Intent()
	if KfyzEntranceMgr.view then
		KfyzEntranceMgr.view:Intent()
	end
end

function KfyzEntranceMgr.SetIntentFlag(flag)
	KfyzEntranceMgr.needIntent = flag
end

function KfyzEntranceMgr.ShowEntranceView()
	KfyzEntranceMgr.view = require("src.app.kfyzEntrance.view.KfyzEntranceView").new(KfyzEntranceMgr.ui_root)
	KfyzEntranceMgr.view:Start()
    UITitle.SetTitle("KfyzEntranceMgr", "kfyz_entrance.layout", 1, "title_Kuafuyuanzheng")
end

------------------------------------------------------------------------

function KfyzEntranceMgr.RefreshServers(callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	KfyzEntranceMgr.stateCtrl:RefreshStateInfo(recv_data.data)
        	if callback then
        		callback()
        	end
        end
	end
	Network.Send_A("yz@freshServers", {}, Recv)
end

function KfyzEntranceMgr.BookServer(serverId, callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	if callback then
        		callback()
        	end
        end
	end
	Network.Send_A("yz@subscribe", {serverId = serverId}, Recv)
end