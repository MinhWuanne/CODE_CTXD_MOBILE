WFogMgr = WFogMgr or {}
WFogMgr.__name = "WFogMgr"

--迷雾解锁顺序
WFogMgr.UNLOCK_ORDER = {
    [SanNation.WEI] = {15, 16, 17, 18, 14, 13, 12, 24, 25, 23, 19,  9,  8, 22, 21, 20, 26, 27, 28, 29, 31, 32, 30, 11, 10,  7,  6,  5,  4,  3,  2,  1},
    [SanNation.SHU] = {30, 32, 31, 29, 28, 26, 27, 11, 10, 21, 23, 22, 24, 25, 20, 19, 17, 18, 14, 13, 12, 15, 16,  9,  8,  3,  4,  5,  6,  7,  2,  1},
    [SanNation.WU]  = { 1,  2,  3,  4,  5,  6,  7,  8,  9, 19, 20, 10, 11, 21, 22, 23, 12, 13, 14, 18, 17, 15, 16, 24, 25, 26, 27, 28, 29, 31, 32, 30},
}

--解锁迷雾聚焦的城市ID
WFogMgr.UNLOCK_CITY = {
    301,370,337,316,311,306,333,506,501,601,
    606,132,106,111,101,170,116,167,15,19,
    13,1,32,401,406,250,216,211,233,201,206,270,
}

WFogMgr.FOGIN  = 1 --迷雾内聚
WFogMgr.FOGOUT = 2 --迷雾外扩

function WFogMgr.Init()
    --迷雾配置列表
    WFogMgr.fogcfg  = Config.GetData("fog")
    --迷雾基础数据
    WFogMgr.fogmaps = WFogCfg
    --是否战胜迷雾
    WFogMgr.ispass  = false
    --是否初始化完毕
    WFogMgr.isinit  = false
    --迷雾是否打完
    WFogMgr.isover  = false
    --初次进入游戏
    WFogMgr.isfirst = true
    --上次攻打迷雾ID
    WFogMgr.lfogid  = nil
    --当前迷雾view
    WFogMgr.curfog  = nil
    --返回定位
    WFogMgr.isback  = false
end

function WFogMgr.Free()
    WFogMgr._FreeFogAction()
    WFogMgr.FreeFogList()
    WFogMgr.curfog  = nil
    WFogMgr.lfogid  = nil
    WFogMgr.fogcfg  = nil
    WFogMgr.fogmaps = nil
    WFogMgr.ispass  = false
    WFogMgr.isinit  = false
    WFogMgr.isover  = false
    WFogMgr.isfirst = true
    WFogMgr.isback  = false
end

function WFogMgr.Start()
    --迷雾buf列表 
    WFogMgr.foglist        = {}
end

function WFogMgr.Over()
    WFogMgr._FreeFogAction()
    WFogMgr.FreeFogList()
end

function WFogMgr.UpdatePos()
    if WFogMgr.isinit == false then return end
    for k,fogatk in pairs(WFogMgr.foglist) do
        fogatk:UpdatePos()
    end
end

---------------------------------------------

--初始化迷雾信息列表
function WFogMgr.InitFogList(data)
    --0.网络重连
    WFogMgr.FreeFogList()

    --1.迷雾通关
    if table.nums(data) == 0 then
        WFogMgr.isover = true
        print("迷雾通关")
        return 
    end

    --2.迷雾未通关
    local fogdata  = data[1]
    WFogMgr.curfog = fogdata
    WFogMgr.fogactor = WFogMgr._CreatFogAction()

    local orders = WFogMgr.UNLOCK_ORDER[PlayerData.force]
    local cotinue = false 
    for idx,fogid in ipairs(orders) do
        if fogid == fogdata.fogId then
            local posdata  = WFogMgr.fogmaps[fogid]
            fogdata.atkpos = posdata.ftpos  --攻击
            fogdata.cdpos  = posdata.child  --迷雾
            fogdata.mpos   = posdata.mpos   --小迷雾
            fogdata.state = true
            WFogMgr.foglist[fogid] = WFogAtkModel.new(fogdata)
            cotinue = true
        end
        if cotinue and not WFogMgr.foglist[fogid] then
            fogdata.state = false

            local fogdata  = {}
            local posdata  = WFogMgr.fogmaps[fogid]
            fogdata.atkpos = posdata.ftpos  
            fogdata.cdpos  = posdata.child
            fogdata.mpos   = posdata.mpos   
            WFogMgr.foglist[fogid] = WFogAtkModel.new(fogdata)
        end
    end

    WFogMgr.isinit = true

    WFogMgr.UpdatePos()
    WFogMgr.UpdateFogAction()
end

--销毁迷雾信息列表
function WFogMgr.FreeFogList()
    WFogMgr.isinit = false

    if WFogMgr.foglist then
        for k,v in pairs(WFogMgr.foglist) do
            v:Free()
        end
    end
    WFogMgr.foglist = {}
end

--推送:通关进度
function WFogMgr.RecvFogPush(data)
    WFogMgr.ispass = true
    if WFogMgr.curfog then
        WFogMgr.lfogid = WFogMgr.curfog.fogId
    end
end

--推送:迷雾状态发生变化(升级)
function WFogMgr.RecvFogUpdatePush(data)
    if PageMgr.IsInWorldScene() then
        local posdata  = WFogMgr.fogmaps[data.fogId]
        data.atkpos = posdata.ftpos  
        data.cdpos  = posdata.child
        data.state  = true

        local fogatk = WFogMgr.foglist[data.fogId]
        if fogatk then
            fogatk:UpdateData(data)
            fogatk:SetUIState(true)
        end
        WFogMgr.lfogid = WFogMgr.curfog.fogId
        
        WFogMgr.curfog = data
    end
end


---------------------------------------------

--初始化迷雾动画
function WFogMgr._CreatFogAction()
    local action = display.newAction()
    action:NotReleaseByParent()

    local pos1 = cc.pMul(WViewMgr.GetMapPos(),1/WViewMgr.Scale)
    local pos2 = cc.p(WViewMgr.Width/2,WViewMgr.Height/2)
    action:SetLocalPos(cc.pSub(pos2,pos1))
    action:SetRenderLayer(2)
    WViewMgr.FogNd:AddChild(action)
    return action
end

--销毁迷雾动画
function WFogMgr._FreeFogAction()
    if WFogMgr.fogactor then
        WFogMgr.fogactor:LeaveParent()
        WFogMgr.fogactor:UnActive()
        WFogMgr.fogactor = nil
    end
end

--执行迷雾的动作:action:"IN" 内聚 "OUT" 外散
function WFogMgr.PlayFogAction(action)
    if not WFogMgr.fogactor then return end
    WFogMgr.fogactor:Show()
    WFogMgr.fogactor:SetFileInfo("Data/Art/Action/city/effect.action")
    if action == WFogMgr.FOGIN then
        WFogMgr.fogactor:SetAction("fog_appear")
        WFogMgr.fogactor:Play()
        return
    end
    if action == WFogMgr.FOGOUT then
        WFogMgr.fogactor:SetAction("fog_dispel")
        WFogMgr.fogactor:AddEventLua(Evt.Evt_Core_Action_Over,WFogMgr._FreeFogAction)
        WFogMgr.fogactor:Play()
        return
    end
end

--更新解锁迷雾
function WFogMgr.UpdateFogAction()
    --没有通关迷雾
    if WFogMgr.ispass == false then 
        GuideMgr.CheckShow() 
        return 
    end

    local storyId = WFogMgr.GetFogStroy(WFogMgr.GetFogId()) 
    if storyId then
        StoryMgr.Show(storyId, GuideMgr.CheckShow)
    else
        GuideMgr.CheckShow()
    end
    WFogMgr.PlayFogAction(WFogMgr.FOGOUT)
end

function WFogMgr.Intent()
    WHandMgr.CloseLines()
end

--获取迷雾名称
function WFogMgr.GetFogName(fogid)
    for key, value in pairs(WFogMgr.fogcfg) do
        if tostring(fogid) == value.id then
            return value.name
        end
    end
    return nil
end

--获取迷雾剧情
function WFogMgr.GetFogStroy(fogid)
    local fid = tostring(fogid)
    for key, fog in pairs(WFogMgr.fogcfg) do
        if fid == fog.id then
            if fog.dialogue then
                return fog.dialogue
            end
        end
    end
    return nil
end

--获取迷雾战mark
function WFogMgr.GetFogMWZ()
    local mark = display.newFrame()
    mark:NotReleaseByParent()
    mark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
    mark:SetFrame("shijie_map_icon_zhandou")
    return mark
end

--获取迷雾攻击点位置
function WFogMgr.GetFogAtkPos()
    return WFogMgr.atkpos
end

--获取当前世界迷雾列表
function WFogMgr.GetWFogList()
    return WFogMgr.foglist
end

--获取引导迷雾点矩形区域和点击事件
function WFogMgr.GetBtnRectAndClickFunc()
    local fogatk = WFogMgr.foglist[WFogMgr.GetFogId()]
    local func   = function() fogatk:OnClick() end
    local btn    = fogatk:GetATKBtn()
    local rect   = btn:GetAABBRect()
    local sz     = btn:GetSize()
    if sz and sz.x and sz.x > 1 and sz.y > 1 then
        if rect.w > sz.x + 2 then rect.w = sz.x end
        if rect.h > sz.y + 2 then rect.h = sz.y end
    end
    local lb = WViewMgr.Carmera:PosLocal2World(cc.p(rect.x, rect.y))
    local rt = WViewMgr.Carmera:PosLocal2World(cc.p(rect.x + rect.w, rect.y + rect.h))
    return {x = lb.x - 10, y = lb.y - 10, w = rt.x - lb.x, h = rt.y - lb.y}, func
end

--设置迷雾攻击点位置
function WFogMgr.SetFogAtkPos(pos)
    WFogMgr.atkpos = pos
end

--获取当前迷雾进度
function WFogMgr.GetFogId()
    if WFogMgr.curfog then
        return WFogMgr.curfog.fogId
    else
        return 0
    end
end

-- 判断城市是否在迷雾下方
function WFogMgr.IsCityInFog(cityId)
    if WFogMgr.isover then return false end

    local function GetCityId(fogid)
        for k, v in pairs(WFogMgr.fogcfg) do
            if tostring(fogid) == v.id then
                local str = v.city_id
                return string.split(str, ',')
            end
        end
        return {}
    end

    for fogId, wfog in pairs(WFogMgr.foglist) do
        local cids = GetCityId(fogId)
        for key, cid in pairs(cids) do
            if tostring(cityId) == cid then
                return true
            end
        end
    end
    return false
end

--第一个迷雾是否通过
function WFogMgr.IsPassFirstFog()
    return WFogMgr.UNLOCK_ORDER[PlayerData.force][2] ~= WFogMgr.GetFogId()
end

--定位当前可攻击的迷雾
function WFogMgr.LocateFogAtk()
    local wfog = WFogMgr.foglist[WFogMgr.GetFogId()]
    if wfog == nil then return end
    WViewMgr.MoveTo(wfog:GetLocalPos(), false,function ()
        GuideMgr.CheckShow()
        WFogMgr.ShowSoftGuide()
    end)
end

--关闭当前攻击的软引导
function WFogMgr.CloseSoftGuide()
    if not WTag.SOFE_LEVEL_1[PlayerData.player_lv] then return end
    local fogatk = WFogMgr.foglist[WFogMgr.GetFogId()]
    if fogatk then
        fogatk:CloseGuide()
    end
end

--显示当前当前攻击的软引导
function WFogMgr.ShowSoftGuide()
    if not WTag.SOFE_LEVEL_1[PlayerData.player_lv] then return end
    local fogatk = WFogMgr.foglist[WFogMgr.GetFogId()]
    if fogatk then
        fogatk:ShowGuide()
    end
end

--获取当前国家的都城
function WFogMgr.GetCapital()
    return WFogMgr.UNLOCK_ORDER[PlayerData.force][1]
end

-- cfg Tools
function WFogMgr._MakeCfg()
    local map_ui = wolf.UnitUIMgr:GetUIData("Data/Game/Map/map.layout", false)
    local fog_ui = map_ui:GetChildByName("Fog_layout", true)
    local fog_nb = fog_ui:GetChildNum()
    for var = 0, fog_nb-1 do

        local fog_area = fog_ui:GetChildAt(var)
        local fog_name = tonumber(fog_area:GetNodeName())
        local frg_numb = fog_area:GetChildNum()

        WFogMgr.fogmaps[fog_name] = {}
        WFogMgr.fogmaps[fog_name]["pos"]   = cc.p(fog_area:GetPosX(), fog_area:GetPosY())
        WFogMgr.fogmaps[fog_name]["child"] = {}
        
        for i = 0, frg_numb-1 do
            local frag = fog_area:GetChildAt(i)
            local pos1 = cc.p(frag:GetPosX(), frag:GetPosY())
            local pos2 = cc.p(pos1.x+frag:GetWidth()/2, pos1.y+frag:GetHeight()/2)

            if "pos" == frag:GetNodeName() then
                WFogMgr.fogmaps[fog_name]["ftpos"]      = pos2
            elseif "pos1" == frag:GetNodeName() then
                WFogMgr.fogmaps[fog_name]["mpos"]       = pos1
            else
                WFogMgr.fogmaps[fog_name]["child"][i+1] = pos1
            end
        end
    end
    LuaLog(WFogMgr.fogmaps)
end
