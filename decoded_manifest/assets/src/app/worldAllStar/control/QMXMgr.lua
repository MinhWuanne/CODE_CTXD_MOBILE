-- 全明星赛世界管理

require "src.app.worldAllStar.control.QMXInitMgr"
QMXMgr = tableEx("QMXMgr",CMgr,PCore.ACTIVE.HIDE)

function QMXMgr.Init()
    --地图是否可以移动
    QMXMgr.canMove  = true
    --世界是否在运行
    QMXMgr.isActive = false
    --是否在显示
    QMXMgr.isshow   = true
    --世界移动延迟
    QMXMgr.movedelay= nil
    --全明星赛国别
    QMXMgr.forceId  = nil
    --全明星赛军师
    QMXMgr.isCounsellor  = nil

    WRectMgr.Init()
    WViewMgr.Init()
    QMXMgr.HandleMgr("Init")
end

function QMXMgr.Free()
    QMXMgr.isshow = false
    QMXMgr.movedelay= nil
    QMXMgr.HandleMgr("Free")
    WRectMgr.Free()
    WViewMgr.Free()
    WGroupMgr.Free()
end

function QMXMgr.Start(group_id)
    WGroupMgr.Start(WGroup_QMX)
    UIActiveMgr.Start()
    WRectMgr.Start()
    WViewMgr.Start()
    QMXMgr.Show()
    TouchMgr.Start()
    MainUI.Start(MainUI.QMX)
    QMXMgr.audioTimer = AudioMgr.GetWorldSoundPlayTimer()
    ChatMgr.SetPublicTrumpetAvailable(false)
    QMXMsgMgr.SetGrounpId(group_id)
    QMXMgr.HandleMgr("Start")
    QMXMgr.isActive = true
    MainUI.SetMainBtnState(true)
    AppUser.AddUpdate("QMXMgr", QMXMgr.Update)
    AppUser.AddTouch("QMXMgr",QMXMgr.TouchPress,QMXMgr.TouchRelease,QMXMgr.TouchMove)   
    WMapMgr.CheckMap()
end

function QMXMgr.Over()
    UIActiveMgr.Over()
    QMXMgr.RemoveTimer()
    WRectMgr.Over()
    WViewMgr.Over()
    QMXMgr.isActive = false
    AppUser.RemoveUpdate("QMXMgr")
    AppUser.RemoveTouch("QMXMgr")
    QMXMgr.HandleMgr("Over")
    --关闭升级页面状态
    UpgradeMgr.SetLevelUpState(false)
    FunctionNewMgr.SetLevelUpState(false)
    print("QMXMgr.Over")
    QMXMgr.CloseSound()
    if MainUI.IsLive() == true and MainUI.IsVisible() == false then
        QMXMgr.SetUIVisible(true)
    end
    QMXMsgMgr.LeaveWldGroup()
    MainUI.Over(MainUI.EPT)
    TouchMgr.Over()
    WGroupMgr.Over()
end

function QMXMgr.AppResume()
    print("XP:QMXMgr.AppResume")
    if PageMgr.IsInQMXMgr() == true then
        print("XP:QMXMgr.ReqWldMsg")
        QMXMsgMgr.ReqWldMsg()
    end
end

function QMXMgr.AppPause()
    print("XP:QMXMgr.AppPause")
    if PageMgr.IsInQMXScene() == true then
        if PageMgr.IsInQMXMgr() == true then
            QMXMsgMgr.LeaveWldGroup()
        else
            print("XP:QMXMgr.SetMgrBackGround")
            PageMgr.SetMgrBackGround("QMXMgr",true)             
        end
    end
end

function QMXMgr.Hide()
    WViewMgr.SetVisible(false)
    WMenuMgr.SetVisible(false)
    QMXMgr.RemoveTimer()
    WCityMgr.CloseSound()
    QMXMgr.CloseSound()
    AppUser.RemoveTouch("QMXMgr")
end

function QMXMgr.Show()
    TouchMgr.SetMoveCompleteState()
    WViewMgr.SetVisible(true)
    WCityMgr.CheckSound()
    AppUser.AddTouch("QMXMgr",QMXMgr.TouchPress,QMXMgr.TouchRelease,QMXMgr.TouchMove)   
end

function QMXMgr.Intent()
    MainUI.Intent()
    WMapMgr.Intent()
    WHandMgr.Intent()
    WViewMgr.Intent()
    MissionBar.ShowSoftGuide()
    if GuideRes.IntentPass() then
        GuideMgr.CheckShow()
    end
    WReportMgr.Intent()
    RedPointMgr.UpdatePageRp("QMXMgr")
    QMXMgr.CheckMusic()
end

function QMXMgr.OnMsgLoadEnd()
    --开启升级页面状态
    UpgradeMgr.SetLevelUpState(true)
    WHandMgr.InitKillNum()
    OrderMgr.OrderShow()
    UIActiveMgr.CheckShow()
    MainUI.CheckHornorGuideTips()
    QMXMgr.CheckMusic()
    WRectMgr.Display()
end

function QMXMgr.Update(delta)
    if not QMXMgr.isActive then return end
    if not WGroupMgr.IsInQMX() then return end
    QMXMsgMgr.ServerPush1()
    WMmMgr.Update(delta)
    TouchMgr.Update(delta)
    WCityMgr.Update(delta)
    WArmyMgr.Update(delta)
    WRoadMgr.Update(delta)
    WNTaskMgr.Update(delta)
    WEvtMgr.Update(delta)
    WNpcMgr.Update(delta)
    WTokenMgr.Update(delta)
    WTJXRMgr.Update(delta)
    WGzksMgr.Update(delta)
    WTipMgr.Update(delta)
    WGsccMgr.Update(delta)
end

function QMXMgr.TouchPress(x, y)
    if not QMXMgr.isActive then return end
    if not WGroupMgr.IsInQMX() then return end
    QMXMgr.isshow = true
    TouchMgr.TouchPress(x, y)
    WMenuMgr.SetVisible(false)
    WHandMgr.CloseMenu()
    WCityMgr.ClearStrategy()
    WTokenMgr.CloseTokenMenu1()
end

function QMXMgr.TouchRelease(x, y)
    if not QMXMgr.isActive then return end
    if not WGroupMgr.IsInQMX() then return end
    QMXMgr.isshow = true
    TouchMgr.TouchRelease(x, y)
    WHandMgr.CloseLines()
end

function QMXMgr.TouchMove(x, y)
    if not QMXMgr.isActive then return end
    if not WGroupMgr.IsInQMX() then return end
    if QMXMgr.isshow then
        QMXMgr.isshow = false
        QMXMgr.SetUIVisible(false)
    end
    TouchMgr.TouchMove(x, y)
end

function QMXMgr.SetUIVisible(visible)
    MainUI.SetVisible(visible)
end

function QMXMgr.HandleMgr(evt,args)
     if evt == "Init" then
        QMXMgr.mgrlist = {
            WMmMgr,     QMXMsgMgr,    WUIMgr,     WXgghMgr,     WMapMgr,      WRoadMgr,   
            WJjbhMgr,   WCityMgr,   WArmyMgr,   WFogMgr,      WNTaskMgr,    WMenuMgr,   
            WHandMgr,   WEvtMgr,    WDragMgr,   WTokenMgr,    WSpriteMgr,   WFuncMgr,  
            WTJXRMgr,   WReportMgr, WGzksMgr,   WCardsMgr,    WTnlMgr,      WTipMgr,    
            WJlzbMgr,   WJshlMgr,   WGsccMgr,   WEftMgr,      WRydMgr,      WBwzMgr,      
            WCcxlMgr,   WRuinsMgr,
        } 
        for idx,mgr in ipairs(QMXMgr.mgrlist) do
            mgr.Init()
        end
        return
    end
    for idx,mgr in ipairs(QMXMgr.mgrlist) do
        if evt == "Free"  then if mgr and mgr.Free  then mgr.Free()  end end
        if evt == "Start" then if mgr and mgr.Start then mgr.Start() end end
        if evt == "Over"  then if mgr and mgr.Over  then mgr.Over()  end end
    end
end

function QMXMgr.CheckMusic()
    local music = AudioMgr.MusicType.WorldBg
    if NationTaskUIMgr.CheckNTBegin() then
        music = AudioMgr.MusicType.BattleBg
    end
    if NationTaskUIMgr.CheckNTSoundCD() then
        music = AudioMgr.MusicType.CountryWar
    end
    AudioMgr.PlayMusic(music)
end

function QMXMgr.CloseSound()
    AudioMgr.StopAllSounds()
    if QMXMgr.audioTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(QMXMgr.audioTimer)
        QMXMgr.audioTimer = nil
    end
end

function QMXMgr.PlayerLvUp()
    WNpcMgr.CheckLevel()
end

function QMXMgr.ShowMidMap()
    PageMgr.OpenMgr("WMidMapMgr")
end

function QMXMgr.PreLoadNum()
    return WViewMgr.PreLoadNum()
end

function QMXMgr.PreLoad(first)
   return WViewMgr.PreLoadRes(first)
end

function QMXMgr.PreLoadFree()
    WMapMgr.FreeNode()
    WViewMgr.FreeNode()
    print("QY:WorldMgr.PreLoadFree")
end

function QMXMgr.IsActive()
    return QMXMgr.isActive
end

function QMXMgr.SetCanMove(canmove)
    QMXMgr.canMove = canmove
end

function QMXMgr.SetForce(force)
    QMXMgr.forceId = force
end

function QMXMgr.GetForce()
    return QMXMgr.forceId
end

--进入世界移动到指定城池
--当LoadingScene的onEnterTransitionFinish执行
--QMXMgr.Start还未执行,所以加延迟
function QMXMgr.JumpToCity(cityid)
    QMXMgr.RemoveTimer()
    WMenuMgr.SetVisible(false)
    PageMgr.EnterScene("QMXScene",nil,function ()
        QMXMgr.movedelay = Utils.Delay(function ()
            if QMXMgr.movedelay ~= nil and PageMgr.IsInQMXMgr() == true then
                WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
            end
        end,1)
    end)
end

function QMXMgr.RemoveTimer()
    if QMXMgr.movedelay ~= nil then
        wolf.TimerMgr:GetInstance():CreateTimer(QMXMgr.movedelay)
        QMXMgr.movedelay = nil
    end
end
--GM定位城池(*city cityid)
function QMXMgr.GMToCity(config)
    if PageMgr.IsInQMXMgr() == true then
        local cityid = tonumber(string.sub(config, 6))
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
    end
end

-- 军师设置
function QMXMgr.SetIsCounsellor(counsellor)
    QMXMgr.isCounsellor = counsellor
end

-- 是否是军师
function QMXMgr.GetIsCounsellor()
    return QMXMgr.isCounsellor
end

return QMXMgr
