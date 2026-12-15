--世界UI分层模块
WViewMgr = WViewMgr or {}

function WViewMgr.Init()
    --屏幕宽
    WViewMgr.Width  = wolf.SystemData:GetScreenW()
    --屏幕高
    WViewMgr.Height = wolf.SystemData:GetScreenH()
    --地图缩放
    WViewMgr.Scale  = wolf.SystemData:GetScaleMin()
    --设计宽高中
    WViewMgr.DsnW   = WViewMgr.Width/WViewMgr.Scale
    WViewMgr.DsnH   = WViewMgr.Height/WViewMgr.Scale
    WViewMgr.DsnC   = cc.p(WViewMgr.DsnW/2, WViewMgr.DsnH/2)
    --地图范围
    WViewMgr.Rect   = {x=0, y=0, width= WViewMgr.DsnW, height= WViewMgr.DsnH}
    --地图范围
    WViewMgr.Range  = {0,0,0,0}

    WViewMgr.records = {}
    WViewMgr.offset  = cc.p(0,0)
end

function WViewMgr.InitNode()
    WViewMgr.Carmera = wolf.GameRoot:GetInstance():GetRootRenderLayerGame()

    WViewMgr.RootNd = display.newNode()
    WViewMgr.RootNd:NotReleaseByParent()
    display.getRootGame():AddChild(WViewMgr.RootNd)

    --1.1背景
    WViewMgr.MapBg  = display.newNode()
    WViewMgr.MapBg:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.MapBg)

    --1.2地图
    WViewMgr.MapNd  = display.newNode()
    WViewMgr.MapNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.MapNd)

    --2.1:Path
    WViewMgr.RoadNd = display.newNode()
    WViewMgr.RoadNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.RoadNd)

    --2.1.0 Turnnel
    WViewMgr.BRoadNd = display.newNode()
    WViewMgr.BRoadNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.BRoadNd)

    --2.1.1宝箱
    WViewMgr.BoxNd = display.newNode()
    WViewMgr.BoxNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.BoxNd)

    --2.1.2世界特效
    WViewMgr.EFTNd = display.newNode()
    WViewMgr.EFTNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.EFTNd)

    --2.2:City
    WViewMgr.CityNd = display.newNode()
    WViewMgr.CityNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.CityNd)

    --2.2.1天降祥瑞
    WViewMgr.TJXRNd = display.newNode()
    WViewMgr.TJXRNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.TJXRNd)

    --2.2.1.0废墟
    WViewMgr.RUINSNd = display.newNode()
    WViewMgr.RUINSNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.RUINSNd)

    --2.2.2.0宝马押送
    WViewMgr.BMYSNd  = display.newNode()
    WViewMgr.BMYSNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.BMYSNd)

    --2.2.2.1事件
    WViewMgr.EtNd  = display.newNode()
    WViewMgr.EtNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.EtNd)

    --2.2.2.2组队任务
    WViewMgr.ZdNd  = display.newNode()
    WViewMgr.ZdNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.ZdNd)

    --2.3:Army
    WViewMgr.ArmyNd = display.newNode()
    WViewMgr.ArmyNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.ArmyNd)

    --2.3.1令牌
    WViewMgr.TkNd  = display.newNode()
    WViewMgr.TkNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.TkNd)

    --2.3.2:幻影和官员令特效
    WViewMgr.EfNd = display.newNode()
    WViewMgr.EfNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.EfNd)

    --2.3.2.1军师号令
    WViewMgr.JSHLNd = display.newNode()
    WViewMgr.JSHLNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.JSHLNd)

    --2.3.3国战开始
    WViewMgr.GZNd = display.newNode()
    WViewMgr.GZNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.GZNd)

    --2.3.4募兵区域
    WViewMgr.MBNd  = display.newNode()
    WViewMgr.MBNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.MBNd)

    --2.3.4.0包围战
    WViewMgr.BwzNd  = display.newNode()
    WViewMgr.BwzNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.BwzNd)

    --2.3.4.1 闪电战
    WViewMgr.GSCCNd= display.newNode()
    WViewMgr.GSCCNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.GSCCNd)

    --2.3.4.2 资源部队
    WViewMgr.ZYBDNd= display.newNode()
    WViewMgr.ZYBDNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.ZYBDNd)

    --2.4.0 小动画
    WViewMgr.XDHNd= display.newNode()
    WViewMgr.XDHNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.XDHNd)

    --2.4.1:Fog
    WViewMgr.FogNd = display.newNode()
    WViewMgr.FogNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.FogNd)

    --2.5.1提醒
    WViewMgr.MindNd = display.newNode()
    WViewMgr.MindNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.MindNd)

    --2.6国家任务
    WViewMgr.NTNd = display.newNode()
    WViewMgr.NTNd:SetCreateRenderLayer(true)
    WViewMgr.RootNd:AddChild(WViewMgr.NTNd)

    WUIMgr.InitNode()

    --设置地图的缩放
    WViewMgr.RootNd:SetLocalScale(cc.p(WViewMgr.Scale, WViewMgr.Scale))
    WViewMgr.RootNd:Hide()
end

function WViewMgr.FreeNode()
    WViewMgr.records = {}
    WViewMgr.Range   = {}
    if WViewMgr.RootNd then
        WViewMgr.RootNd:UnActive()
        WViewMgr.RootNd = nil
    end
end

function WViewMgr.Start()
    WViewMgr.RootNd:Show()

    WViewMgr.Carmera:UseChangedEvent()
    WViewMgr.Carmera:AddEventLua(Evt.Evt_Core_Entity_Transform_Changed,function()
        local name = PageMgr.GetCurMgrName()
        if name == "WorldMgr" or name == "CrossMgr" or name == "WMidMapMgr" or name == "EptMgr" or name == "CFTMgr" then
            WViewMgr.UpdateMapPos()
            WDragMgr.CloseDrag(true) 
            WMenuMgr.SetVisible(false)
        end
    end)

    TouchMgr.SetContainerRect(WViewMgr.Carmera, WMapMgr.mapsize, function(touchType, touchPos) 
        if touchType == TouchType.Touch_Move_End then
            WorldMgr.SetUIVisible(true)
            WCityMgr.CheckSound()
        end
        --1.优先级1
        if WBoxMgr.IsTouchInBox(touchType,touchPos) then
            return
        end
        if WZdrwMgr.IsTouchInZdrw(touchType,touchPos) then
            return
        end
        if WEvtMgr.IsTouchInEvt(touchType,touchPos) then
            return
        end
	if WMzTipMgr.IsTouchInEvt(touchType,touchPos) then
            return
        end
        if WHjrwMgr.IsTouchInEvt(touchType,touchPos) then
            return
        end
        if WYsbdMgr.IsTouchInYsbd(touchType,touchPos) then
            return
        end
        --2.优先级2
        if touchType == TouchType.Touch_Release then
            if WCityMgr.SelectCity(touchPos.x, touchPos.y) == false then 
                WorldMgr.SetUIVisible(true) 
            end
        end
    end)
end

function WViewMgr.Over()
    if WViewMgr.Carmera ~= nil then
        WViewMgr.Carmera:RemoveEventLua(Evt.Evt_Core_Entity_Transform_Changed)
        wolf.GameRoot:GetInstance():ResetRenderLayer()
        WViewMgr.Carmera = nil
        WViewMgr.FreeNode()
    end
end

function WViewMgr.Free()
    WViewMgr.FreeNode()
    WViewMgr.offset  = cc.p(0,0)
end

--预加载个数
function WViewMgr.PreLoadNum()
    return 3
end

--预加载资源
function WViewMgr.PreLoadRes(first)
    if first then
        WViewMgr.perload = 0
    else
        if 0 == WViewMgr.perload then
            WViewMgr.InitNode()
        end

        if 1 == WViewMgr.perload then
            WMapMgr.LoadRes()
        end

        if 2 == WViewMgr.perload then
            AudioMgr.preloadSound(AudioMgr.AmbienceSound.Fire)
        end
        WViewMgr.perload = WViewMgr.perload + 1
    end
    return WViewMgr.perload
end

--设置世界UI的显示
function WViewMgr.SetVisible(visible)
    WorldMgr.SetUIVisible(visible)
    MainUI.SetTopRightVisible(visible)
    WEvtMgr.SetVisible(visible)
    WUIMgr.SetVisible(visible)
    if WViewMgr.RootNd then
        WViewMgr.RootNd:SetVisible(visible)
    end
end

--更新地图位置
function WViewMgr.UpdateMapPos()
    local pos = WViewMgr.Carmera:GetLocalPos()
    WViewMgr.Rect.x   = -pos.x/WViewMgr.Scale
    WViewMgr.Rect.y   = -pos.y/WViewMgr.Scale
    WViewMgr.offset   =  pos

    WViewMgr.Range[1] = WViewMgr.Rect.x 
    WViewMgr.Range[2] = WViewMgr.Rect.x + WViewMgr.DsnW
    WViewMgr.Range[3] = WViewMgr.Rect.y
    WViewMgr.Range[4] = WViewMgr.Rect.y + WViewMgr.DsnW

    local borrows,returns = WRectMgr.GetBorrowReturnlist()
    WCityMgr.HandCitysLive(borrows,returns)
    WMzTipMgr.HandMzTipLive(borrows,returns)
    WEvtMgr.HandEvtLive(borrows,returns)
    WHjrwMgr.HandHjrwLive(borrows,returns)
    WTokenMgr.HandTokenLive(borrows,returns)
    WTJXRMgr.HandTjxrLive(borrows,returns)
    WTipMgr.HandTipLive(borrows,returns)
    WJshlMgr.HandJshlLive(borrows,returns)
    WGsccMgr.HandGsccLive(borrows,returns)
    WBwzMgr.HandBwzLive(borrows,returns)
    WRuinsMgr.HandRuinsLive(borrows,returns)
    WZdrwMgr.HandZdrwLive(borrows,returns)
    WJtxtMgr.HandJtxtLive(borrows,returns)

    WTnlMgr.UpdatePos()
    WRoadMgr.UpdatePos()
    WArmyMgr.UpdatePos()
    WFogMgr.UpdatePos()
    WMiniMgr.UpdatePos()
    WArrowMgr.UpdatePos()
    WHandMgr.UpdatePos()
    WBoxMgr.UpdatePos()
    WEftMgr.UpdatePos()

    if WGroupMgr.IsInWld() == true then
        WYsbdMgr.HandYsbdLive(borrows,returns)
        WHsmbMgr.HandHsmbLive(borrows,returns)
        WZybdMgr.HandZybdLive(borrows,returns)
        WHszcMgr.UpdatePos()
    end
    if WGroupMgr.IsInEpt() == true then
        WCcxlMgr.HandCcxlLive(borrows,returns)
    end
end

--刷新地图View
function WViewMgr.Intent()
    print("AA:Intent"..Tab2String(WViewMgr.offset))
    if WViewMgr.Carmera ~= nil then
        WViewMgr.Carmera:SetLocalPos(WViewMgr.offset)
    end
end

--刷新地图View
function WViewMgr.RefreshMapView()
    WRectMgr.ResetRectList()
    WViewMgr.UpdateMapPos()
end

--矩形区域是否在屏幕
function WViewMgr.IsRectInScreen(rect)
    return cc.rectIntersectsRect(WViewMgr.Rect,rect)
end

--矩形区域是否在屏幕
function WViewMgr.IsRangeInScreen(range)
    local intersect = not 
        (
            WViewMgr.Range[1] > range[2] or
            WViewMgr.Range[2] < range[1] or
            WViewMgr.Range[3] > range[4] or
            WViewMgr.Range[4] < range[3] 
        )
    return intersect
end

--获取RootNd child的坐标
function WViewMgr.GetNodePos(pos)
    return cc.p(pos.x - WViewMgr.Rect.x, pos.y - WViewMgr.Rect.y)
end

--转化设计分辨率坐标
function WViewMgr.GetDsnPos(pos)
    return cc.p(pos.x/WViewMgr.Scale, pos.y/WViewMgr.Scale)
end

--转化屏幕分辨率坐标
function WViewMgr.GetScnPos(pos)
    return cc.pAdd(pos,WViewMgr.GetDsnPos(WViewMgr.GetMapPos()))
end

--获取碰撞的相机移动范围
function WViewMgr.GetCarmeralRange(rect)
    local minx,miny,maxx,maxy = rect.x, rect.y, rect.x+rect.width, rect.y+rect.height
    return {WViewMgr.Width-minx, WViewMgr.Width-maxx, WViewMgr.Height-miny, WViewMgr.Height-maxy }
end

--获取节点的世界坐标
function WViewMgr.GetNodeWldPos(node)
    local rect  = node:GetAABBRect()
    local lbps1 = cc.p(rect.x,rect.y)
    local rtps1 = cc.p(rect.x+rect.w,rect.y+rect.h)
    local lbps2 = WViewMgr.Carmera:PosLocal2World(lbps1)
    local rtps2 = WViewMgr.Carmera:PosLocal2World(rtps1)
    return {x = lbps2.x, y = lbps2.y, w = rtps2.x-lbps2.x, h = rtps2.y-lbps2.y }
end

--获取地图的位置
function WViewMgr.GetMapPos()
    return WViewMgr.Carmera:GetLocalPos()
end

function WViewMgr.ClearCameraPosRecord()
    WViewMgr.offset = cc.p(0,0)
end

function WViewMgr.UpdateCameraPos(force,city_id)
    if WViewMgr.Carmera == nil and PageMgr.IsInWorldMgr() == false then 
        return 
    end

    if WViewMgr.offset.x == 0 and WViewMgr.offset.y == 0 then
        local areaId = nil
        if city_id then
            areaId = city_id
        else
            areaId = WForceArea[force or PlayerData.force]
        end
        local areaPs = WRoadMgr.GetCityPos(areaId)
        local mapPos = cc.pAdd(cc.pMul(areaPs,-WViewMgr.Scale),cc.p(WViewMgr.Width/2,WViewMgr.Height/2))
        WViewMgr.Carmera:SetLocalPos(mapPos)
    else
        WViewMgr.Carmera:SetLocalPos(WViewMgr.offset)
    end
end

--设置地图位置(包含动作)
function WViewMgr.MoveTo(pos,quick,callback)
    if WViewMgr.Carmera == nil then 
        MainUI.ResetSearchEnemyState()
        if callback then callback() end
        return 
    end
    local topos = cc.pAdd(cc.pMul(pos,WViewMgr.Scale),cc.pMul(cc.p(-WViewMgr.Width/2,-WViewMgr.Height/2),1))
    local fmpos = cc.pMul(WViewMgr.Carmera:GetLocalPos(),-1)
    local time  = cc.pGetDistance(fmpos,topos)/10000
    if quick then
        TouchMgr.SetOffSet(topos)
        WViewMgr.UpdateMapPos()
        if callback then callback() end
    else
        TouchMgr.MoveTo(cc.pMul(topos,-1),time > 0.3 and time or 0.3,function ()
            MainUI.ResetSearchEnemyState()
            if callback then callback() end
        end)
    end
end

function WViewMgr.ShakeScreen(amplitude,delay)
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


return WViewMgr
