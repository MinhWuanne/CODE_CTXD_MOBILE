--修改国号
WXgghMgr = WXgghMgr or {}
WXgghMgr.__name = "WXgghMgr"

function WXgghMgr.Init()
	WXgghMgr.maplist = {}
	local texts = {"san_slg_wei","san_slg_shu","san_slg_wu","san_slg_man","san_slg_huang","san_slg_han","san_slg_zheng"," "}
	for i=1,#texts do
		WXgghMgr.maplist[i] = Utils.GetString(texts[i])
	end
end

function WXgghMgr.Start()
end

function WXgghMgr.Over()
end

function WXgghMgr.Free()
	WXgghMgr.maplist = {}
end

function WXgghMgr.InitInfoList(forcelist)
	for k,info in pairs(forcelist) do
		if nil == info.forceName or info.forceName:len() < 1 then
			info.forceName = Utils.GetString(Utils.GetAreaName(info.forceId))
		end

		if WXgghMgr.maplist[info.forceId] ~= info.forceName then
			WXgghMgr.maplist[info.forceId] = Utils.GetString(info.forceName)
			WCityMgr.PushNewNation(info.forceId,info.forceName)
		end
	end
end

function WXgghMgr.GetForceName(owner)
	return WXgghMgr.maplist[owner]
end