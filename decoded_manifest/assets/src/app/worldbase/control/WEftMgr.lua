--特效
WEftMgr = WEftMgr or {}
WEftMgr.__name = "WEftMgr"

function WEftMgr.Init()
	WEftMgr.live = false
end

function WEftMgr.Start()
	WEftMgr.live = true
	WEftMgr.list = {bird = {},boat = {},air = {}}
end

function WEftMgr.Over()
	WEftMgr.live = false
	WEftMgr.FreeEftList()
end

function WEftMgr.Free()
	WEftMgr.FreeEftList()
	WEftMgr.live = false
end

function WEftMgr.InitEftList()
	WEftMgr.FreeEftList()
	--鸟
	for k,v in pairs(WorldCfg.Bird) do
		WEftMgr.list.bird[k] = WEftModel.new(WEftModel.BIRD,v)
	end 
	--船
	for k,v in pairs(WorldCfg.Boat) do
		WEftMgr.list.boat[k] = WEftModel.new(WEftModel.BOAT,v)
	end 
	--云
	for k,v in pairs(WorldCfg.Air) do
		WEftMgr.list.air[k]  = WEftModel.new(WEftModel.AIR,v)
	end 
end


function WEftMgr.UpdatePos()
	if WEftMgr.live == false then return end
	for k,list in pairs(WEftMgr.list) do
		for k,wmodel in pairs(list) do
			wmodel:UpdatePos()
		end
	end
end

function WEftMgr.FreeEftList()
	if WEftMgr.list then
		for k,list in pairs(WEftMgr.list) do
			for k,wmodel in pairs(list) do
				wmodel:Free()
			end
		end
	end
	WEftMgr.list = {bird = {},boat = {},air = {}}
end

