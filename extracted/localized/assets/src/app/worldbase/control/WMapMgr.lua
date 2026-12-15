--世界地图管理
WMapMgr = class("WMapMgr")
WMapMgr.__name = "WMapMgr"

--地图布局规则(左下角为原点)
WMapMgr.MapSW   = 7800             --地图总宽
WMapMgr.MapSH   = 5120 			   --地图总高

WMapMgr.MapW    = 1024             --地图宽
WMapMgr.MapH    = 1024 			   --地图高

WMapMgr.MapNum    = 40 			   --地图个数
WMapMgr.MapXCnt   = 8              --地图宽个数
WMapMgr.MapYCnt   = 5              --地图高个数

--优先加载主城资源(魏-蜀-吴)
WMapMgr.preload = {
    [1] = {4,5,6,12,13,14},
    [2] = {17,18,25,26,33,34},
    [3] = {31,32,39,40},
}

WMapMgr.mappath = "Data/Game/Map/World/"

function WMapMgr.Init()
	WMapMgr.mapfile = {}
	for mapid=1,WMapMgr.MapNum do
		WMapMgr.mapfile[mapid] = "0_" .. string.format("%02d", mapid) .. ".jpg"
	end
    WMapMgr.maplist = {}
    WMapMgr.mapsize = {w = WMapMgr.MapSW, h = WMapMgr.MapSH}
end

function WMapMgr.Free()
	WMapMgr.FreeNode()
	WMapMgr.mapfile = {}
end

function WMapMgr.Start()
end

function WMapMgr.Over()
	WMapMgr.FreeNode()
end

function WMapMgr.Intent()
    WMapMgr.CheckMap()
end

function WMapMgr.CheckMap()
    WPrint("XP:WMapMgr:Intent-WMapMgr.maplist:"..table.nums(WMapMgr.maplist))
    if table.nums(WMapMgr.maplist) ~= (WMapMgr.MapNum + 1) then 
        WPrint("XP:WMapMgr: map res fix")
        WMmMgr.RestoreWldUI()
    else
        WPrint("XP:WMapMgr: map res ok")
    end
end

function WMapMgr.FreeNode()
    if WMapMgr.maplist then
        for k,mapnode in pairs(WMapMgr.maplist) do
            mapnode:LeaveParent()
            mapnode:UnActive()
        end
    end
    WMapMgr.maplist = {}
    WPrint("XP:WMapMgr:FreeNode-WMapMgr.maplist:"..table.nums(WMapMgr.maplist))
end

function WMapMgr.RestoreRes()
    WMapMgr._AddMapBg()
    for mapid, file in ipairs(WMapMgr.mapfile) do
        if WMapMgr.maplist[mapid] == nil then
            WMapMgr._AddMapPic(mapid)
        end
    end
    WPrint("XP:WMapMgr:RestoreRes--WMapMgr.maplist:"..table.nums(WMapMgr.maplist))
end

function WMapMgr.LoadRes()
    WMapMgr.FreeNode()
    WMapMgr._AddMapBg()
    local myorder  = WMapMgr.preload[PlayerData.force]
    for idx, mapid in pairs(myorder) do
        WMapMgr._AddMapPic(mapid)
    end

    for mapid, file in ipairs(WMapMgr.mapfile) do
        if WMapMgr.maplist[mapid] == nil then
            WMapMgr._AddMapPic(mapid)
        end
    end
    WPrint("XP:WMapMgr:LoadingScene-Loading Map:"..table.nums(WMapMgr.maplist))
end

function WMapMgr.FreeRes()
    local list = {}
    local records = WMapMgr._GetFirstLoadMaps()
    for mapid,mapnode in pairs(WMapMgr.maplist) do
        if records[mapid] == nil then
            mapnode:LeaveParent()
            mapnode:UnActive()
            list[mapid] = true
        end
    end
    for mapid, value in pairs(list) do
        WMapMgr.maplist[mapid] = nil
    end
    WPrint("XP:WMapMgr:FreeRes--WMapMgr.maplist:"..table.nums(WMapMgr.maplist))
end

--计算优先加载点的图片列表
function WMapMgr._GetFirstLoadMaps()
    local record  = {}
    for mapid = 1, WMapMgr.MapNum do
        local pos    = WMapMgr._GetMapPos(mapid)
        local rect   = {}
        rect.x       = pos.x 
        rect.y       = pos.y - WMapMgr.MapW
        rect.width   = WMapMgr.MapW
        rect.height  = WMapMgr.MapH
        if WViewMgr.IsRectInScreen(rect) == true then
            record[mapid] = true
        end
    end
    return record
end

function WMapMgr._GetMapPos(mapid)
	local row = WMapMgr.MapYCnt - math.floor((mapid - 1)/WMapMgr.MapXCnt)    
	local col = math.mod((mapid - 1),WMapMgr.MapXCnt)
	return cc.p(col* WMapMgr.MapW,row*WMapMgr.MapH)
end

function WMapMgr._AddMapBg()
    local mapbg = display.newFrame()
    mapbg:NotReleaseByParent()
    mapbg:SetImage("Data/Game/Map/mini_map.jpg", false)
    mapbg:SetAnchorPoint(cc.p(0, 0))
    mapbg:SetLocalPos(cc.p(0, 0))
    mapbg:SetLocalScale(7.64)
    mapbg:SetRenderLayer(0)
    WViewMgr.MapNd:AddChild(mapbg)
    WMapMgr.maplist[41] = mapbg
end

function WMapMgr._AddMapPic(mapid)
    local map = display.newFrame()
    map:NotReleaseByParent()
    map:SetLocalPos(WMapMgr._GetMapPos(mapid))
    map:SetImageAsync(WMapMgr.mappath ..WMapMgr.mapfile[mapid])
    map:SetAnchorPoint(cc.p(0, 1))
    map:SetRenderLayer(1)
    WViewMgr.MapNd:AddChild(map)
    WMapMgr.maplist[mapid] = map
end
