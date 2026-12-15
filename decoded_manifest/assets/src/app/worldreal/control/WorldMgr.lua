require "src.app.worldreal.control.RInitMgr"
--世界模块
WorldMgr = tableEx("WorldMgr",WorldMgr,PCore.ACTIVE.HIDE)

function WorldMgr.Init()
    --地图是否可以移动
    WorldMgr.canMove  = true
    --世界是否在运行
    WorldMgr.isActive = false
    --是否在显示
    WorldMgr.isshow   = true
    --世界移动延迟
    WorldMgr.movedelay= nil
    --进入来源登录
    WorldMgr.fromlogin= false
    WRectMgr.Init()
    WViewMgr.Init()
    WorldMgr.HandleMgr("Init")
end

function WorldMgr.Free()
    WorldMgr.fromlogin = false
    WorldMgr.isshow = false
    WorldMgr.movedelay= nil
    WorldMgr.HandleMgr("Free")
    WRectMgr.Free()
    WViewMgr.Free()
    WGroupMgr.Free()
end

function WorldMgr.Start()
    WGroupMgr.Start(WGroup_WLD)
    UIActiveMgr.Start()
    WRectMgr.Start()
    WViewMgr.Start()
    WorldMgr.Show()
    TouchMgr.Start()

    MainUI.Start(MainUI.WORLD)
    WorldMgr.audioTimer = AudioMgr.GetWorldSoundPlayTimer()

    WorldMgr.HandleMgr("Start")
    WorldMgr.isActive = true
    MainUI.SetMainBtnState(true)
    AppUser.AddUpdate("WorldMgr", WorldMgr.Update)
    AppUser.AddTouch("WorldMgr",WorldMgr.TouchPress,WorldMgr.TouchRelease,WorldMgr.TouchMove)   
    WMapMgr.CheckMap()
end

function WorldMgr.Over()
    UIActiveMgr.Over()
    WorldMgr.RemoveTimer()
    WRectMgr.Over()
    WViewMgr.Over()
    WorldMgr.isActive = false
    WorldMgr.fromlogin = false
    AppUser.RemoveUpdate("WorldMgr")
    AppUser.RemoveTouch("WorldMgr")
    WorldMgr.HandleMgr("Over")
    --关闭升级页面状态
    UpgradeMgr.SetLevelUpState(false)
    FunctionNewMgr.SetLevelUpState(false)
    
    WorldMgr.CloseSound()
    if MainUI.IsLive() and MainUI.IsVisible() == false then
        WorldMgr.SetUIVisible(true)
    end
    RMsgMgr.LeaveWldGroup()
    MainUI.Over(MainUI.WORLD)
    TouchMgr.Over()
    WGroupMgr.Over()
end

function WorldMgr.AppResume()
    print("XP:WorldMgr.AppResume")
    if PageMgr.IsInWorldMgr() == true then
        print("XP:WorldMgr.ReqWldMsg")
        RMsgMgr.ReqWldMsg()
    end
end

function WorldMgr.AppPause()
    print("XP:WorldMgr.AppPause")
    if PageMgr.IsInWorldScene() == true then
        if PageMgr.IsInWorldMgr() == true then
            RMsgMgr.LeaveWldGroup()
        else
            print("XP:WorldMgr.SetMgrBackGround")
            PageMgr.SetMgrBackGround("WorldMgr",true)             
        end
    end
end

function WorldMgr.Hide()
    WViewMgr.SetVisible(false)
    WMenuMgr.SetVisible(false)
    WorldMgr.RemoveTimer()
    WCityMgr.CloseSound()
    WorldMgr.CloseSound()
    -- RMsgMgr.LeaveWldGroup()
    AppUser.RemoveTouch("WorldMgr")
end

function WorldMgr.Show()
    TouchMgr.SetMoveCompleteState()
    WViewMgr.SetVisible(true)
    WCityMgr.CheckSound()
    AppUser.AddTouch("WorldMgr",WorldMgr.TouchPress,WorldMgr.TouchRelease,WorldMgr.TouchMove)
    -- RMsgMgr.ReqWldMsg()  
end

function WorldMgr.Intent()
    print("XP:WorldMgr.Intent")
    MainUI.Intent()
    WMapMgr.Intent()
    WHandMgr.Intent()
    WViewMgr.Intent()
    MissionBar.ShowSoftGuide()
    --下载完整包体
    ZipPackageMgr.CheckShow()
    --
    if GuideRes.IntentPass() then
        GuideMgr.CheckShow()
    end
    WReportMgr.Intent()
    WRwjxMgr.Intent()
    WJtxtMgr.Intent()
    RedPointMgr.UpdatePageRp("WorldMgr")
    WorldMgr.CheckMusic()
end

function WorldMgr.OnMsgLoadEnd()
    --开启升级页面状态
    UpgradeMgr.SetLevelUpState(true)
    --下载完整包体
    ZipPackageMgr.CheckShow()
    --
    WEftMgr.InitEftList()
    WHandMgr.InitKillNum()
    WJjbhMgr.InitJjbhList()
    OrderMgr.OrderShow()
    UIActiveMgr.CheckShow()
    FunctionNewMgr.SetLevelUpState(true,WFogMgr.UpdateFogAction)
    MainUI.CheckHornorGuideTips()
    WorldMgr.CheckMusic()
    WRectMgr.Display()
    CommentMgr.CheckShow()
    if WorldMgr.fromlogin == true and ProductLine.useEfun == true then
        SdkMgr.CallFunction("showCafeHome",SdkMgr.cjson.encode({roleId = SdkMgr.uid}))
        WorldMgr.fromlogin = false
    end
end

function WorldMgr.Update(delta)
    if not WorldMgr.isActive then return end
    if not PageMgr.IsInWorldScene() then return end
    RMsgMgr.ServerPush1()
    WMmMgr.Update(delta)
    TouchMgr.Update(delta)
    WCityMgr.Update(delta)
    WArmyMgr.Update(delta)
    WHszcMgr.Update(delta)
    WRoadMgr.Update(delta)
    WNTaskMgr.Update(delta)
    WBoxMgr.Update(delta)
    WMzTipMgr.Update(delta)
    WEvtMgr.Update(delta)
    WNpcMgr.Update(delta)
    WTokenMgr.Update(delta)
    WTJXRMgr.Update(delta)
    WGzksMgr.Update(delta)
    WTipMgr.Update(delta)
    WGsccMgr.Update(delta)
    WHjrwMgr.Update(delta)
    WHsmbMgr.Update(delta)
    WZdrwMgr.Update(delta)
    WJtxtMgr.Update(delta)
end

function WorldMgr.TouchPress(x, y)
    if not WorldMgr.isActive then return end
    if not PageMgr.IsInWorldScene() then return end
    WorldMgr.isshow = true
    TouchMgr.TouchPress(x, y)
    WMenuMgr.SetVisible(false)
    WHandMgr.CloseMenu()
    WCityMgr.ClearStrategy()
    WBoxMgr.CloseBoxPre()
    WTokenMgr.CloseTokenMenu1()
end

function WorldMgr.TouchRelease(x, y)
    if not WorldMgr.isActive then return end
    if not PageMgr.IsInWorldScene() then return end
    WorldMgr.isshow = true
    TouchMgr.TouchRelease(x, y)
    WHandMgr.CloseLines()
end

function WorldMgr.TouchMove(x, y)
    if not WorldMgr.isActive then return end
    if not PageMgr.IsInWorldScene() then return end
    if WorldMgr.isshow then
        WorldMgr.isshow = false
        WorldMgr.SetUIVisible(false)
    end
    TouchMgr.TouchMove(x, y)
end

function WorldMgr.SetUIVisible(visible)
    print("Menu:WorldMgr.SetUIVisible->"..tostring(visible))
    MainUI.SetVisible(visible)
    WRwjxMgr.SetVisible(visible)
end

function WorldMgr.HandleMgr(evt,args)
     if evt == "Init" then
        WorldMgr.mgrlist = {
            WMmMgr,     RMsgMgr,    WXgghMgr,   WUIMgr,      WMapMgr,    WRoadMgr,   WFogMgr,
            WCityMgr,   WArmyMgr,   WJtxtMgr,   WNTaskMgr,   WMenuMgr,   WMzTipMgr,  WHandMgr,   
            WBoxMgr,    WEvtMgr,    WUnionMgr,  WDragMgr,    WHjrwMgr,   WTokenMgr,  WSpriteMgr, 
            WHszcMgr,   WFuncMgr,   WTJXRMgr,   WReportMgr,  WGzksMgr,   WCardsMgr,  WZybdMgr,
            WTnlMgr,    WTipMgr,    WJlzbMgr,   WJshlMgr,    WGsccMgr,   WEftMgr,    WRydMgr,    
            WBwzMgr,    WRwjxMgr,   WJjbhMgr,   WRuinsMgr,   WYsbdMgr,   WHsmbMgr,   WZdrwMgr,   
            WKfyzMgr,   WBuffMgr,
        } 
        for idx,mgr in ipairs(WorldMgr.mgrlist) do
            mgr.Init()
        end
        return
    end
    for idx,mgr in ipairs(WorldMgr.mgrlist) do
        if evt == "Free"  then if mgr and mgr.Free  then mgr.Free()  end end
        if evt == "Start" then if mgr and mgr.Start then mgr.Start() end end
        if evt == "Over"  then if mgr and mgr.Over  then mgr.Over()  end end
    end
end

function WorldMgr.CheckMusic()
    local music = AudioMgr.MusicType.WorldBg
    if NationTaskUIMgr.CheckNTBegin() then
        music = AudioMgr.MusicType.BattleBg
    end
    if NationTaskUIMgr.CheckNTSoundCD() then
        music = AudioMgr.MusicType.CountryWar
    end
    AudioMgr.PlayMusic(music)
end

function WorldMgr.CloseSound()
    AudioMgr.StopAllSounds()
    if WorldMgr.audioTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(WorldMgr.audioTimer)
        WorldMgr.audioTimer = nil
    end
end

function WorldMgr.PlayerLvUp()
    WNpcMgr.CheckLevel()
    WRwjxMgr.CheckLevel()
    WZybdMgr.CheckLevel()
end

function WorldMgr.ShowMidMap()
    PageMgr.OpenMgr("WMidMapMgr")
end

function WorldMgr.PreLoadNum()
    return WViewMgr.PreLoadNum()
end

function WorldMgr.PreLoad(first)
   return WViewMgr.PreLoadRes(first)
end

function WorldMgr.PreLoadFree()
    WMapMgr.FreeNode()
    WViewMgr.FreeNode()
    print("QY:WorldMgr.PreLoadFree")
end

function WorldMgr.IsLegionEnable()
    return WJtxtMgr.GetEnable()
end

function WorldMgr.IsActive()
    return WorldMgr.isActive
end

function WorldMgr.SetCanMove(canmove)
    WorldMgr.canMove = canmove
end

--进入世界移动到指定城池
--当LoadingScene的onEnterTransitionFinish执行
--WorldMgr.Start还未执行,所以加延迟
function WorldMgr.JumpToCity(cityid)
    WorldMgr.RemoveTimer()
    WMenuMgr.SetVisible(false)
    PageMgr.EnterScene("WorldScene",nil,function ()
        WorldMgr.movedelay = Utils.Delay(function ()
            if WorldMgr.movedelay ~= nil and PageMgr.IsInWorldMgr() == true then
                WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
            end
        end,1)
    end)
end

function WorldMgr.RemoveTimer()
    if WorldMgr.movedelay ~= nil then
        wolf.TimerMgr:GetInstance():RemoveTimer(WorldMgr.movedelay)
        WorldMgr.movedelay = nil
    end
end
--GM定位城池(*city cityid)
function WorldMgr.GMToCity(config)
    if PageMgr.IsInWorldMgr() == true then
        local cityid = tonumber(string.sub(config, 6))
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
    end
end

function WorldMgr.SetFromLogin(state)
    WorldMgr.fromlogin = state
end


return WorldMgr
