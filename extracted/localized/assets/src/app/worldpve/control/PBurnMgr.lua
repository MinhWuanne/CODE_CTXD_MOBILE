PBurnMgr = PBurnMgr or {}
local path = "Data/Art/Layout/world_burn.layout"

function PBurnMgr.Init()
end

function PBurnMgr.Start() 
end

function PBurnMgr.Show(callback) 
    PBurnMgr.rootview = wolf.UnitUIMgr:GetInstance():GetUI(path, true)

    PBurnMgr.burnamr = display.newDragonBones()
    PBurnMgr.burnamr:NotReleaseByParent()
    PBurnMgr.burnamr:SetFileInfo("Data/Art/DragonBones/qizhiranshao/qizhiranshao.xml")
    PBurnMgr.burnamr:SetResData("export/ranshaoqizhi/qizhi")
    PBurnMgr.burnamr:SetRenderLayer(1)
    PBurnMgr.burnamr:SetLocalPos(cc.p(220,50))

    local pncenter = wolf.UnitUIMgr:GetUINode(PBurnMgr.rootview, "rootview/pncenter") 
    pncenter:AddChild(PBurnMgr.burnamr)

    PBurnMgr.burnamr:Show()
    PBurnMgr.burnamr:Play()
    PBurnMgr.burnamr:AddEventLua(Evt.Evt_Core_DB_COMPLETE, function ( ... )
        PBurnMgr.FreeNode()
        if callback then callback() end
    end)
end

function PBurnMgr.FreeNode()
    if PBurnMgr.burnamr then
        PBurnMgr.burnamr:Stop()
        PBurnMgr.burnamr:LeaveParent()
        PBurnMgr.burnamr:UnActive()
        PBurnMgr.burnamr = nil
    end
    if PBurnMgr.rootview then
        wolf.UnitUIMgr:GetInstance():RemoveUI(PBurnMgr.rootview)
        PBurnMgr.rootview = nil
    end
end

function PBurnMgr.Over() 
    PBurnMgr.FreeNode()
end

function PBurnMgr.Free() 
    PBurnMgr.FreeNode()
end 

return PBurnMgr