--风吹迷雾特效
UICloudMgr = UICloudMgr or {}

function UICloudMgr.Init()
    UICloudMgr.rootview = display.newAction()
    UICloudMgr.rootview:NotReleaseByParent()
    UICloudMgr.rootview:SetLocalScale(wolf.SystemData:GetScaleMax())
    UICloudMgr.rootview:SetFileInfo("Data/Art/Action/cloudOpen.action")
    UICloudMgr.rootview:SetAction("cloudOpen")
    UICloudMgr.rootview:SetUpdateTimer(1.6)
    UICloudMgr.rootview:AddEventLua(Evt.Evt_Core_Action_Over, function()
        print("UICloudMgr Evt_Core_Action_Over")
        UICloudMgr.Close() 
    end)
    UICloudMgr.center = cc.p(wolf.SystemData:GetScreenW()/2, wolf.SystemData:GetScreenH()/2)
end

function UICloudMgr.Start()
end

function UICloudMgr.Over()
end

function UICloudMgr.Free()
    if UICloudMgr.rootview then
        UICloudMgr.rootview:Stop()
        UICloudMgr.rootview:LeaveParent()
        UICloudMgr.rootview:UnActive()
        UICloudMgr.rootview = nil
    end
end

function UICloudMgr.PreSet(parent) 
    if UICloudMgr.rootview then
        UICloudMgr.rootview:Stop()
        UICloudMgr.rootview:Show()
        UICloudMgr.rootview:LeaveParent()
        UICloudMgr.rootview:SetLocalPos(UICloudMgr.center)
        parent:AddChild(UICloudMgr.rootview)
    end
end

--显示需要调用预设PreSet
function UICloudMgr.Show() 
    if UICloudMgr.rootview then
        UICloudMgr.rootview:Show()
        UICloudMgr.rootview:Play()
    end
end

--不需要调用预设PreSet,直接播放
function UICloudMgr.PlayShow(parent) 
    if UICloudMgr.rootview then
        UICloudMgr.rootview:Stop()
        UICloudMgr.rootview:Show()
        UICloudMgr.rootview:LeaveParent()
        UICloudMgr.rootview:SetLocalPos(UICloudMgr.center)
        UICloudMgr.rootview:Play()
        parent:AddChild(UICloudMgr.rootview)
    end
end

function UICloudMgr.Close() 
    if UICloudMgr.rootview then
        UICloudMgr.rootview:Stop()
        UICloudMgr.rootview:Hide()
    end
end
