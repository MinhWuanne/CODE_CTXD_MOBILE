--UI·Ö²ãÄ£¿é
PUIMgr = PUIMgr or {}

local path = "Data/Art/Layout/world_ui.layout"

function PUIMgr.Init()
end

function PUIMgr.InitNode()
    PUIMgr.UINode = wolf.UnitUIMgr:GetInstance():GetUI(path)
    PUIMgr.UIRM   = wolf.UnitUIMgr:GetUINode(PUIMgr.UINode, "uirm")
    PUIMgr.UICT   = wolf.UnitUIMgr:GetUINode(PUIMgr.UINode, "uict")
    PUIMgr.UITM   = wolf.UnitUIMgr:GetUINode(PUIMgr.UINode, "uitm")
    PUIMgr.UIBM   = wolf.UnitUIMgr:GetUINode(PUIMgr.UINode, "uibm")
    PUIMgr.UILB1  = wolf.UnitUIMgr:GetUINode(PUIMgr.UINode, "uilb1")
    PUIMgr.UILB2  = wolf.UnitUIMgr:GetUINode(PUIMgr.UINode, "uilb2")
end

function PUIMgr.FreeNode()
    wolf.UnitUIMgr:GetInstance():RemoveUI(path)
end

function PUIMgr.Start()
end

function PUIMgr.SetVisible(state)
    if PUIMgr.UINode then
        PUIMgr.UINode:SetVisible(state)
    end
end

function PUIMgr.Over()
    PUIMgr.FreeNode()
end

function PUIMgr.Free()
    PUIMgr.FreeNode()
end

