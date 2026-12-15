local NationUnionView = class("NationUnionView", require("src.app.common.view.UIDialogNew"))

--rule
function NationUnionView:ctor()
    self.super.ctor(self, DialogType.tishi)
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/nation_tip.layout")
    local panel_counsellor = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_tip/panel_counsellor")
    panel_counsellor:Hide()
    local matte = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_tip/matte")
    matte:Hide()
end

function NationUnionView:Start(datas)
    MainUI.SetShowNationTaskEndVisible(false)
    print("NationUnionView")
    print(datas)
    local union_datas = {datas.forceId1, datas.forceId2, datas.forceId3}
    
    local layout_tip = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_tip")

    local panel_union_tip = wolf.UnitUIMgr:GetUINode(layout_tip, "panel_union_tip")
    panel_union_tip:Show()
    local rich_union_tip = nil
    local richText = nil
    local union_tip = nil

    for i=1,5 do
        rich_union_tip = wolf.UnitUIMgr:GetUINode(panel_union_tip, "rich_union_tip_"..i)
        union_tip = Utils.GenerateHtmlStr(
            {tostring(i),"new_common",22},
            {"."..wolf.TranslateMgr:GetInstance():GetText("nation_union"..datas.leagueMode.."_tip_"..i), "new_common", 22}
        )
        rich_union_tip:SetTextStr(union_tip)
    end

    local data = nil
    local force = nil
    local img_flag = nil
    local flag_name = nil

    local count = 3
    if datas.leagueMode == 2 then
        count = 2
        img_flag = wolf.UnitUIMgr:GetUINode(panel_union_tip, "img_force1_1")
        img_flag:Hide()
        img_flag = wolf.UnitUIMgr:GetUINode(panel_union_tip, "img_force1_2")
        img_flag:Hide()
        img_flag = wolf.UnitUIMgr:GetUINode(panel_union_tip, "img_force1_3")
        img_flag:Hide()
        wolf.UnitUIMgr:GetUINode(panel_union_tip, "img_bg1"):Hide()
        wolf.UnitUIMgr:GetUINode(panel_union_tip, "img_bg2"):Show()
        wolf.UnitUIMgr:GetUINode(panel_union_tip, "label"):Hide()
    end

    for i=1,count do
       force = union_datas[i]
       flag_name = "img_force_"..force
       Utils.DebugLog("NationMgr",force)
       Utils.DebugLog("NationMgr",flag_name)
       print(flag_name)
       img_flag = wolf.UnitUIMgr:GetUINode(panel_union_tip, "img_force"..datas.leagueMode.."_"..i)
       img_flag:SetImageInfo(flag_name)
       img_flag:Show()
    end

    local title = Utils.GetAliasByForceId(union_datas[1])
    title = title..Utils.GetAliasByForceId(union_datas[2])
    title = title..wolf.TranslateMgr:GetInstance():GetText("nation_union_title"..datas.leagueMode)
    
    self.super.Start(self, panel_union_tip, title, false, false, true, nil, function ( ... )
        layout_tip:Hide()
        --
        GuideMgr.gwaiting.OnPopupClose()
        --
        if callback then callback() end
    end)
    GuideMgr.gwaiting.OnPopupShow()
end

function NationUnionView:Over()
    self.super.Over(self)
    MainUI.SetShowNationTaskEndVisible(true)
end

function NationUnionView:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

return NationUnionView