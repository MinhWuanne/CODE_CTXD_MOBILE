
CiViewsMgr = CiViewsMgr or {}

function CiViewsMgr.Init()
    CiViewsMgr.mgr_current      = nil
    CiViewsMgr.on_scene_onter   = nil
    CiViewsMgr.is_in            = false
end

function CiViewsMgr.Free()

end

function CiViewsMgr.Start()
    if nil ~= CiViewsMgr.on_scene_onter then
        CiViewsMgr.on_scene_onter()
        CiViewsMgr.on_scene_onter = nil
    end
    CiViewsMgr.is_in = true
end

function CiViewsMgr.Over()
    if nil ~= CiViewsMgr.mgr_current then   
        CiViewsMgr.mgr_current.Over()
        CiViewsMgr.mgr_current = nil
    end
    CiViewsMgr.on_scene_onter = nil
    CiViewsMgr.is_in = false
end

function CiViewsMgr.BackToWorld()
    AppSystem.LoadScene("WorldScene")
end

function CiViewsMgr.OpenEmperor()
    local function Func()
        CiViewsMgr.mgr_current = EmperorCityMgr
        EmperorCityMgr.Start()
    end
    CiViewsMgr.OpenView_(Func)
end

function CiViewsMgr.OpenKindomBattle(...)
    local args = ...
    local function Func()
        CiViewsMgr.mgr_current = ThreeKindomBattleMgr
        ThreeKindomBattleMgr.Start(args)
    end
    CiViewsMgr.OpenView_(Func)
end

function CiViewsMgr.OpenMission()
    local function Func()
        CiViewsMgr.mgr_current = MissionMgr
        MissionMgr.ShowMissionView()
    end
    CiViewsMgr.OpenView_(Func)
end

function CiViewsMgr.OpenView_(func)
    if not CiViewsMgr.is_in then
        CiViewsMgr.on_scene_onter = func
        AppSystem.LoadScene("CiViewsScene")
    else
        if nil ~= CiViewsMgr.mgr_current then
            CiViewsMgr.mgr_current.Over()
            CiViewsMgr.mgr_current = nil
        end
        func()
    end
end
