require "src.app.worldconfrontation.control.CFTInitMgr"
CFTMgr = tableEx("CFTMgr",CMgr,PCore.ACTIVE.HIDE)

function CFTMgr.Init()
    --地图是否可以移动
    CFTMgr.canMove  = true
    --世界是否在运行
    CFTMgr.isActive = false
    --是否在显示
    CFTMgr.isshow   = true
    --世界移动延迟
    CFTMgr.movedelay= nil
    --跨服国别
    CFTMgr.forceId  = nil

    WRectMgr.Init()
    WViewMgr.Init()
    CFTMgr.HandleMgr("Init")
end

function CFTMgr.Free()
    CFTMgr.isshow = false
    CFTMgr.movedelay= nil
    CFTMgr.HandleMgr("Free")
    WRectMgr.Free()
    WViewMgr.Free()
    WGroupMgr.Free()
end

function CFTMgr.Start(cross_id)
    WGroupMgr.Start(WGroup_CFT)
    UIActiveMgr.Start()
    WRectMgr.Start()
    WViewMgr.Start()
    CFTMgr.Show()
    TouchMgr.Start()
    MainUI.Start(MainUI.CFT)
    CFTMgr.audioTimer = AudioMgr.GetWorldSoundPlayTimer()
    ChatMgr.SetPublicTrumpetAvailable(false)
    CFTMsgMgr.SetCorssId(cross_id)
    CFTMgr.HandleMgr("Start")
    CFTMgr.isActive = true
    MainUI.SetMainBtnState(true)
    AppUser.AddUpdate("CFTMgr", CFTMgr.Update)
    AppUser.AddTouch("CFTMgr",CFTMgr.TouchPress,CFTMgr.TouchRelease,CFTMgr.TouchMove)   
    WMapMgr.CheckMap()
end

function CFTMgr.Over()
    UIActiveMgr.Over()
    CFTMgr.RemoveTimer()
    WRectMgr.Over()
    WViewMgr.Over()
    CFTMgr.isActive = false
    AppUser.RemoveUpdate("CFTMgr")
    AppUser.RemoveTouch("CFTMgr")
    CFTMgr.HandleMgr("Over")
    --关闭升级页面状态
    UpgradeMgr.SetLevelUpState(false)
    FunctionNewMgr.SetLevelUpState(false)
    print("CFTMgr.Over")
    CFTMgr.CloseSound()
    if MainUI.IsLive() == true and MainUI.IsVisible() == false then
        CFTMgr.SetUIVisible(true)
    end
    CFTMsgMgr.LeaveWldGroup()
    MainUI.Over(MainUI.EPT)
    TouchMgr.Over()
    WGroupMgr.Over()
end

function CFTMgr.AppResume()
    print("XP:CFTMgr.AppResume")
    if PageMgr.IsInCFTMgr() == true then
        print("XP:CFTMgr.ReqWldMsg")
        CFTMsgMgr.ReqWldMsg()
    end
end

function CFTMgr.AppPause()
    print("XP:CFTMgr.AppPause")
    if PageMgr.IsInCFTScene() == true then
        if PageMgr.IsInCFTMgr() == true then
            CFTMsgMgr.LeaveWldGroup()
        else
            print("XP:CFTMgr.SetMgrBackGround")
            PageMgr.SetMgrBackGround("CFTMgr",true)             
        end
    end
end

function CFTMgr.Hide()
    WViewMgr.SetVisible(false)
    WMenuMgr.SetVisible(false)
    CFTMgr.RemoveTimer()
    WCityMgr.CloseSound()
    CFTMgr.CloseSound()
    AppUser.RemoveTouch("CFTMgr")
end

function CFTMgr.Show()
    TouchMgr.SetMoveCompleteState()
    WViewMgr.SetVisible(true)
    WCityMgr.CheckSound()
    AppUser.AddTouch("CFTMgr",CFTMgr.TouchPress,CFTMgr.TouchRelease,CFTMgr.TouchMove)   
end

function CFTMgr.Intent()
    MainUI.Intent()
    WMapMgr.Intent()
    WHandMgr.Intent()
    WViewMgr.Intent()
    MissionBar.ShowSoftGuide()
    if GuideRes.IntentPass() then
        GuideMgr.CheckShow()
    end
    WReportMgr.Intent()
    RedPointMgr.UpdatePageRp("CFTMgr")
    CFTMgr.CheckMusic()
end

function CFTMgr.OnMsgLoadEnd()
    --开启升级页面状态
    UpgradeMgr.SetLevelUpState(true)
    WHandMgr.InitKillNum()
    OrderMgr.OrderShow()
    UIActiveMgr.CheckShow()
    MainUI.CheckHornorGuideTips()
    CFTMgr.CheckMusic()
    WRectMgr.Display()
end

function CFTMgr.Update(delta)
    if not CFTMgr.isActive then return end
    if not WGroupMgr.IsInCFT() then return end
    CFTMsgMgr.ServerPush1()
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

function CFTMgr.TouchPress(x, y)
    if not CFTMgr.isActive then return end
    if not WGroupMgr.IsInCFT() then return end
    CFTMgr.isshow = true
    TouchMgr.TouchPress(x, y)
    WMenuMgr.SetVisible(false)
    WHandMgr.CloseMenu()
    WCityMgr.ClearStrategy()
    WTokenMgr.CloseTokenMenu1()
end

function CFTMgr.TouchRelease(x, y)
    if not CFTMgr.isActive then return end
    if not WGroupMgr.IsInCFT() then return end
    CFTMgr.isshow = true
    TouchMgr.TouchRelease(x, y)
    WHandMgr.CloseLines()
end

function CFTMgr.TouchMove(x, y)
    if not CFTMgr.isActive then return end
    if not WGroupMgr.IsInCFT() then return end
    if CFTMgr.isshow then
        CFTMgr.isshow = false
        CFTMgr.SetUIVisible(false)
    end
    TouchMgr.TouchMove(x, y)
end

function CFTMgr.SetUIVisible(visible)
    MainUI.SetVisible(visible)
end

function CFTMgr.HandleMgr(evt,args)
     if evt == "Init" then
        CFTMgr.mgrlist = {
            WMmMgr,     CFTMsgMgr,    WUIMgr,     WXgghMgr,     WMapMgr,      WRoadMgr,   
            WJjbhMgr,   WCityMgr,   WArmyMgr,   WFogMgr,      WNTaskMgr,    WMenuMgr,   
            WHandMgr,   WEvtMgr,    WDragMgr,   WTokenMgr,    WSpriteMgr,   WFuncMgr,  
            WTJXRMgr,   WReportMgr, WGzksMgr,   WCardsMgr,    WTnlMgr,      WTipMgr,    
            WJlzbMgr,   WJshlMgr,   WGsccMgr,   WEftMgr,      WRydMgr,      WBwzMgr,      
            WCcxlMgr,   WRuinsMgr,
        } 
        for idx,mgr in ipairs(CFTMgr.mgrlist) do
            mgr.Init()
        end
        return
    end
    for idx,mgr in ipairs(CFTMgr.mgrlist) do
        if evt == "Free"  then if mgr and mgr.Free  then mgr.Free()  end end
        if evt == "Start" then if mgr and mgr.Start then mgr.Start() end end
        if evt == "Over"  then if mgr and mgr.Over  then mgr.Over()  end end
    end
end

function CFTMgr.CheckMusic()
    local music = AudioMgr.MusicType.WorldBg
    if NationTaskUIMgr.CheckNTBegin() then
        music = AudioMgr.MusicType.BattleBg
    end
    if NationTaskUIMgr.CheckNTSoundCD() then
        music = AudioMgr.MusicType.CountryWar
    end
    AudioMgr.PlayMusic(music)
end

function CFTMgr.CloseSound()
    AudioMgr.StopAllSounds()
    if CFTMgr.audioTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(CFTMgr.audioTimer)
        CFTMgr.audioTimer = nil
    end
end

function CFTMgr.PlayerLvUp()
    WNpcMgr.CheckLevel()
end

function CFTMgr.ShowMidMap()
    PageMgr.OpenMgr("WMidMapMgr")
end

function CFTMgr.PreLoadNum()
    return WViewMgr.PreLoadNum()
end

function CFTMgr.PreLoad(first)
   return WViewMgr.PreLoadRes(first)
end

function CFTMgr.PreLoadFree()
    WMapMgr.FreeNode()
    WViewMgr.FreeNode()
    print("QY:WorldMgr.PreLoadFree")
end

function CFTMgr.IsActive()
    return CFTMgr.isActive
end

function CFTMgr.SetCanMove(canmove)
    CFTMgr.canMove = canmove
end

function CFTMgr.SetForce(force)
    CFTMgr.forceId = force
end

function CFTMgr.GetForce()
    return CFTMgr.forceId
end

--进入世界移动到指定城池
--当LoadingScene的onEnterTransitionFinish执行
--CFTMgr.Start还未执行,所以加延迟
function CFTMgr.JumpToCity(cityid)
    CFTMgr.RemoveTimer()
    WMenuMgr.SetVisible(false)
    PageMgr.EnterScene("CFTScene",nil,function ()
        CFTMgr.movedelay = Utils.Delay(function ()
            if CFTMgr.movedelay ~= nil and PageMgr.IsInCFTMgr() == true then
                WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
            end
        end,1)
    end)
end

function CFTMgr.RemoveTimer()
    if CFTMgr.movedelay ~= nil then
        wolf.TimerMgr:GetInstance():CreateTimer(CFTMgr.movedelay)
        CFTMgr.movedelay = nil
    end
end
--GM定位城池(*city cityid)
function CFTMgr.GMToCity(config)
    if PageMgr.IsInCFTMgr() == true then
        local cityid = tonumber(string.sub(config, 6))
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
    end
end

return CFTMgr
