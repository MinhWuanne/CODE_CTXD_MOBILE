--------------------------------------------------------------------------
-- chengzhijun 2015
-- for Application
--------------------------------------------------------------------------

AppSystem = AppSystem or {}

AppSystem.App = nil

function AppSystem.LoadScene(scene, callback1, callback2)
    if AppSystem.App then
        AppSystem.App:loadScene(scene, 'FLIPX', 0, cc.TRANSITION_ORIENTATION_RIGHT_OVER, callback1, callback2)
    end
end

function AppSystem.RestartLua()
    print("RestartLua s")
    --
    print("MakeMoreMemory")
    wolf.Utility:MakeMoreMemory()
    --
    print("purgeCachedEntries")
    cc.FileUtils:getInstance():purgeCachedEntries()
    --
    print("FrameMgr ClearAllFiles")
    wolf.FrameMgr:GetInstance():ClearAllFiles()
    print("ModuleMgr ClearAllFiles")
    wolf.ModuleMgr:GetInstance():ClearAllFiles()
    print("ParticleMgr ClearAllFiles")
    wolf.ParticleMgr:GetInstance():ClearAllFiles()
    print("DragonBonesMgr ClearAllFiles")
    wolf.DragonBonesMgr:GetInstance():ClearAllFiles()
    print("CreatureMgr ClearAllFiles")
    wolf.CreatureMgr:GetInstance():ClearAllFiles()
    print("ActionMgr ClearAllFiles")
    wolf.ActionMgr:GetInstance():ClearAllFiles()
    print("UIMgr ClearAllFiles")
    wolf.UIMgr:GetInstance():ClearAllFiles()
    --
    print("FrameMgr ReloadFileID")
    wolf.FrameMgr:GetInstance():ReloadFileID()
    print("ModuleMgr ReloadFileID")
    wolf.ModuleMgr:GetInstance():ReloadFileID()
    print("ParticleMgr ReloadFileID")
    wolf.ParticleMgr:GetInstance():ReloadFileID()
    print("DragonBonesMgr ReloadFileID")
    wolf.DragonBonesMgr:GetInstance():ReloadFileID()
    print("CreatureMgr ReloadFileID")
    wolf.CreatureMgr:GetInstance():ReloadFileID()
    print("ActionMgr ReloadFileID")
    wolf.ActionMgr:GetInstance():ReloadFileID()
    print("UIMgr ReloadFileID")
    wolf.UIMgr:GetInstance():ReloadFileID()
    --
    print("TranslateMgr Reload")
    wolf.TranslateMgr:GetInstance():Reload()
    print("FontMgr Reload")
    wolf.FontMgr:GetInstance():Reload()
    print("UnitUIMgr Reload")
    wolf.UnitUIMgr:GetInstance():Reload()
    --
    print("RestartLua")
    wolf.Utility:RestartLua()
    --
    AppSystem.App = nil
    --
    print("RestartLua e")
end

function AppSystem.AppInit()
    print = PrintTrace
    print('lua AppInit')

    cc.Director:getInstance():setAnimationInterval(1.0/30.0)

    local viewSize = cc.Director:getInstance():getVisibleSize()
    wolf.SystemData:InitDefaultScreen(CC_DESIGN_RESOLUTION.width, CC_DESIGN_RESOLUTION.height)
    wolf.SystemData:InitScreenData(viewSize.width, viewSize.height)

    wolf.AppLua:LuaFreeFunc(AppSystem.AppFree)
    wolf.AppLua:AppPauseFunc(AppSystem.AppPause)
    wolf.AppLua:AppResumeFunc(AppSystem.AppResume)
    wolf.AppLua:GamePauseFunc(AppSystem.GamePause)
    wolf.AppLua:GameResumeFunc(AppSystem.GameResume)

    wolf.Utility:InitLuaUpdate(AppSystem.AppUpdate)
    wolf.Utility:InitLuaError(AppSystem.AppError)
    wolf.Utility:InitLuaDebug(AppSystem.AppDebug)
    wolf.Utility:InitLuaCommonEvt(AppSystem.AppCommonEvt)

    -- system
    Touch.Init()
    Network.Init()

    -- user
    AppUser.AppInit()

    --
    collectgarbage("collect")
end

function AppSystem.AppFree()
    print('lua AppFree')
    
    -- user
    AppUser.AppFree()

    -- 
    print = old_print
end

function AppSystem.AppPause()
    AppUser.AppPause()
end

function AppSystem.AppResume()
    AppUser.AppResume()
end

function AppSystem.GamePause()
    AppUser.GamePause()
end

function AppSystem.GameResume()
    AppUser.GameResume()
end

--local limit = 0.086
--local time  = 0
function AppSystem.AppUpdate(_delta)
--    time = time + _delta
--    if time < limit then
--        return
--    else
--        _delta = limit
--        time = time - limit
--    end

--    if _delta > 0.1 then _delta = 0.1 end

    wolf.AudioMgr:GetInstance():Update(_delta)
    Touch.Process()
    wolf.ThreadMgr:GetInstance():Update(_delta)
    wolf.NetLua:GetInstance():UpdateNet(_delta)

    wolf.TimerMgr:GetInstance():Update(_delta)
    wolf.DoActionMgr:GetInstance():Update(_delta)
    wolf.UnitUIMgr:GetInstance():Update(_delta)
    
    if AppSystem.App then
        wolf.GameRoot:GetInstance():Update(_delta)
    end
    
    AppUser.AppUpdate(_delta)
end

function AppSystem.AppError(_error)
    AppUser.AppError(_error)
end

function AppSystem.AppDebug(on)
    AppUser.AppDebug(on)
end

function AppSystem.AppCommonEvt(evt, info)
    AppUser.AppCommonEvt(evt, info)
end

function AppSystem.NetReLogin()
    AppUser.NetReLogin()
end

function AppSystem.NetShowEvtEvt()
    AppUser.NetShowEvtEvt()
end

function AppSystem.NetReConnect()
    AppUser.NetReConnect()
end

--------------------------------------------------------------------------
