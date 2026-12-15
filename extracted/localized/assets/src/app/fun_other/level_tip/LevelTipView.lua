local LevelTipView = class("LevelTipView", require "src.app.common.view.UIDialogNew")

function LevelTipView:ctor( )
    self.super.ctor(self, DialogType.tishi)
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/level_tip.layout",true)
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")
    self.box = wolf.UnitUIMgr:GetUINode(self.root, "panel/box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowLevelTipItem(event)
    end)
    self.target = 1
end

function LevelTipView:Start( datas )
    self.datas = datas
    self.super.Start(self, self.root, true, true, nil, false, false)
    self:SetTitle("level_tip_title")

    --查找为开启的功能
    for i=1,#datas do
        if not datas[i].opened then
            self.target = i
            break
        end
    end

    self.box:SetItemNum(#self.datas)
    self.box:SetFirstItem(self.target - 1)
end

function LevelTipView:OnHideOver(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function LevelTipView:ShowLevelTipItem( evt )
    local item = evt:GetData_object()
    local idx = item:GetIndex() + 1
    local ui = item:GetUIControl()

    local data = self.datas[idx]
        
    local icon = wolf.UnitUIMgr:GetUINode(ui, "icon")
    icon:SetImageInfo(data.pic)
    local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
    label_name:SetTextStr(data.name)

    local label_des = wolf.UnitUIMgr:GetUINode(ui, "label_des")
    label_des:SetTextStr(data.desc)

    local label_level = wolf.UnitUIMgr:GetUINode(ui, "label_level")
    label_level:SetTextStr(data.notOpenedReason)

    local btn_jump = wolf.UnitUIMgr:GetUINode(ui, "jump")
    local function jump( ... )
        if data.accessTips and data.accessTips:len() > 2 then
            PageMgr.CloseView()
            JumpMgr.Jump(data.accessTips)
        end
    end
    UIbtn.MakeBtn(btn_jump, "san_slg_common_to_upgrade", jump)
    
    local label_open = wolf.UnitUIMgr:GetUINode(ui, "label_open")

    if data.opened then
        btn_jump:Hide()
        label_open:SetTextStr("upgrade_info_1")
        label_open:SetTextTemplate("new_ts2")
        label_open:Show()
    elseif self.target == idx then
        btn_jump:Show()
        
    else
        btn_jump:Hide()
        label_open:Hide()
        -- label_open:SetTextStr("tech_show_tech_lock")
        -- label_open:SetTextTemplate("new_ts4")
    end
end

return LevelTipView