KirinCourtMgr = tableEx("KirinCourtMgr",KirinCourtMgr)

function KirinCourtMgr.Init( )
	KirinCourtMgr.dataMgr = nil
	KirinCourtMgr.view = nil
	KirinCourtMgr.queMgr = require "src.app.kirinCourt.model.KirinCourtNetWorkQue"
end

function KirinCourtMgr.Free( )
	KirinCourtMgr.dataMgr = nil
	if KirinCourtMgr.view then
		KirinCourtMgr.view:Destory()
	end
	KirinCourtMgr.view = nil
	KirinCourtMgr.queMgr.Clear()
	KirinCourtMgr.queMgr = nil
end

function KirinCourtMgr.Start( )
	KirinCourtMgr.dataMgr = require("src.app.kirinCourt.model.KirinCourtData").new()
	KirinCourtMgr.view = require("src.app.kirinCourt.view.KirinCourtView").new()
	KirinCourtMgr.networkQueue,KirinCourtMgr.netId = KirinCourtMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("KirinCourtMgr","kirin_court.layout",1,"kirin_court")
	KirinCourtMgr.LoadView()
end

function KirinCourtMgr.Over( )
	if KirinCourtMgr.view then
		KirinCourtMgr.view:Destory()
	end
	KirinCourtMgr.view = nil
	KirinCourtMgr.dataMgr = nil
    KirinCourtMgr.networkQueue = KirinCourtMgr.queMgr.ClearNetWorkQue()
    KirinCourtMgr.netId = -1
end

function KirinCourtMgr.LoadView( )
	KirinCourtMgr.networkQueue[#KirinCourtMgr.networkQueue + 1] = KirinCourtMgr.TryToShowView
	KirinCourtMgr.dataMgr:LoadListDatas(KirinCourtMgr.netId)
end

function KirinCourtMgr.TryToShowView( )
	local viewDatas = KirinCourtMgr.dataMgr:GetListDatas()
	if viewDatas then

		KirinCourtMgr.view:RefreshView(viewDatas)
		GuideMgr.CheckShow()
	end
end

function KirinCourtMgr.GetDataByIdx( idx )
	return KirinCourtMgr.dataMgr:GetListDataByIndex(idx)
end

function KirinCourtMgr.TryToGetDetailInfo( type )
	local requestData = {name = "getSpecifiedInfo", ["type"] = type}
	KirinCourtMgr.dataMgr:SetRequestParams(requestData)
	KirinCourtMgr.networkQueue[#KirinCourtMgr.networkQueue + 1] = KirinCourtMgr.ShowDetail
	KirinCourtMgr.dataMgr:RequestSpecifiedInfo(KirinCourtMgr.netId)
end

function KirinCourtMgr.ShowDetail( )
	local data = KirinCourtMgr.dataMgr:GetSpecifiedData()
	if data then
		KirinCourtMgr.view:ShowDetailView(data)
	end
end

function KirinCourtMgr.EneterDevelopByVid( vid )
	PageMgr.OpenMgr("ChariotDevelopMgr",{vid})
end

function KirinCourtMgr.NetWorkDidEnd( net_id )
	if net_id ~= KirinCourtMgr.netId then
		return
	end
	if KirinCourtMgr.networkQueue[1] then
        local operate = KirinCourtMgr.networkQueue[1]
        table.remove(KirinCourtMgr.networkQueue,1)
        operate()
    end
end
