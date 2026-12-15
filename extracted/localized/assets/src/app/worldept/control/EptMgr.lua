require "src.app.worldept.control.EInitMgr"
EptMgr = tableEx("EptMgr",EptMgr,PCore.ACTIVE.HIDE)

function EptMgr.Init()
    --地图是否可以移动
    EptMgr.canMove  = true
    --世界是否在运行
    EptMgr.isActive = false
    --是否在显示
    EptMgr.isshow   = true
    --世界移动延迟
    EptMgr.movedelay= nil
    --跨服国别
    EptMgr.forceId  = nil

    WRectMgr.Init()
    WViewMgr.Init()
    EptMgr.HandleMgr("Init")
end

function EptMgr.Free()
    EptMgr.isshow = false
    EptMgr.movedelay= nil
    EptMgr.HandleMgr("Free")
    WRectMgr.Free()
    WViewMgr.Free()
    WGroupMgr.Free()
end

function EptMgr.Start()
    WGroupMgr.Start(WGroup_EPT)
    UIActiveMgr.Start()
    WRectMgr.Start()
    WViewMgr.Start()
    EptMgr.Show()
    TouchMgr.Start()
    MainUI.Start(MainUI.EPT)
    EptMgr.audioTimer = AudioMgr.GetWorldSoundPlayTimer()
    ChatMgr.SetPublicTrumpetAvailable(false)
   
    EptMgr.HandleMgr("Start")
    EptMgr.isActive = true
    MainUI.SetMainBtnState(true)
    AppUser.AddUpdate("EptMgr", EptMgr.Update)
    AppUser.AddTouch("EptMgr",EptMgr.TouchPress,EptMgr.TouchRelease,EptMgr.TouchMove)   
    WMapMgr.CheckMap()
end

function EptMgr.Over()
    UIActiveMgr.Over()
    EptMgr.RemoveTimer()
    WRectMgr.Over()
    WViewMgr.Over()
    EptMgr.isActive = false
    AppUser.RemoveUpdate("EptMgr")
    AppUser.RemoveTouch("EptMgr")
    EptMgr.HandleMgr("Over")
    --关闭升级页面状态
    UpgradeMgr.SetLevelUpState(false)
    FunctionNewMgr.SetLevelUpState(false)
    
    EptMgr.CloseSound()
    if MainUI.IsLive() == true and MainUI.IsVisible() == false then
        EptMgr.SetUIVisible(true)
    end
    EMsgMgr.LeaveWldGroup()
    MainUI.Over(MainUI.EPT)
    TouchMgr.Over()
    WGroupMgr.Over()
end

function EptMgr.AppResume()
    print("XP:EptMgr.AppResume")
    if PageMgr.IsInEptMgr() == true then
        print("XP:EptMgr.ReqWldMsg")
        EMsgMgr.ReqWldMsg()
    end
end

function EptMgr.AppPause()
    print("XP:EptMgr.AppPause")
    if PageMgr.IsInEptScene() == true then
        if PageMgr.IsInEptMgr() == true then
            EMsgMgr.LeaveWldGroup()
        else
            print("XP:EptMgr.SetMgrBackGround")
            PageMgr.SetMgrBackGround("EptMgr",true)             
        end
    end
end

function EptMgr.Hide()
    WViewMgr.SetVisible(false)
    WMenuMgr.SetVisible(false)
    EptMgr.RemoveTimer()
    WCityMgr.CloseSound()
    EptMgr.CloseSound()
    AppUser.RemoveTouch("EptMgr")
end

function EptMgr.Show()
    TouchMgr.SetMoveCompleteState()
    WViewMgr.SetVisible(true)
    WCityMgr.CheckSound()
    AppUser.AddTouch("EptMgr",EptMgr.TouchPress,EptMgr.TouchRelease,EptMgr.TouchMove)   
end

function EptMgr.Intent()
    MainUI.Intent()
    WMapMgr.Intent()
    WHandMgr.Intent()
    WViewMgr.Intent()
    MissionBar.ShowSoftGuide()
    if GuideRes.IntentPass() then
        GuideMgr.CheckShow()
    end
    WReportMgr.Intent()
    RedPointMgr.UpdatePageRp("EptMgr")
    EptMgr.CheckMusic()
end

function EptMgr.OnMsgLoadEnd()
    --开启升级页面状态
    UpgradeMgr.SetLevelUpState(true)
    WHandMgr.InitKillNum()
    OrderMgr.OrderShow()
    UIActiveMgr.CheckShow()
    MainUI.CheckHornorGuideTips()
    EptMgr.CheckMusic()
    WRectMgr.Display()
end

function EptMgr.Update(delta)
    if not EptMgr.isActive then return end
    if not WGroupMgr.IsInEpt() then return end
    EMsgMgr.ServerPush1()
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

function EptMgr.TouchPress(x, y)
    if not EptMgr.isActive then return end
    if not WGroupMgr.IsInEpt() then return end
    EptMgr.isshow = true
    TouchMgr.TouchPress(x, y)
    WMenuMgr.SetVisible(false)
    WHandMgr.CloseMenu()
    WCityMgr.ClearStrategy()
    WTokenMgr.CloseTokenMenu1()
end

function EptMgr.TouchRelease(x, y)
    if not EptMgr.isActive then return end
    if not WGroupMgr.IsInEpt() then return end
    EptMgr.isshow = true
    TouchMgr.TouchRelease(x, y)
    WHandMgr.CloseLines()
end

function EptMgr.TouchMove(x, y)
    if not EptMgr.isActive then return end
    if not WGroupMgr.IsInEpt() then return end
    if EptMgr.isshow then
        EptMgr.isshow = false
        EptMgr.SetUIVisible(false)
    end
    TouchMgr.TouchMove(x, y)
end

function EptMgr.SetUIVisible(visible)
    MainUI.SetVisible(visible)
end

function EptMgr.HandleMgr(evt,args)
     if evt == "Init" then
        EptMgr.mgrlist = {
            WMmMgr,     EMsgMgr,    WUIMgr,     WXgghMgr,     WMapMgr,      WRoadMgr,   
            WJjbhMgr,   WCityMgr,   WArmyMgr,   WFogMgr,      WNTaskMgr,    WMenuMgr,   
            WHandMgr,   WEvtMgr,    WDragMgr,   WTokenMgr,    WSpriteMgr,   WFuncMgr,  
            WTJXRMgr,   WReportMgr, WGzksMgr,   WCardsMgr,    WTnlMgr,      WTipMgr,    
            WJlzbMgr,   WJshlMgr,   WGsccMgr,   WEftMgr,      WRydMgr,      WBwzMgr,      
            WCcxlMgr,   WRuinsMgr,  WKfyzMgr,
        } 
        for idx,mgr in ipairs(EptMgr.mgrlist) do
            mgr.Init()
        end
        return
    end
    for idx,mgr in ipairs(EptMgr.mgrlist) do
        if evt == "Free"  then if mgr and mgr.Free  then mgr.Free()  end end
        if evt == "Start" then if mgr and mgr.Start then mgr.Start() end end
        if evt == "Over"  then if mgr and mgr.Over  then mgr.Over()  end end
    end
end

function EptMgr.CheckMusic()
    local music = AudioMgr.MusicType.WorldBg
    if NationTaskUIMgr.CheckNTBegin() then
        music = AudioMgr.MusicType.BattleBg
    end
    if NationTaskUIMgr.CheckNTSoundCD() then
        music = AudioMgr.MusicType.CountryWar
    end
    AudioMgr.PlayMusic(music)
end

function EptMgr.CloseSound()
    AudioMgr.StopAllSounds()
    if EptMgr.audioTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(EptMgr.audioTimer)
        EptMgr.audioTimer = nil
    end
end

function EptMgr.PlayerLvUp()
    WNpcMgr.CheckLevel()
end

function EptMgr.ShowMidMap()
    PageMgr.OpenMgr("WMidMapMgr")
end

function EptMgr.PreLoadNum()
    return WViewMgr.PreLoadNum()
end

function EptMgr.PreLoad(first)
   return WViewMgr.PreLoadRes(first)
end

function EptMgr.PreLoadFree()
    WMapMgr.FreeNode()
    WViewMgr.FreeNode()
    print("QY:WorldMgr.PreLoadFree")
end

function EptMgr.IsActive()
    return EptMgr.isActive
end

function EptMgr.SetCanMove(canmove)
    EptMgr.canMove = canmove
end

function EptMgr.SetForce(force)
    EptMgr.forceId = force
end

function EptMgr.GetForce()
    return EptMgr.forceId
end

--进入世界移动到指定城池
--当LoadingScene的onEnterTransitionFinish执行
--EptMgr.Start还未执行,所以加延迟
function EptMgr.JumpToCity(cityid)
    EptMgr.RemoveTimer()
    WMenuMgr.SetVisible(false)
    PageMgr.EnterScene("EptScene",nil,function ()
        EptMgr.movedelay = Utils.Delay(function ()
            if EptMgr.movedelay ~= nil and PageMgr.IsInEptMgr() == true then
                WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
            end
        end,1)
    end)
end

function EptMgr.RemoveTimer()
    if EptMgr.movedelay ~= nil then
        wolf.TimerMgr:GetInstance():CreateTimer(EptMgr.movedelay)
        EptMgr.movedelay = nil
    end
end
--GM定位城池(*city cityid)
function EptMgr.GMToCity(config)
    if PageMgr.IsInEptMgr() == true then
        local cityid = tonumber(string.sub(config, 6))
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
    end
end

return EptMgr
