require "src.app.worldpve.control.PInitMgr"
WorldPveMgr = tableEx("WorldPveMgr",WorldPveMgr,PCore.ACTIVE.HIDE)

function WorldPveMgr.Init()
    WorldPveMgr.isActive = false
    WorldPveMgr.isshow   = true
    PRectMgr.Init()
    PViewMgr.Init()
    PPoolMgr.Init()
    WorldPveMgr.HandleMgr("Init")
end

function WorldPveMgr.Free()
    WorldPveMgr.isshow = false
    PRectMgr.Free()
    WorldPveMgr.HandleMgr("Free")
    PViewMgr.Free()
    PPoolMgr.Free()
end

function WorldPveMgr.Start()
    PGroupMgr.Start()
    UIActiveMgr.Start()
    PRectMgr.Start()
    PViewMgr.Start()
    WorldPveMgr.Show()
    TouchMgr.Start()
    PPoolMgr.Start()
    MainUI.SetTopRightVisible(false)
    MainUI.Start(MainUI.PREWAR)
    WorldPveMgr.audioTimer = AudioMgr.GetWorldSoundPlayTimer()

    WorldPveMgr.HandleMgr("Start")
    MainUI.SetMainBtnState(true)
    AppUser.AddUpdate("WorldPveMgr", WorldPveMgr.Update)
    AppUser.AddTouch("WorldPveMgr",WorldPveMgr.TouchPress,WorldPveMgr.TouchRelease,WorldPveMgr.TouchMove)   
end

function WorldPveMgr.Over()
    UIActiveMgr.Over()
    PGroupMgr.Over()
    PRectMgr.Over()
    PViewMgr.Over()
    WorldPveMgr.isActive = false
    AppUser.RemoveUpdate("WorldPveMgr")
    AppUser.RemoveTouch("WorldPveMgr")
    WorldPveMgr.HandleMgr("Over")
    UpgradeMgr.SetLevelUpState(false)
    FunctionNewMgr.SetLevelUpState(false)
    
    WorldPveMgr.CloseSound()
    if not MainUI.IsVisible() then
        WorldPveMgr.SetUIVisible(true)
    end
    PMsgMgr.ExitWld()
    PPoolMgr.Over()
    MainUI.Over(MainUI.PREWAR)
    TouchMgr.Over()
end

function WorldPveMgr.AppResume()
    print("XP:WorldPveMgr.AppResume")
    PMsgMgr.Start()
end

function WorldPveMgr.AppPause()
    print("XP:WorldPveMgr.AppPause")
    PMsgMgr.ExitWld()
end

function WorldPveMgr.Hide()
    PViewMgr.SetVisible(false)
    PCityMgr.CloseSound()
    WorldPveMgr.CloseSound()
    AppUser.RemoveTouch("WorldPveMgr")
end

function WorldPveMgr.Show()
    PViewMgr.SetVisible(true)
    PCityMgr.CheckSound()
    AppUser.AddTouch("WorldPveMgr",WorldPveMgr.TouchPress,WorldPveMgr.TouchRelease,WorldPveMgr.TouchMove)   
end

function WorldPveMgr.Intent()
    PMapMgr.Intent()
    PCityMgr.Intent()
    PHandMgr.Intent()
    PFogMgr.Intent()
    PHandMgr.CloseLines()
    MissionBar.ShowSoftGuide()
    if GuideRes.IntentPass() then
        GuideMgr.CheckShow()
    end
    MainUI.Intent()
    RedPointMgr.UpdatePageRp("WorldPveMgr")
    WorldPveMgr.CheckMusic()
end

function WorldPveMgr.ReqEnd()
    WorldPveMgr.isActive = true
    UpgradeMgr.SetLevelUpState(true)
    OrderMgr.OrderShow()
    FunctionNewMgr.SetLevelUpState(true,PFogMgr.UpdateFogAction)
    MainUI.CheckHornorGuideTips()
    WorldPveMgr.CheckMusic()
    PRectMgr.Display()
    MissionBar.ShowSoftGuide()
    MainUI.UpdateFeatRyd()
end

function WorldPveMgr.Update(delta)
    if not WorldPveMgr.isActive then return end
    if not PageMgr.IsInPreWarScene()then return end
    PMsgMgr.ServerPush()
    PMmMgr.Update(delta)
    TouchMgr.Update(delta)
    PArmyMgr.Update(delta)
    PRoadMgr.Update(delta)
end

function WorldPveMgr.TouchPress(x, y)
    if not WorldPveMgr.isActive then return end
    if not PageMgr.IsInPreWarScene() then return end
    WorldPveMgr.isshow = true
    TouchMgr.TouchPress(x, y)
    PMenuMgr.SetVisible(false)
    PHandMgr.CloseMenu()
    PCityMgr.ClearStrategy()
    WBoxMgr.CloseBoxPre()
    WTokenMgr.CloseTokenMenu1()
end

function WorldPveMgr.TouchRelease(x, y)
    if not WorldPveMgr.isActive then return end
    if not PageMgr.IsInPreWarScene() then return end
    WorldPveMgr.isshow = true
    TouchMgr.TouchRelease(x, y)
    PHandMgr.CloseLines()
end

function WorldPveMgr.TouchMove(x, y)
    if not WorldPveMgr.isActive then return end
    if not PageMgr.IsInPreWarScene() then return end
    if WorldPveMgr.isshow then
        WorldPveMgr.isshow = false
        WorldPveMgr.SetUIVisible(false)
    end
    TouchMgr.TouchMove(x, y)
end

function WorldPveMgr.PlayerLvUp()
    if PlayerData.player_lv ~= PRydMgr.FeatLvRyd then
        PRydMgr.CloseFeatRyd("FeatMgr")
    end
    if PageMgr.IsInWorldPveMgr() == true then
        MissionBar.ShowSoftGuide()
    end
end

function WorldPveMgr.SetUIVisible(visible)
    MainUI.SetVisible(visible)
end

function WorldPveMgr.HandleMgr(evt,args)
     if evt == "Init" then
        WorldPveMgr.mgrlist = {
            PMmMgr,     PMsgMgr,     PMapMgr,    PRoadMgr,   PFogMgr,
            PCityMgr,   PArmyMgr,    PMenuMgr,   PHandMgr,   PEvtMgr,
            PRydMgr,    PArrowMgr,   PBurnMgr,   PDragMgr
        } 
        for idx,mgr in ipairs(WorldPveMgr.mgrlist) do
            mgr.Init()
        end
        return
    end
    if WorldPveMgr.mgrlist then
        for idx,mgr in ipairs(WorldPveMgr.mgrlist) do
            if evt == "Free"  then if mgr and mgr.Free  then mgr.Free()  end end
            if evt == "Start" then if mgr and mgr.Start then mgr.Start() end end
            if evt == "Over"  then if mgr and mgr.Over  then mgr.Over()  end end
        end
    end
end

function WorldPveMgr.CheckMusic()
    local music = AudioMgr.MusicType.WorldBg
    if NationTaskUIMgr.CheckNTBegin() then
        music = AudioMgr.MusicType.BattleBg
    end
    if NationTaskUIMgr.CheckNTSoundCD() then
        music = AudioMgr.MusicType.CountryWar
    end
    AudioMgr.PlayMusic(music)
end

function WorldPveMgr.CloseSound()
    AudioMgr.StopAllSounds()
    if WorldPveMgr.audioTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(WorldPveMgr.audioTimer)
        WorldPveMgr.audioTimer = nil
    end
end

function WorldPveMgr.PreLoadNum()
    return PViewMgr.PreLoadNum()
end

function WorldPveMgr.PreLoad(first)
   return PViewMgr.PreLoadRes(first)
end

function WorldPveMgr.SetCanMove(canmove)
    WorldPveMgr.canMove = canmove
end

return WorldPveMgr
