--管理世界副本（世界，战役，跨服，远征,1v1）
WGroup_NIL = 0
WGroup_WLD = 1 
WGroup_CRS = 2
WGroup_EPT = 3
WGroup_PVE = 4
WGroup_CFT = 5

WGroupMgr = WGroupMgr or {}

function WGroupMgr.Init()
	WPoolMgr.Init()
	WMiniMgr.Init()
	WArrowMgr.Init()
	WGroupMgr.tp = WGroupMgr.NIL
end

function WGroupMgr.Free()
	if WGroupMgr.live == true then
		 WGroupMgr.Over()
	end
	WArrowMgr.Free()
	WMiniMgr.Free()
	WPoolMgr.Free()
	WGroupMgr.tp = WGroupMgr.NIL
end

function WGroupMgr.Start(tp)
	WGroupMgr.live = true
	WPoolMgr.Start()
	WMiniMgr.Start()
	WArrowMgr.Start()
	WGroupMgr.tp = tp
end

function WGroupMgr.Over()
	WGroupMgr.live = false
	WMiniMgr.Over()
	WPoolMgr.Over()
	WArrowMgr.Over()
end

function WGroupMgr.GetType()
	return WGroupMgr.tp 
end

function WGroupMgr.IsInWld()
	return WGroupMgr.tp == WGroup_WLD
end

function WGroupMgr.IsInCrs()
	return WGroupMgr.tp == WGroup_CRS
end

function WGroupMgr.IsInEpt()
	return WGroupMgr.tp == WGroup_EPT
end

function WGroupMgr.IsInPVE()
	return WGroupMgr.tp == WGroup_PVE
end

--是否是1v1
function WGroupMgr.IsInCFT()
	return WGroupMgr.tp == WGroup_CFT
end

function WGroupMgr.IsInWldOrEpt()
	return WGroupMgr.tp == WGroup_WLD or WGroupMgr.tp == WGroup_EPT
end

function WGroupMgr.IsInWldOrCrs()
	return WGroupMgr.tp == WGroup_WLD or 
			WGroupMgr.tp == WGroup_CRS or
			 WGroupMgr.tp == WGroup_EPT or
			  WGroupMgr.tp == WGroup_CFT
end

function WGroupMgr.JumpToCity(cityId)
	if WGroupMgr.tp == WGroup_WLD then
		WorldMgr.JumpToCity(cityId)
	elseif WGroupMgr.tp == WGroup_CRS then
		CrossMgr.JumpToCity(cityId)
	elseif WGroupMgr.tp  == WGroup_EPT then
		EptMgr.JumpToCity(cityId)
	elseif WGroupMgr.tp  == WGroup_CFT then 
		CFTMgr.JumpToCity(cityId)
	end
end

function WGroupMgr.LeaveWldGroup()
	if WGroupMgr.tp == WGroup_WLD then
		RMsgMgr.LeaveWldGroup()
	elseif WGroupMgr.tp == WGroup_CRS then
		CMsgMgr.LeaveWldGroup()
	elseif WGroupMgr.tp == WGroup_EPT then
		EMsgMgr.LeaveWldGroup()
	elseif WGroupMgr.tp == WGroup_CFT then
		
	end
end

function WGroupMgr.ReConnect()
	if WGroupMgr.tp == WGroup_WLD then
		RMsgMgr.ReConnect()
	elseif WGroupMgr.tp == WGroup_CRS then
		CMsgMgr.ReConnect()
	elseif WGroupMgr.tp == WGroup_EPT then
		RMsgMgr.ReConnect()
	elseif WGroupMgr.tp == WGroup_CFT then
		CFTMsgMgr.ReConnect()
	end
end