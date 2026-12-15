WUIMgr = WUIMgr or {}
WUIMgr.__name = "WUIMgr"--世界主UI管理

local path = "Data/Art/Layout/world_ui.layout"

function WUIMgr.Init()
end

function WUIMgr.InitNode()
    WUIMgr.UINode = wolf.UnitUIMgr:GetInstance():GetUI(path)
    WUIMgr.UIRM1  = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uirm1")
    WUIMgr.UIRM2  = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uirm2")
    WUIMgr.UICT   = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uict")
    WUIMgr.UITM   = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uitm")
    WUIMgr.UILC   = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uilc")
    WUIMgr.UIBM1  = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uibm1")
    WUIMgr.UIBM2  = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uibm2")
    WUIMgr.UILB1  = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uilb1")
    WUIMgr.UILB2  = wolf.UnitUIMgr:GetUINode(WUIMgr.UINode, "uilb2")
end

function WUIMgr.FreeNode()
    wolf.UnitUIMgr:GetInstance():RemoveUI(path)
    WUIMgr.UINode = nil
end

function WUIMgr.Start()
end

function WUIMgr.SetVisible(state)
    if WUIMgr.UINode then
        WUIMgr.UINode:SetVisible(state)
    end
end

function WUIMgr.SetUiRM1(state)
    if WUIMgr.UINode then
        WUIMgr.UIRM1:SetVisible(state)
    end
end

function WUIMgr.SetUiRM2(state)
    if WUIMgr.UINode then
        WUIMgr.UIRM2:SetVisible(state)
    end
end

function WUIMgr.Over()
    WUIMgr.FreeNode()
end

function WUIMgr.Free()
    WUIMgr.FreeNode()
end

