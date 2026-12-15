require "src.app.worldcross.control.CInitMgr"
CrossMgr = tableEx("CrossMgr",CrossMgr,PCore.ACTIVE.HIDE)

function CrossMgr.Init()
    --地图是否可以移动
    CrossMgr.canMove  = true
    --世界是否在运行
    CrossMgr.isActive = false
    --是否在显示
    CrossMgr.isshow   = true
    --世界移动延迟
    CrossMgr.movedelay= nil
    --跨服国别
    CrossMgr.forceId  = nil

    WRectMgr.Init()
    WViewMgr.Init()
    CrossMgr.HandleMgr("Init")
end

function CrossMgr.Free()
    CrossMgr.isshow = false
    CrossMgr.movedelay= nil
    CrossMgr.HandleMgr("Free")
    WRectMgr.Free()
    WViewMgr.Free()
    WGroupMgr.Free()
end

function CrossMgr.Start()
    WGroupMgr.Start(WGroup_CRS)
    UIActiveMgr.Start()
    WRectMgr.Start()
    WViewMgr.Start()
    CrossMgr.Show()
    TouchMgr.Start()
    MainUI.Start(MainUI.CROSS)
    CrossMgr.audioTimer = AudioMgr.GetWorldSoundPlayTimer()

    CrossMgr.HandleMgr("Start")
    CrossMgr.ToCaptial()
    CrossMgr.isActive = true
    MainUI.SetMainBtnState(true)
    AppUser.AddUpdate("CrossMgr", CrossMgr.Update)
    AppUser.AddTouch("CrossMgr",CrossMgr.TouchPress,CrossMgr.TouchRelease,CrossMgr.TouchMove)   
    WMapMgr.CheckMap()
end

function CrossMgr.Over()
    UIActiveMgr.Over()
    CrossMgr.RemoveTimer()
    WRectMgr.Over()
    WViewMgr.Over()
    CrossMgr.isActive = false
    AppUser.RemoveUpdate("CrossMgr")
    AppUser.RemoveTouch("CrossMgr")
    CrossMgr.HandleMgr("Over")
    --关闭升级页面状态
    UpgradeMgr.SetLevelUpState(false)
    FunctionNewMgr.SetLevelUpState(false)
    
    CrossMgr.CloseSound()
    if MainUI.IsLive() == true and MainUI.IsVisible() == false then
        CrossMgr.SetUIVisible(true)
    end
    CMsgMgr.LeaveWldGroup()
    MainUI.Over(MainUI.CROSS)
    TouchMgr.Over()
    WGroupMgr.Over()
end

function CrossMgr.AppResume()
    print("XP:CrossMgr.AppResume")
    if PageMgr.IsInCrossMgr() == true then
        print("XP:CrossMgr.ReqWldMsg")
        CMsgMgr.ReqWldMsg()
    end
end

function CrossMgr.AppPause()
    print("XP:CrossMgr.AppPause")
    if PageMgr.IsInCrossScene() == true then
        if PageMgr.IsInCrossMgr() == true then
            CMsgMgr.LeaveWldGroup()
        else
            print("XP:CrossMgr.SetMgrBackGround")
            PageMgr.SetMgrBackGround("CrossMgr",true)             
        end
    end
end

function CrossMgr.Hide()
    WViewMgr.SetVisible(false)
    WMenuMgr.SetVisible(false)
    CrossMgr.RemoveTimer()
    WCityMgr.CloseSound()
    CrossMgr.CloseSound()
    AppUser.RemoveTouch("CrossMgr")
end

function CrossMgr.Show()
    TouchMgr.SetMoveCompleteState()
    WViewMgr.SetVisible(true)
    WCityMgr.CheckSound()
    AppUser.AddTouch("CrossMgr",CrossMgr.TouchPress,CrossMgr.TouchRelease,CrossMgr.TouchMove)   
end

function CrossMgr.Intent()
    MainUI.Intent()
    WMapMgr.Intent()
    WHandMgr.Intent()
    WViewMgr.Intent()
    MissionBar.ShowSoftGuide()
    if GuideRes.IntentPass() then
        GuideMgr.CheckShow()
    end
    WReportMgr.Intent()
    RedPointMgr.UpdatePageRp("CrossMgr")
    CrossMgr.CheckMusic()
end

function CrossMgr.OnMsgLoadEnd()
    --开启升级页面状态
    UpgradeMgr.SetLevelUpState(true)
    
    --
    WHandMgr.InitKillNum()
    OrderMgr.OrderShow()
    UIActiveMgr.CheckShow()
    MainUI.CheckHornorGuideTips()
    CrossMgr.CheckMusic()
    WRectMgr.Display()
end

function CrossMgr.Update(delta)
    if not CrossMgr.isActive then return end
    if not WGroupMgr.IsInCrs() then return end
    CMsgMgr.ServerPush1()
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

function CrossMgr.TouchPress(x, y)
    if not CrossMgr.isActive then return end
    if not WGroupMgr.IsInCrs() then return end
    CrossMgr.isshow = true
    TouchMgr.TouchPress(x, y)
    WMenuMgr.SetVisible(false)
    WHandMgr.CloseMenu()
    WCityMgr.ClearStrategy()
    WTokenMgr.CloseTokenMenu1()
end

function CrossMgr.TouchRelease(x, y)
    if not CrossMgr.isActive then return end
    if not WGroupMgr.IsInCrs() then return end
    CrossMgr.isshow = true
    TouchMgr.TouchRelease(x, y)
    WHandMgr.CloseLines()
end

function CrossMgr.TouchMove(x, y)
    if not CrossMgr.isActive then return end
    if not WGroupMgr.IsInCrs() then return end
    if CrossMgr.isshow then
        CrossMgr.isshow = false
        CrossMgr.SetUIVisible(false)
    end
    TouchMgr.TouchMove(x, y)
end

function CrossMgr.SetUIVisible(visible)
    MainUI.SetVisible(visible)
end

function CrossMgr.HandleMgr(evt,args)
     if evt == "Init" then
        CrossMgr.mgrlist = {
            WMmMgr,     CMsgMgr,    WUIMgr,     WXgghMgr,   WMapMgr,    WRoadMgr,
            WCityMgr,   WArmyMgr,   WNTaskMgr,  WMenuMgr,   WHandMgr,   WEvtMgr,
            WDragMgr,   WTokenMgr,  WSpriteMgr, WFuncMgr,   WTJXRMgr,   WReportMgr,
            WGzksMgr,   WCardsMgr,  WTnlMgr,    WTipMgr,    WJlzbMgr,   WJshlMgr, 
            WGsccMgr,   WEftMgr,    WRydMgr,    WBwzMgr,  
        } 
        for idx,mgr in ipairs(CrossMgr.mgrlist) do
            mgr.Init()
        end
        return
    end
    for idx,mgr in ipairs(CrossMgr.mgrlist) do
        if evt == "Free"  then if mgr and mgr.Free  then mgr.Free()  end end
        if evt == "Start" then if mgr and mgr.Start then mgr.Start() end end
        if evt == "Over"  then if mgr and mgr.Over  then mgr.Over()  end end
    end
end

function CrossMgr.CheckMusic()
    local music = AudioMgr.MusicType.WorldBg
    if NationTaskUIMgr.CheckNTBegin() then
        music = AudioMgr.MusicType.BattleBg
    end
    if NationTaskUIMgr.CheckNTSoundCD() then
        music = AudioMgr.MusicType.CountryWar
    end
    AudioMgr.PlayMusic(music)
end

function CrossMgr.CloseSound()
    AudioMgr.StopAllSounds()
    if CrossMgr.audioTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(CrossMgr.audioTimer)
        CrossMgr.audioTimer = nil
    end
end

function CrossMgr.ToCaptial()
    local list = {[1] = 301,[2] = 201,[3] = 101}
    WViewMgr.MoveTo(WRoadMgr.GetCityPos(list[PlayerData.force]),true)
end

function CrossMgr.PlayerLvUp()
    WNpcMgr.CheckLevel()
end

function CrossMgr.ShowMidMap()
    PageMgr.OpenMgr("WMidMapMgr")
end

function CrossMgr.PreLoadNum()
    return WViewMgr.PreLoadNum()
end

function CrossMgr.PreLoad(first)
   return WViewMgr.PreLoadRes(first)
end

function CrossMgr.PreLoadFree()
    WMapMgr.FreeNode()
    WViewMgr.FreeNode()
    print("QY:WorldMgr.PreLoadFree")
end

function CrossMgr.IsActive()
    return CrossMgr.isActive
end

function CrossMgr.SetCanMove(canmove)
    CrossMgr.canMove = canmove
end

function CrossMgr.SetForce(force)
    CrossMgr.forceId = force
end

function CrossMgr.GetForce()
    return CrossMgr.forceId
end

--进入世界移动到指定城池
--当LoadingScene的onEnterTransitionFinish执行
--CrossMgr.Start还未执行,所以加延迟
function CrossMgr.JumpToCity(cityid)
    CrossMgr.RemoveTimer()
    WMenuMgr.SetVisible(false)
    PageMgr.EnterScene("CrossScene",nil,function ()
        CrossMgr.movedelay = Utils.Delay(function ()
            if CrossMgr.movedelay ~= nil and PageMgr.IsInCrossMgr() == true then
                WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
            end
        end,1)
    end)
end

function CrossMgr.RemoveTimer()
    if CrossMgr.movedelay ~= nil then
        wolf.TimerMgr:GetInstance():CreateTimer(CrossMgr.movedelay)
        CrossMgr.movedelay = nil
    end
end
--GM定位城池(*city cityid)
function CrossMgr.GMToCity(config)
    if PageMgr.IsInCrossMgr() == true then
        local cityid = tonumber(string.sub(config, 6))
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
    end
end

return CrossMgr
