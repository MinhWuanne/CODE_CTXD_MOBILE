NationCounsellorMgr = tableEx("NationCounsellorMgr",NationCounsellorMgr)
-- local NationCounsellorMgr = class("NationCounsellorMgr")
--rule
function NationCounsellorMgr.Init()
    
end

function NationCounsellorMgr.Free()
    
end

function NationCounsellorMgr.Start()
    NationCounsellorMgr.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/counsellor.layout")
    NationCounsellorMgr.panel = wolf.UnitUIMgr:GetUINode(NationCounsellorMgr.ui, "Layout/panel")
    local mask = wolf.UnitUIMgr:GetUINode(NationCounsellorMgr.ui, "Layout/mask")
    local img_tip = wolf.UnitUIMgr:GetUINode(NationCounsellorMgr.ui, "Layout/img_tip")
    if PlayerData.isCounsellor then
        mask:Hide()
        img_tip:Show()
    else
        img_tip:Hide()
        mask:Show()
    end
    local btn_store = wolf.UnitUIMgr:GetUINode(NationCounsellorMgr.panel, "panel_2/btn_store")
    UIbtn.MakeBtn(btn_store, "world_ui_jlsd", function (  )
        WOrderMgr.ShowOrderShop()
    end)
        
    local btn = wolf.UnitUIMgr:GetUINode(btn_store, "btn")
    btn:SetUIState(PlayerData.isCounsellor)

    local switch = wolf.UnitUIMgr:GetUINode(NationCounsellorMgr.panel, "panel_1/img_switch_saving_mode/switch")

    local statue = NationMgr.counsellorEnable and 1 or 0
    switch:SetStatus(statue)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_0,function ( ... )
        NationMgr.ChangeCounsellorEnable()
    end)

    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_1,function ( ... )
        NationMgr.ChangeCounsellorEnable()
    end)

    NationCounsellorMgr.panel:Show()

    local force = ValueModify.GetValue(ValueModify.type.nation)
    local tip = Utils.CombinationRichText("nation_counsellor_title_tip",{temp = "new_ts3",size = 24},
                Utils.CombinationRichText("nation_counsellor",{temp = "new_ts2",size = 24})
                )

    local rich_tip = wolf.UnitUIMgr:GetUINode(NationCounsellorMgr.ui, "Layout/img_tip/rich_tip")
    rich_tip:SetTextStr(tip)

    UITitle.SetTitle("NationMgr","counsellor.layout",0,"nation_counsellor")
end

function NationCounsellorMgr.Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI(NationCounsellorMgr.ui)
end