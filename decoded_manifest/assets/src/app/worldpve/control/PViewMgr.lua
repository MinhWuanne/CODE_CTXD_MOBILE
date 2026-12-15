--世界UI分层模块
PViewMgr = PViewMgr or {}

function PViewMgr.Init()
    --屏幕宽
    PViewMgr.Width  = wolf.SystemData:GetScreenW()
    --屏幕高
    PViewMgr.Height = wolf.SystemData:GetScreenH()
    --地图缩放
    PViewMgr.Scale  = wolf.SystemData:GetScaleMin()
    --设计宽高中
    PViewMgr.DsnW   = PViewMgr.Width/PViewMgr.Scale
    PViewMgr.DsnH   = PViewMgr.Height/PViewMgr.Scale
    PViewMgr.DsnC   = cc.p(PViewMgr.DsnW/2, PViewMgr.DsnH/2)
    --地图范围
    PViewMgr.Rect   = {x=0, y=0, width=PViewMgr.DsnW, height=PViewMgr.DsnH}
    --地图范围
    PViewMgr.Range  = {0,0,0,0}

    PViewMgr.records = {}
    PViewMgr.offset  = cc.p(0,0)
end

function PViewMgr.InitNode()
    PViewMgr.Carmera = wolf.GameRoot:GetInstance():GetRootRenderLayerGame()

    PViewMgr.RootNd = display.newNode()
    PViewMgr.RootNd:NotReleaseByParent()
    display.getRootGame():AddChild(PViewMgr.RootNd)

    --1.1背景
    PViewMgr.MapBg  = display.newNode()
    PViewMgr.MapBg:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.MapBg)

    --1.2地图
    PViewMgr.MapNd  = display.newNode()
    PViewMgr.MapNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.MapNd)

    --2.1:Path
    PViewMgr.RoadNd = display.newNode()
    PViewMgr.RoadNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.RoadNd)

    --2.1.0 Turnnel
    PViewMgr.BRoadNd = display.newNode()
    PViewMgr.BRoadNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.BRoadNd)

    --2.1.1宝箱
    PViewMgr.BoxNd = display.newNode()
    PViewMgr.BoxNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.BoxNd)

    --2.1.2世界特效
    PViewMgr.EFTNd = display.newNode()
    PViewMgr.EFTNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.EFTNd)

    --2.2:City
    PViewMgr.CityNd = display.newNode()
    PViewMgr.CityNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.CityNd)

    --2.2.1天降祥瑞
    PViewMgr.TJXRNd = display.newNode()
    PViewMgr.TJXRNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.TJXRNd)

    --2.2.1.0废墟
    PViewMgr.RUINSNd = display.newNode()
    PViewMgr.RUINSNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.RUINSNd)

    --2.2.2.0宝马押送
    PViewMgr.BMYSNd  = display.newNode()
    PViewMgr.BMYSNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.BMYSNd)

    --2.2.2.1事件
    PViewMgr.EtNd  = display.newNode()
    PViewMgr.EtNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.EtNd)

    --2.2.2.2组队任务
    PViewMgr.ZdNd  = display.newNode()
    PViewMgr.ZdNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.ZdNd)

    --2.3:Army
    PViewMgr.ArmyNd = display.newNode()
    PViewMgr.ArmyNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.ArmyNd)

    --2.3.1令牌
    PViewMgr.TkNd  = display.newNode()
    PViewMgr.TkNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.TkNd)

    --2.3.2:幻影和官员令特效
    PViewMgr.EfNd = display.newNode()
    PViewMgr.EfNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.EfNd)

    --2.3.2.1军师号令
    PViewMgr.JSHLNd = display.newNode()
    PViewMgr.JSHLNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.JSHLNd)

    --2.3.3国战开始
    PViewMgr.GZNd = display.newNode()
    PViewMgr.GZNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.GZNd)

    --2.3.4募兵区域
    PViewMgr.MBNd  = display.newNode()
    PViewMgr.MBNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.MBNd)

    --2.3.4.0包围战
    PViewMgr.BwzNd  = display.newNode()
    PViewMgr.BwzNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.BwzNd)

    --2.3.4.1 闪电战
    PViewMgr.GSCCNd= display.newNode()
    PViewMgr.GSCCNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.GSCCNd)

    --2.3.4.2 资源部队
    PViewMgr.ZYBDNd= display.newNode()
    PViewMgr.ZYBDNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.ZYBDNd)

    --2.4.0 小动画
    PViewMgr.XDHNd= display.newNode()
    PViewMgr.XDHNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.XDHNd)

    --2.4.1:Fog
    PViewMgr.FogNd = display.newNode()
    PViewMgr.FogNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.FogNd)

    --2.5.1提醒
    PViewMgr.MindNd = display.newNode()
    PViewMgr.MindNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.MindNd)

    --2.6国家任务
    PViewMgr.NTNd = display.newNode()
    PViewMgr.NTNd:SetCreateRenderLayer(true)
    PViewMgr.RootNd:AddChild(PViewMgr.NTNd)

    PUIMgr.InitNode()

    --设置地图的缩放
    PViewMgr.RootNd:SetLocalScale(cc.p(PViewMgr.Scale, PViewMgr.Scale))
    PViewMgr.RootNd:Hide()
end

function PViewMgr.FreeNode()
    PViewMgr.records = {}
    PViewMgr.Range   = {}
    if PViewMgr.RootNd then
        PViewMgr.RootNd:UnActive()
        PViewMgr.RootNd = nil
    end
end

function PViewMgr.Start()
    PViewMgr.RootNd:Show()

    PViewMgr.Carmera:UseChangedEvent()
    PViewMgr.Carmera:AddEventLua(Evt.Evt_Core_Entity_Transform_Changed,function()
        local name = PageMgr.GetCurMgrName()
        if name == "WorldPveMgr" or name == "CrossMgr" or name == "WMidMapMgr" or name == "EptMgr" then
            PViewMgr.UpdateMapPos()
            WDragMgr.CloseDrag(true) 
            WMenuMgr.SetVisible(false)
        end
    end)

    TouchMgr.SetContainerRect(PViewMgr.Carmera, PMapMgr.mapsize, function(touchType, touchPos) 
        if touchType == TouchType.Touch_Move_End then
            WorldPveMgr.SetUIVisible(true)
            PCityMgr.CheckSound()
        end
        if WZdrwMgr.IsTouchInZdrw(touchType,touchPos) then
            return
        end
        if PEvtMgr.IsTouchInEvt(touchType,touchPos) then
            return
        end
        if WHjrwMgr.IsTouchInEvt(touchType,touchPos) then
            return
        end
        --2.优先级2
        if touchType == TouchType.Touch_Release then
            if PCityMgr.SelectCity(touchPos.x, touchPos.y) == false then 
                WorldPveMgr.SetUIVisible(true) 
            end
        end
    end)
end

function PViewMgr.Over()
    if PViewMgr.Carmera ~= nil then
        PViewMgr.Carmera:RemoveEventLua(Evt.Evt_Core_Entity_Transform_Changed)
        wolf.GameRoot:GetInstance():ResetRenderLayer()
        PViewMgr.Carmera = nil
        PViewMgr.FreeNode()
    end
end

function PViewMgr.Free()
    PViewMgr.FreeNode()
    PViewMgr.offset  = cc.p(0,0)
end

--预加载个数
function PViewMgr.PreLoadNum()
    return 3
end

--预加载资源
function PViewMgr.PreLoadRes(first)
    if first then
        PViewMgr.perload = 0
    else
        if 0 == PViewMgr.perload then
            PViewMgr.InitNode()
        end

        if 1 == PViewMgr.perload then
            PMapMgr.LoadRes()
        end

        if 2 == PViewMgr.perload then
            AudioMgr.preloadSound(AudioMgr.AmbienceSound.Fire)
        end
        PViewMgr.perload = PViewMgr.perload + 1
    end
    return PViewMgr.perload
end

--设置世界UI的显示
function PViewMgr.SetVisible(visible)
    WorldPveMgr.SetUIVisible(visible)
    MainUI.SetTopRightVisible(visible)
    -- PEvtMgr.SetVisible(visible)
    PUIMgr.SetVisible(visible)
    if PViewMgr.RootNd then
        PViewMgr.RootNd:SetVisible(visible)
    end
end

--更新地图位置
function PViewMgr.UpdateMapPos()
    local pos = PViewMgr.Carmera:GetLocalPos()
    PViewMgr.Rect.x   = -pos.x/PViewMgr.Scale
    PViewMgr.Rect.y   = -pos.y/PViewMgr.Scale
    PViewMgr.offset   =  pos

    PViewMgr.Range[1] = PViewMgr.Rect.x 
    PViewMgr.Range[2] = PViewMgr.Rect.x + PViewMgr.DsnW
    PViewMgr.Range[3] = PViewMgr.Rect.y
    PViewMgr.Range[4] = PViewMgr.Rect.y + PViewMgr.DsnW

    local borrows,returns = PRectMgr.GetBorrowReturnlist()
    PCityMgr.HandCitysLive(borrows,returns)
    PEvtMgr.HandEvtLive(borrows,returns)
    PTokenMgr.HandTokenLive(borrows,returns)
    PTipMgr.HandTipLive(borrows,returns)
    PJshlMgr.HandJshlLive(borrows,returns)
    PBwzMgr.HandBwzLive(borrows,returns)
    PRuinsMgr.HandRuinsLive(borrows,returns)
    -- WTnlMgr.UpdatePos()
    PRoadMgr.UpdatePos()
    PArmyMgr.UpdatePos()
    PHandMgr.UpdatePos()
   
    if WGroupMgr.IsInEpt() == true then
        WCcxlMgr.HandCcxlLive(borrows,returns)
    end
end

--刷新地图View
function PViewMgr.Intent()
    print("AA:Intent"..Tab2String(PViewMgr.offset))
    if PViewMgr.Carmera ~= nil then
        PViewMgr.Carmera:SetLocalPos(PViewMgr.offset)
    end
end

--刷新地图View
function PViewMgr.RefreshMapView()
    PRectMgr.ResetRectList()
    PViewMgr.UpdateMapPos()
end

--矩形区域是否在屏幕
function PViewMgr.IsRectInScreen(rect)
    return cc.rectIntersectsRect(PViewMgr.Rect,rect)
end

--矩形区域是否在屏幕
function PViewMgr.IsRangeInScreen(range)
    local intersect = not 
        (
            PViewMgr.Range[1] > range[2] or
            PViewMgr.Range[2] < range[1] or
            PViewMgr.Range[3] > range[4] or
            PViewMgr.Range[4] < range[3] 
        )
    return intersect
end

--获取RootNd child的坐标
function PViewMgr.GetNodePos(pos)
    return cc.p(pos.x - PViewMgr.Rect.x, pos.y - PViewMgr.Rect.y)
end

--转化设计分辨率坐标
function PViewMgr.GetDsnPos(pos)
    return cc.p(pos.x/PViewMgr.Scale, pos.y/PViewMgr.Scale)
end

--转化屏幕分辨率坐标
function PViewMgr.GetScnPos(pos)
    return cc.pAdd(pos,PViewMgr.GetDsnPos(PViewMgr.GetMapPos()))
end

--获取碰撞的相机移动范围
function PViewMgr.GetCarmeralRange(rect)
    local minx,miny,maxx,maxy = rect.x, rect.y, rect.x+rect.width, rect.y+rect.height
    return {PViewMgr.Width-minx, PViewMgr.Width-maxx, PViewMgr.Height-miny, PViewMgr.Height-maxy }
end

--获取节点的世界坐标
function PViewMgr.GetNodeWldPos(node)
    local rect  = node:GetAABBRect()
    local lbps1 = cc.p(rect.x,rect.y)
    local rtps1 = cc.p(rect.x+rect.w,rect.y+rect.h)
    local lbps2 = PViewMgr.Carmera:PosLocal2World(lbps1)
    local rtps2 = PViewMgr.Carmera:PosLocal2World(rtps1)
    return {x = lbps2.x, y = lbps2.y, w = rtps2.x-lbps2.x, h = rtps2.y-lbps2.y }
end

--获取地图的位置
function PViewMgr.GetMapPos()
    return PViewMgr.Carmera:GetLocalPos()
end

function PViewMgr.ClearCameraPosRecord()
    PViewMgr.offset = cc.p(0,0)
end

function PViewMgr.UpdateCameraPos(force)
    if PViewMgr.Carmera == nil and PageMgr.IsInWorldPveMgr() == false then 
        return 
    end

    if PViewMgr.offset.x == 0 and PViewMgr.offset.y == 0 then  
        local areaId = WForceArea[force or PlayerData.force]
        local areaPs = PRoadMgr.GetCityPos(areaId)
        local mapPos = cc.pAdd(cc.pMul(areaPs,-PViewMgr.Scale),cc.p(PViewMgr.Width/2,PViewMgr.Height/2))
        PViewMgr.Carmera:SetLocalPos(mapPos)
    else
        PViewMgr.Carmera:SetLocalPos(PViewMgr.offset)
    end
end

--设置地图位置(包含动作)
function PViewMgr.MoveTo(pos,quick,callback)
    if PViewMgr.Carmera == nil then 
        MainUI.ResetSearchEnemyState()
        if callback then callback() end
        return 
    end
    local topos = cc.pAdd(cc.pMul(pos,PViewMgr.Scale),cc.pMul(cc.p(-PViewMgr.Width/2,-PViewMgr.Height/2),1))
    local fmpos = cc.pMul(PViewMgr.Carmera:GetLocalPos(),-1)
    local time  = cc.pGetDistance(fmpos,topos)/10000
    if quick then
        TouchMgr.SetOffSet(topos)
        PViewMgr.UpdateMapPos()
        if callback then callback() end
    else
        TouchMgr.MoveTo(cc.pMul(topos,-1),time > 0.3 and time or 0.3,function ()
            MainUI.ResetSearchEnemyState()
            if callback then callback() end
        end)
    end
end

function PViewMgr.ShakeScreen(amplitude,delay)
    display.getRoot():RemoveAllAction()
    local shakeAmplitude = nil
    local shakeTime = nil
    if WTag.SHAKE_SCREEN_WEAK == amplitude then
        shakeAmplitude = 4
        shakeTime = 1
    elseif WTag.SHAKE_SCREEN_MIDDLE == amplitude then
        shakeAmplitude = 8
        shakeTime = 1
    elseif WTag.SHAKE_SCREEN_STRONG == amplitude then
        shakeAmplitude = 14
        shakeTime = 1
    end

    shakeAmplitude = shakeAmplitude * wolf.SystemData:GetScaleX()

    local shake = wolf.DoSequence:Create(
        wolf.DoDelayTime:Create(delay or 0),
        wolf.DoMoveBy:Create(0.03, cc.p(shakeAmplitude / 2, shakeAmplitude / 2)),
        wolf.DoMoveBy:Create(0.03, cc.p(0, - shakeAmplitude)),
        wolf.DoMoveBy:Create(0.03, cc.p(- shakeAmplitude, 0)),
        wolf.DoMoveBy:Create(0.03, cc.p(0, shakeAmplitude)),
        wolf.DoMoveBy:Create(0.03, cc.p(shakeAmplitude / 2, - shakeAmplitude / 2)))
    if shakeTime > 1 then
        shake = wolf.DoRepeat:Create(shake, shakeTime)
    end

    shake:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        display.getRoot():RemoveAllAction()
    end)
    display.getRoot():RunAction(shake)
end


return PViewMgr
