--MINI地图显示
WMiniMgr = WMiniMgr or {}
WMiniMgr.__name = "WMiniMgr"
WMiniMgr.Parm = {
   W = 260,H = 170,
   --1.魏 2.蜀 3.吴 4.蛮 5.黄
   Color = {"55,125,189,153","255,21,32,120","101,209,32,140","108,75,145,102","227,161,5,102","55,125,189,153","55,125,189,153","16,16,16,120"}
}
WMiniMgr.NaxId = 629


--世界坐标转小地图坐标
local function WpostoMpos(pos)
   return cc.p(pos.x / 30, pos.y / 30.117)
end

local function GetMZForce(cityid,ower)
    if cityid == 370 then
        return 2
    end
    if cityid == 270 then
        return 1
    end
    if cityid == 170 then
        return 0
    end
    return ower
end

function WMiniMgr.Init()
    --选中的部队
    WMiniMgr.armyuid  = nil
    --折线列表
    WMiniMgr.linelist = {}
    --部队标记
    WMiniMgr.armylist = {}
    --国家任务-天降祥瑞
    WMiniMgr.tjxrlist = {}
    --迷雾列表
    WMiniMgr.foglist  = {}
    --迷雾战斗
    WMiniMgr.mwzlist  = {}
    --城市颜色
    WMiniMgr.map_citycolor = {}
    --城市颜色
    WMiniMgr.citycolor= {}
    --是否激活
    WMiniMgr.isactive = false
    --护送战车
    WMiniMgr.hszcmark = nil
    --护送目标
    WMiniMgr.hsmbmark = nil
   
    --初始化UI
    WMiniMgr.RT_VIEW = wolf.UnitUIMgr:GetUINode(MainUI.GetMiniMap(), "mini_map")
    WMiniMgr.RT_RECT = wolf.UnitUIMgr:GetUINode(MainUI.GetMiniMap(), "mini_rect")
    WMiniMgr.node_minimap = WMiniMgr.RT_VIEW:GetAreaNode()
    WMiniMgr.node_minimap:SetCreateRenderLayer(true)
    --绘图
    WMiniMgr.MC_ROOT = display.newDisplayTexture()
    WMiniMgr.MC_ROOT:NotReleaseByParent()
    WMiniMgr.MC_ROOT:SetRenderLayer(0)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.MC_ROOT, 0)
    --战火(红点)
    WMiniMgr.FT_ROOT = display.newNode()
    WMiniMgr.FT_ROOT:NotReleaseByParent()
    WMiniMgr.FT_ROOT:SetRenderLayer(1)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.FT_ROOT, 1)
    --军团移动据点线路
    WMiniMgr.RD_ROOT = display.newNode()
    WMiniMgr.RD_ROOT:NotReleaseByParent()
    WMiniMgr.RD_ROOT:SetRenderLayer(2)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.RD_ROOT, 2)
    --部队
    WMiniMgr.AY_ROOT = display.newNode()
    WMiniMgr.AY_ROOT:NotReleaseByParent()
    WMiniMgr.AY_ROOT:SetRenderLayer(3)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.AY_ROOT, 3)
    --旗帜
    WMiniMgr.NT_VIEW = display.newNode()
    WMiniMgr.NT_VIEW:NotReleaseByParent()
    WMiniMgr.NT_VIEW:SetRenderLayer(4)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.NT_VIEW, 4)
    --迷雾
    WMiniMgr.FG_VIEW = display.newNode()
    WMiniMgr.FG_VIEW:NotReleaseByParent()
    WMiniMgr.FG_VIEW:SetRenderLayer(5)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.FG_VIEW, 5)
    --迷雾战斗
    WMiniMgr.MWZ_VIEW = display.newNode()
    WMiniMgr.MWZ_VIEW:NotReleaseByParent()
    WMiniMgr.MWZ_VIEW:SetRenderLayer(6)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.MWZ_VIEW, 6)
    --国家任务:天降祥瑞:三角标记
    WMiniMgr.TJ_VIEW = display.newNode()
    WMiniMgr.TJ_VIEW:NotReleaseByParent()
    WMiniMgr.TJ_VIEW:SetRenderLayer(7)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.TJ_VIEW, 7)
    --军师号令
    WMiniMgr.JS_VIEW = display.newNode()
    WMiniMgr.JS_VIEW:NotReleaseByParent()
    WMiniMgr.JS_VIEW:SetRenderLayer(8)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.JS_VIEW, 8)
    --闪电战
    WMiniMgr.SDZ_VIEW = display.newNode()
    WMiniMgr.SDZ_VIEW:NotReleaseByParent()
    WMiniMgr.SDZ_VIEW:SetRenderLayer(9)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.SDZ_VIEW, 9)
    --资源部队
    WMiniMgr.ZYBD_VIEW = display.newNode()
    WMiniMgr.ZYBD_VIEW:NotReleaseByParent()
    WMiniMgr.ZYBD_VIEW:SetRenderLayer(10)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.ZYBD_VIEW, 10)
    --组队任务
    WMiniMgr.ZDRW_VIEW = display.newNode()
    WMiniMgr.ZDRW_VIEW:NotReleaseByParent()
    WMiniMgr.ZDRW_VIEW:SetRenderLayer(11)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.ZDRW_VIEW, 10)
    --废墟城池
    -- WMiniMgr.FXCC_VIEW = display.newNode()
    -- WMiniMgr.FXCC_VIEW:NotReleaseByParent()
    -- WMiniMgr.FXCC_VIEW:SetRenderLayer(11)
    -- WMiniMgr.node_minimap:AddChildAt(WMiniMgr.FXCC_VIEW, 11)
    --押送部队
    WMiniMgr.YSBD_VIEW = display.newNode()
    WMiniMgr.YSBD_VIEW:NotReleaseByParent()
    WMiniMgr.YSBD_VIEW:SetRenderLayer(12)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.YSBD_VIEW, 10)
    --将军军令
    WMiniMgr.JJJL_VIEW = display.newNode()
    WMiniMgr.JJJL_VIEW:NotReleaseByParent()
    WMiniMgr.JJJL_VIEW:SetRenderLayer(13)
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.JJJL_VIEW, 10)
    --初始化地图
    WMiniMgr.InitMapColorCfg()
end

function WMiniMgr.Start() 
    WMiniMgr.Zorder = 10
    WMiniMgr.firelist = {}
    --悬赏标记
    WMiniMgr.xsrwlist = {}
    --军师号令
    WMiniMgr.jshllist = {}
    --闪电战
    WMiniMgr.sdzlist = {}
    --旗帜列表
    WMiniMgr.flaglist = {}

    WMiniMgr.RT_VIEW:AddEventLua(Evt.Evt_Core_UI_TouchArea_Rect, function(evt_data)
        WMenuMgr.SetVisible(false)
        local pos    = evt_data:GetData_pos()
        local maxpos = TouchMgr.GetMaxPoint()
        TouchMgr.SetOffSet(cc.p(pos.x*(-maxpos.x),pos.y*(-maxpos.y)))
        WCityMgr.CheckSound()
    end)
end

--更新地图位置
function WMiniMgr.UpdatePos()
    if WMiniMgr.isactive == false then return end

    local offset = TouchMgr.GetOffSet()
    local maxpos = TouchMgr.GetMaxPoint()
    local xs,ys  = math.abs(offset.x/maxpos.x), math.abs(offset.y/maxpos.y)
    WMiniMgr.RT_VIEW:SetTouchRect(xs,ys)

    local size = WMiniMgr.RT_RECT:GetRect()
    WMiniMgr.RT_RECT:SetLocalPos(cc.p(xs*(WPix.MAP_SML_W-size.w),ys*(WPix.MAP_SML_H-size.h)))
end

function WMiniMgr.Free()
    local function Release(view)
        if view then
            view:ClearChild()
            view:UnActive()
            view = nil
        end
    end

    WMiniMgr.Over()

    Release(WMiniMgr.MC_ROOT)
    Release(WMiniMgr.FT_ROOT)
    Release(WMiniMgr.RD_ROOT)
    Release(WMiniMgr.NT_VIEW)
    Release(WMiniMgr.FG_VIEW)
    Release(WMiniMgr.AY_ROOT)
    Release(WMiniMgr.TJ_VIEW)
    Release(WMiniMgr.JS_VIEW)
    Release(WMiniMgr.SDZ_VIEW)
    Release(WMiniMgr.MWZ_VIEW)
    Release(WMiniMgr.ZYBD_VIEW)
    Release(WMiniMgr.YSBD_VIEW)
    Release(WMiniMgr.ZDRW_VIEW)
    Release(WMiniMgr.JJJL_VIEW)
    WMiniMgr.citycolor = {}
end

function WMiniMgr.Over()
    if WMiniMgr.firelist then
        for k,fireview in pairs(WMiniMgr.firelist) do
            WPoolMgr.ReturnFire(fireview)
        end
    end

    if WMiniMgr.armylist then
        for k,armyview in pairs(WMiniMgr.armylist) do
            armyview:LeaveParent()
            armyview:UnActive()
        end
    end
    
    if WMiniMgr.foglist then
        for k,fogview in pairs(WMiniMgr.foglist) do
            WPoolMgr.ReturnMiniFog(fogview)
        end
    end

    if WMiniMgr.flaglist then
        for k,flag in pairs(WMiniMgr.flaglist) do
            flag:LeaveParent()
            flag:UnActive()
        end
    end

    WMiniMgr.ReturnLines()
    WMiniMgr.RemoveXsrwMarks()
    WMiniMgr.RemoveTjxrMarks()
    WMiniMgr.RemoveJshlMarks()
    WMiniMgr.RemoveSdzMarks()
    WMiniMgr.RemoveMWZMarks()
    WMiniMgr.OverHszcMark()
    WMiniMgr.OverHsmbMark()
    WMiniMgr.armylist = {}
    WMiniMgr.firelist = {}
    WMiniMgr.foglist  = {}
    WMiniMgr.flaglist = {}
    
    if WMiniMgr.FT_ROOT then
        WMiniMgr.FT_ROOT:ClearChild()
    end
    if WMiniMgr.NT_VIEW then
        WMiniMgr.NT_VIEW:ClearChild()
    end
end

-- --初始化地图已经初始化为文本
function WMiniMgr.InitMapColorCfg()
    -- local W = 260
    -- local H = 170

    -- local city = {}
    -- for var, wcity in pairs(WCityMgr.citylist) do
    --     city[var] = {}
    --     city[var]["pos"] = WpostoMpos(wcity.data.pos)
    -- end

    -- -- get the nearest site id
    -- local function nearest_site(x, y)
    --     local ret  = 0
    --     local dist = 999999999
    --     for var, data in pairs(city) do
    --         local _x,_y = x - data["pos"].x, y - data["pos"].y
    --         local d = _x*_x + _y*_y
    --         if (d < dist) then
    --             dist = d
    --             ret  = var
    --         end
    --     end
    --     return ret
    -- end
    -- for i=0, H-1 do
    --     for j=0, W-1 do
    --         WMiniMgr.map_citycolor[(H-1-i)*W+j] = nearest_site(j, i)
    --     end
    -- end
    -- -- print(WMiniMgr.map_citycolor)
    -- for idx,cityId in pairs(WMiniMgr.map_citycolor) do
    --     idx = idx + 1
    --     cityId = tonumber(cityId)-1
    --     local data = "["..idx.."] = "..cityId..","
    --     print(data)
    -- end
    WMiniMgr.MC_ROOT:PresetColorIndexTex(WMiniMgr.Parm.W, WMiniMgr.Parm.H, WMiniMgr.Parm.Color, CityMapColor)
    for cityid=1,WMiniMgr.NaxId do
        WMiniMgr.citycolor[cityid] = 0
    end
end

function WMiniMgr.GetFrame(cityid, cityType)
    local pos = WRoadMgr.GetCityPos(cityid)
    local fg = display.newFrame()
    fg:NotReleaseByParent()
    fg:SetAnchorPoint(cc.p(0, 0))
    pos = cc.p(pos.x / 30, pos.y / 30.117)
    if cityType == 13 then
        fg:SetLocalPos(pos)
    else
        fg:SetLocalPos(WMiniMgr.CorrChildPos(pos))
    end
    fg:SetFileInfo("Data/Art/UI_new/world/world_map.plist")
    table.insert(WMiniMgr.flaglist,fg)
    WMiniMgr.NT_VIEW:AddChild(fg)
    return fg
end

--初始化地图颜色
function WMiniMgr.InitMapColor()
    local citylist = WCityMgr.GetCityList()
    for var, wcity in pairs(citylist) do
        local color = GetMZForce(wcity.data.id,wcity.data.owner-1) 
        -- color = (color < 0 or color > 4) and 4  or color
        WMiniMgr.citycolor[wcity.data.id] = color

        if wcity.data.type == 1 then
            -- 显示主城图标
            local ivframe = WMiniMgr.GetFrame(wcity.data.id)
            ivframe:SetFrame("map_icon_chengchi2")
            ivframe:SetLocalScale(0.3)
        elseif wcity.data.type == 13 then
            --显示蛮族图标
            local ivframe = WMiniMgr.GetFrame(wcity.data.id, wcity.data.type)
            ivframe:SetFrame("map_icon_manguo")
            ivframe:SetLocalScale(0.3)
        end
    end
    WMiniMgr.MC_ROOT:RunColorIndexTex(WMiniMgr.citycolor)
    WMiniMgr.MC_ROOT:SetAnchorPoint(cc.p(0, 0))
    WMiniMgr.MC_ROOT:SetLocalPos(cc.p(0, 0))
end

--获取地图点
function WMiniMgr.GetMapNode()
    return WMiniMgr.MC_ROOT
end

function WMiniMgr.ReturnMapNode()
    WMiniMgr.MC_ROOT:LeaveParent()
    WMiniMgr.MC_ROOT:SetLocalScale(cc.p(1,1))
    WMiniMgr.MC_ROOT:Show()
    WMiniMgr.node_minimap:AddChildAt(WMiniMgr.MC_ROOT, 0)
end

--更新城市占领颜色
function WMiniMgr.UpdateMapColor(cityid,ower)
    if cityid then
        local color = GetMZForce(cityid,ower-1) 
        --color = (color < 0 or color > 4) and 4  or color
        WMiniMgr.citycolor[cityid] = color
    end
end

--更新城市状态
function WMiniMgr.UpdateCityState(cityid,ower)
    --1.更新地图颜色
    WMiniMgr.UpdateMapColor(cityid,ower)
    --2.国家任务天降祥瑞
    WMiniMgr.UpdateTjxrMarks(cityid,ower)
end

--绘制地图颜色
function WMiniMgr.DrawMapColor()
    if WMiniMgr.citycolor then
        WMiniMgr.MC_ROOT:RunColorIndexTex(WMiniMgr.citycolor)
        WMiniMgr.MC_ROOT:SetAnchorPoint(cc.p(0, 0))
        WMiniMgr.MC_ROOT:SetLocalPos(cc.p(0, 0))
    end
end

--国家任务开始
function WMiniMgr.UpdateNTFlags(ntask)
    if not ntask or not ntask.taskId then return end 

      --胜利或者失败
    if ntask and type(ntask.isWin) == "boolean"  then
        WMiniMgr.FreeNTFlags()
        return 
    end
   
    -- local function GetFrame(cityid)
    --     local pos = WRoadMgr.GetCityPos(cityid)
    --     local fg = display.newFrame()
    --     fg:NotReleaseByParent()
    --     fg:SetAnchorPoint(cc.p(0, 0))
    --     pos = cc.p(pos.x / 30, pos.y / 30.117)
    --     fg:SetLocalPos(WMiniMgr.CorrChildPos(pos))
    --     fg:SetFileInfo("Data/Art/UI_new/world/world_map.plist")
    --     table.insert(WMiniMgr.flaglist,fg)
    --     WMiniMgr.NT_VIEW:AddChild(fg)
    --     return fg
    -- end

    --1.攻守城池
    if WTag.TASK_GSCC == ntask.taskId then
        WGzksMgr.OnNationTaskStart()
    end
    --3.蛮族入侵
    if WTag.TASK_MZRQ == ntask.taskId then
        WGzksMgr.OnNationTaskStart()
        WMiniMgr.NT_VIEW:ClearChild()
        if ntask.taskData3.taskState == 0 then return end
        local citys = {124,224,324}
        local ivframe = WMiniMgr.GetFrame(citys[PlayerData.force])
        ivframe:SetFrame("shijie_map_icon_man")

        local ivmark = display.newFrame()
        ivmark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
        ivmark:SetFrame("man")
        ivmark:SetLocalPos(cc.p(-1,4))
        ivframe:AddChild(ivmark)
    end
    --4.天降祥瑞
    if WTag.TASK_TJXR == ntask.taskId then
        --1.任务结束
        if ntask.taskData4.taskState == 3 or ntask.taskData4.taskState == 0 then
            WMiniMgr.FreeNTFlags()
            return
        end
        --2.任务开始
        local list = ntask.taskData4.requestList
        if list then
            WGzksMgr.OnNationTaskStart()
            WMiniMgr.NT_VIEW:ClearChild()
            WMiniMgr.tjxrlist = {}
            for k,item in pairs(list) do
                WMiniMgr.tjxrlist[item.areaId] = WMiniMgr.GetFrame(item.areaId)
                local owner = WCityMgr.GetCityOwner(item.areaId)
                WMiniMgr.tjxrlist[item.areaId]:SetFrame("map_dian_"..owner)
            end
        end
    end
    --5.跨服国战之黄巾之乱
    if WTag.TASK_CROSS_TJXR == ntask.taskId then
        --1.任务结束
        if ntask.taskData40.taskState == 3 or ntask.taskData40.taskState == 0 then
            WMiniMgr.FreeNTFlags()
            return
        end
        --2.任务开始
        local list = ntask.taskData40.requestList
        if list then
            WGzksMgr.OnNationTaskStart()
            WMiniMgr.NT_VIEW:ClearChild()
            WMiniMgr.tjxrlist = {}
            for k,item in pairs(list) do
                WMiniMgr.tjxrlist[item.areaId] = WMiniMgr.GetFrame(item.areaId)
                local owner = WCityMgr.GetCityOwner(item.areaId)
                WMiniMgr.tjxrlist[item.areaId]:SetFrame("map_dian_"..owner)
            end
        end
    end
    WMidMapMgr.UpdateNationTask(ntask)
end

--国家任务结束
function WMiniMgr.FreeNTFlags()
    if WMiniMgr.NT_VIEW then
        WMiniMgr.NT_VIEW:ClearChild()
    end
    --4.天降祥瑞
    WMiniMgr.tjxrlist = {}
end

--地图迷雾
function WMiniMgr.InitFogList(foglist)
    WMiniMgr.isactive = true
    WMiniMgr.Over()
    if table.GetN(foglist) == 0 then return end
    local foglist = WFogMgr.GetWFogList()
    for fogid,fogmodel in pairs(foglist) do
        local fogview = WPoolMgr.BorrowMiniFog()
        fogview:SetLocalPos(WpostoMpos(fogmodel.data.mpos))
        WMiniMgr.foglist[fogid] = fogview
    end
    WMiniMgr.AddMWZMark(WFogMgr.GetFogAtkPos())
end

--解锁迷雾
function WMiniMgr.ClearFog(fogId)
    local view = WMiniMgr.foglist[fogId]
    if view then
        WPoolMgr.ReturnMiniFog(view)
    end
end

--地图元素位置超框处理
function WMiniMgr.CorrChildPos(pos)
    local fgsz = {w = 25/2, h = 37/2}
    local rect = {ix = 0, iy = 0, ax = 260, ay = 170}
    if pos.x < fgsz.w then
        pos.x = fgsz.w
    end
    if pos.x > rect.ax - fgsz.w then
        pos.x = rect.ax - fgsz.w
    end
    if pos.y < fgsz.h then
        pos.y = fgsz.w
    end
    if pos.y > rect.ay - fgsz.h then
        pos.y = rect.ay - fgsz.h
    end
    return pos
end

--绘制地图路线
function WMiniMgr.DrawLine(armyuid,from,to)
    if not WMiniMgr.linelist[armyuid] then
        WMiniMgr.linelist[armyuid] = {}
    end
    local line = WPoolMgr.BorrowLine()
    line:DrawLine(WpostoMpos(from),WpostoMpos(to))
    line:SetVisible(WMiniMgr.armyuid == armyuid)
    table.insert(WMiniMgr.linelist[armyuid],line)
end

--清理地图路线
function WMiniMgr.ReturnLines()
    for key,armylines in pairs(WMiniMgr.linelist) do
        for key,lineview in pairs(armylines) do
            WPoolMgr.ReturnLine(lineview)
        end
    end
    WMiniMgr.linelist = {}
end

function WMiniMgr.ReturnLineById(armyuid)
    local lines = WMiniMgr.linelist[armyuid]
    if lines then
        for key,lineview in pairs(lines) do
            WPoolMgr.ReturnLine(lineview)
        end
    end
    WMiniMgr.linelist[armyuid] = {}
end

--选中指定部队
function WMiniMgr.SelectArmy(armyuid)
    WMiniMgr.armyuid = armyuid

    local function SetArmyLineVisible(id,visible)
        local lines = WMiniMgr.linelist[id]
        if lines then
            for k,lineview in pairs(lines) do
                lineview:SetVisible(visible)
            end
        end
    end
    for id,v in pairs(WMiniMgr.linelist) do
        SetArmyLineVisible(id,id == armyuid)
    end

    local function SetArmyMarkVisible(id,visible)
        local mark = WMiniMgr.armylist[id]
        if mark then
            mark:SetVisible(visible)
        end
    end
    for id,v in pairs(WMiniMgr.armylist) do
        SetArmyMarkVisible(id,id == armyuid)
    end
    WMiniMgr.UpdateArmyMark(armyuid,WArmyMgr.GetLocalPos(armyuid))
end

--绘制部队标记
function WMiniMgr.UpdateArmyMark(armyuid,pos)
    if not WMiniMgr.armylist[armyuid] then
        local armymark = display.newFrame()
        armymark:NotReleaseByParent()
        armymark:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
        armymark:SetFrame("common_map_ts")
        WMiniMgr.AY_ROOT:AddChild(armymark)
        WMiniMgr.armylist[armyuid] = armymark
    end
    WMiniMgr.armylist[armyuid]:SetLocalPos(WpostoMpos(pos))
end

--绘制战车标记
function WMiniMgr.InitHszcMark(pos)
    if WMiniMgr.hszcmark == nil then
        WMiniMgr.hszcmark = display.newFrame()
        WMiniMgr.hszcmark:NotReleaseByParent()
        WMiniMgr.hszcmark:SetFileInfo("Data/Art/UI_new/world/world_map.plist")
        WMiniMgr.hszcmark:SetFrame("icon_huodong_junche_map")
        WMiniMgr.AY_ROOT:AddChild(WMiniMgr.hszcmark)
    end
    WMiniMgr.hszcmark:SetLocalPos(WpostoMpos(pos))    
end

--销毁战车标记
function WMiniMgr.OverHszcMark()
    if WMiniMgr.hszcmark ~= nil then
        WMiniMgr.hszcmark:UnActive()
        WMiniMgr.hszcmark = nil
    end
end

--绘制战车标记
function WMiniMgr.InitHsmbMark(pos)
    if WMiniMgr.hsmbmark == nil then
        WMiniMgr.hsmbmark = display.newFrame()
        WMiniMgr.hsmbmark:NotReleaseByParent()
        WMiniMgr.hsmbmark:SetFileInfo("Data/Art/UI_new/world/world_map.plist")
        WMiniMgr.hsmbmark:SetFrame("map_dian_5")
        WMiniMgr.AY_ROOT:AddChild(WMiniMgr.hsmbmark)
    end
    WMiniMgr.hsmbmark:SetLocalPos(WpostoMpos(pos))    
end

--销毁战车标记
function WMiniMgr.OverHsmbMark()
    if WMiniMgr.hsmbmark ~= nil then
        WMiniMgr.hsmbmark:UnActive()
        WMiniMgr.hsmbmark = nil
    end
end

--清理路线UI
function WMiniMgr.ClearRoadRoot()
    if WMiniMgr.RD_ROOT then
        WMiniMgr.RD_ROOT:ClearChild()
    end
end

--添加战火
function WMiniMgr.UpdateFightFire(citydata)
    local isfire   = citydata.state == WTag.CITY_FIGHT
    local fireview = WMiniMgr.firelist[citydata.id]
    
    if isfire then
        if fireview == nil then
            --print("显示着火城市:"..citydata.id..citydata.name)
            local fireview = WPoolMgr.BorrowFire(WMiniMgr.FT_ROOT)
            fireview:SetLocalPos(WpostoMpos(citydata.pos))
            fireview:SetAction("fight")
            fireview:Play()
            WMiniMgr.firelist[citydata.id] = fireview
        end
    else
        if fireview then
            --print("关闭着火城市:"..citydata.id..citydata.name)
            WPoolMgr.ReturnFire(fireview)
            WMiniMgr.firelist[citydata.id] = nil
        end
    end
    WMidMapMgr.UpdateFightFire(citydata.id,citydata.state)
end

--更新悬赏令
function WMiniMgr.UpdateXsrwMark(evtid,cityid,tp)
    if tp == WTag.XSL_DEL and WMiniMgr.xsrwlist and WMiniMgr.xsrwlist[evtid] then
        WMiniMgr.xsrwlist[evtid]:LeaveParent()
        WMiniMgr.xsrwlist[evtid]:UnActive()
        WMiniMgr.xsrwlist[evtid] = nil
        return
    end

    if not WMiniMgr.xsrwlist[evtid] then
        local xsrwmark = display.newFrame()
        xsrwmark:NotReleaseByParent()
        xsrwmark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
        xsrwmark:SetFrame("shijie_map_icon_xuanshang")

        local ivmark = display.newFrame()
        ivmark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
        ivmark:SetFrame("xuan")
        ivmark:SetLocalPos(cc.p(-1,4))
        xsrwmark:AddChild(ivmark)

        WMiniMgr.Zorder = WMiniMgr.Zorder - 1
        WMiniMgr.AY_ROOT:AddChildAt(xsrwmark,WMiniMgr.Zorder)
        WMiniMgr.xsrwlist[evtid] = xsrwmark
    end
    local pos = WRoadMgr.GetCityPos(cityid)
    if pos then 
        local size = WMiniMgr.xsrwlist[evtid]:GetRect()
        WMiniMgr.xsrwlist[evtid]:SetLocalPos(cc.pAdd(WpostoMpos(pos),cc.p(0,size.h/2)))
    end
end

--删除单个悬赏令的标记
function WMiniMgr.RemoveXsrwMark(evtid)
    if WMiniMgr.xsrwlist and WMiniMgr.xsrwlist[evtid] then
        WMiniMgr.xsrwlist[evtid]:LeaveParent()
        WMiniMgr.xsrwlist[evtid]:UnActive()
        WMiniMgr.xsrwlist[evtid] = nil
    end
end

--删除所有悬赏令的标记
function WMiniMgr.RemoveXsrwMarks()
    if WMiniMgr.xsrwlist then
        for k,mark in pairs(WMiniMgr.xsrwlist) do
            mark:LeaveParent()
            mark:UnActive()
        end
    end
    WMiniMgr.xsrwlist = {}
end

--删除国家任务-天降祥瑞标记
function WMiniMgr.RemoveTjxrMarks()
    if WMiniMgr.tjxrlist then
        for k,mark in pairs(WMiniMgr.tjxrlist) do
            mark:LeaveParent()
        end
    end
    WMiniMgr.tjxrlist = {}
end

--删除国家任务-天降祥瑞标记
function WMiniMgr.UpdateTjxrMarks(cityid,owner)
    if WMiniMgr.tjxrlist and WMiniMgr.tjxrlist[cityid] then
        WMiniMgr.tjxrlist[cityid]:SetFrame("map_dian_"..owner)
    end
end

--添加军师号令
function WMiniMgr.AddJshlMark(cityid,tp)
    WMiniMgr.DelJshlMark(cityid)

    local mark = WJshlMgr.GetJshlMark(cityid,tp,0.8)
    WMiniMgr.Zorder = WMiniMgr.Zorder - 1
    WMiniMgr.JS_VIEW:AddChildAt(mark,WMiniMgr.Zorder)
    mark:SetLocalPos(WpostoMpos(WRoadMgr.GetCityPos(cityid)))
    WMiniMgr.jshllist[cityid] = mark
end

--删除军师号
function WMiniMgr.DelJshlMark(cityid)
    local mark = WMiniMgr.jshllist[cityid] 
    if mark then
        mark:LeaveParent()
        mark:UnActive()
    end
    WMiniMgr.jshllist[cityid] = nil
end

--删除所有军师号
function WMiniMgr.RemoveJshlMarks()
    if WMiniMgr.jshllist then
        for k,mark in pairs(WMiniMgr.jshllist) do
            if mark then
                mark:LeaveParent()
                mark:UnActive()
            end
        end
    end
    WMiniMgr.jshllist = {}
end

--添加闪电战
function WMiniMgr.AddSdzMark(cityid,tp,quick)
    WMiniMgr.DelSdzMark(cityid)

    local mark = WGsccMgr.GetSdzMark(cityid,tp,quick)
    WMiniMgr.Zorder = WMiniMgr.Zorder - 1
    WMiniMgr.SDZ_VIEW:AddChildAt(mark,WMiniMgr.Zorder)
    local pos = WpostoMpos(WRoadMgr.GetCityPos(cityid))
    local ofs = quick == true and cc.p(0,0) or cc.p(0,20)
    mark:SetLocalPos(cc.pAdd(pos,ofs))
    WMiniMgr.sdzlist[cityid] = mark
end

--删除闪电战
function WMiniMgr.DelSdzMark(cityid)
    local mark = WMiniMgr.sdzlist[cityid] 
    if mark then
        mark:LeaveParent()
        mark:UnActive()
    end
    WMiniMgr.sdzlist[cityid] = nil
end

--删除所有闪电战、
function WMiniMgr.RemoveSdzMarks()
    if WMiniMgr.sdzlist then
        for k,mark in pairs(WMiniMgr.sdzlist) do
            if mark then
                mark:LeaveParent()
                mark:UnActive()
            end
        end
    end
    WMiniMgr.sdzlist = {}
end

--添加迷雾战
function WMiniMgr.AddMWZMark(wpos)
    WMiniMgr.RemoveMWZMarks()
    if wpos == nil then return end
    local mark = WFogMgr.GetFogMWZ()
    WMiniMgr.Zorder = WMiniMgr.Zorder - 1
    WMiniMgr.MWZ_VIEW:AddChildAt(mark,WMiniMgr.Zorder)
    mark:SetLocalPos(WpostoMpos(wpos))
    table.insert(WMiniMgr.mwzlist,mark)
end

--删除迷雾战
function WMiniMgr.RemoveMWZMarks()
    if WMiniMgr.mwzlist then
        for k,mark in pairs(WMiniMgr.mwzlist) do
            mark:LeaveParent()
            mark:UnActive()
        end
    end
    WMiniMgr.mwzlist = {}
end