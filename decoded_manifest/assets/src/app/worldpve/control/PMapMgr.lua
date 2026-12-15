--世界地图管理
PMapMgr = class("PMapMgr")
PMapMgr.__name = "PMapMgr"

--地图布局规则(左下角为原点)
PMapMgr.MapSW   = 0                --地图总宽
PMapMgr.MapSH   = 0                --地图总高

PMapMgr.MapW    = 1024             --地图宽
PMapMgr.MapH    = 1024             --地图高

PMapMgr.MapNum    = 0              --地图个数
PMapMgr.MapXCnt   = 0              --地图宽个数
PMapMgr.MapYCnt   = 0              --地图高个数

function PMapMgr.Init()
    PMapMgr.MapSW     = 2000
    PMapMgr.MapSH     = 1200
    PMapMgr.MapNum    = 4             
    PMapMgr.MapXCnt   = 2             
    PMapMgr.MapYCnt   = 2         

    PMapMgr.mapfile = {}
    for idx=1,PMapMgr.MapNum do
        PMapMgr.mapfile[idx] = "0_" .. string.format("%02d", idx) .. ".jpg"
    end
    PMapMgr.maplist = {}
    PMapMgr.mapsize = {w = PMapMgr.MapSW, h = PMapMgr.MapSH}

    print("mapfile") print(PMapMgr.mapfile)
end

function PMapMgr.Free()
    PMapMgr.FreeNode()
    PMapMgr.mapfile = {}
end

function PMapMgr.Start()
    PMapMgr.records = {}
end

function PMapMgr.Over()
    PMapMgr.records = {}
    PMapMgr.FreeNode()
end

function PMapMgr.Intent()
    if table.nums(PMapMgr.maplist) ~= PMapMgr.MapNum then 
        print("XP: map res fix")
        PMmMgr.RestoreWldUI()
    else
        print("XP: map res ok")
    end
end

function PMapMgr.FreeNode()
    if PMapMgr.maplist then
        for k,mapnode in pairs(PMapMgr.maplist) do
            mapnode:LeaveParent()
            mapnode:UnActive()
        end
    end
    PMapMgr.maplist = {}
end

function PMapMgr.LoadRes()
    local mappath = "Data/Game/Map/campaign1/"
    for idx, file in ipairs(PMapMgr.mapfile) do
        local map = display.newFrame()
        map:NotReleaseByParent()
        map:SetLocalPos(PMapMgr._GetMapPos(idx))
        map:SetImageAsync(mappath .. file)
        map:SetAnchorPoint(cc.p(0, 1))
        map:SetRenderLayer(1)
        PViewMgr.MapNd:AddChild(map)
        PMapMgr.maplist[idx] = map
    end
end

function PMapMgr._GetMapPos(idx)
    local row = PMapMgr.MapYCnt - math.floor((idx - 1)/PMapMgr.MapXCnt)    
    local col = math.mod((idx - 1),PMapMgr.MapXCnt)
    return cc.p(col* PMapMgr.MapW,row*PMapMgr.MapH)
end

