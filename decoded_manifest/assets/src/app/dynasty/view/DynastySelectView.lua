local DynastySelectView =  class("DynastySelectView", require "src.app.common.view.UIDialogNew")

function DynastySelectView:ctor(ui)
    self.ui = ui
    self.cur_talent  = wolf.UnitUIMgr:GetUINode(self.ui, "img_cur_bg")

    self.select_talent = wolf.UnitUIMgr:GetUINode(self.ui, "img_switch_bg")
    local btn_switch = wolf.UnitUIMgr:GetUINode(self.select_talent, "switch")
    UIbtn.MakeBtn(btn_switch, "equip_replace_equipment", function ( ... )
        DynastyMgr.RequestUseTalent(self.tid)
    end)

    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "img_list_bg/box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        
        self:ShowTalentItem(event)
    end)

    self.super.ctor(self, DialogType.tishi)
    self.select_idx = -1
end

function DynastySelectView:Start( datas )
    self.super.Start(self, self.ui, "nation_dynasty_stargazing_list", nil, nil, nil)
    self.datas = datas
    local cd = datas.cd

    local item = wolf.UnitUIMgr:GetUINode(self.cur_talent, "item")
    local label_name = wolf.UnitUIMgr:GetUINode(self.cur_talent, "label_name")
    local label_des = wolf.UnitUIMgr:GetUINode(self.cur_talent, "label_des")
    if datas.curTalent then
        UIicon.SetItem(item,UIicon.DynastyTalentData( datas.curTalent ))
        label_name:SetTextStr(datas.curTalent.name)
        label_des:SetTextStr(datas.curTalent.intro)
        item:Show()
    else
        label_name:SetTextStr("")
        label_des:SetTextStr("")
        item:Hide()
        local btn_switch = wolf.UnitUIMgr:GetUINode(self.select_talent, "switch")
        UIbtn.MakeBtn(btn_switch, "hero_upgrade_fate_active", function ( ... )
            DynastyMgr.RequestUseTalent(self.tid)
        end)
    end

    self.box:SetItemNum(#datas.allTalents)
    self:Select(1)

    self:ClearTimer()
    local label_time = wolf.UnitUIMgr:GetUINode(self.select_talent, "label_time")
    self.timer = Utils.SetTextTimerUI( label_time,cd,function ( ... )
        self:ClearTimer()
        label_time:SetTextStr(" ")
    end,{hours = true},"nation_dynasty_stargazing_list_time_tip",false,"")
end

function DynastySelectView:Over( )
    self:ClearTimer()
    self.super.Over(self)
end

function DynastySelectView:ClearTimer(  )
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
end

function DynastySelectView:OnHideOver( )
    self.super.OnHideOver(self)
    self.ui:Hide()
end

function DynastySelectView:ShowTalentItem( evt )
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    local data = self.datas.allTalents[index]
    local item = wolf.UnitUIMgr:GetUINode(ui, "common_item_120")
    local icon_data = UIicon.DynastyTalentData( data )
    icon_data.tip = false
    local function Select( )
        self:Select(index)
    end
    UIicon.SetItem(item,icon_data,Select)

    local label_tip = wolf.UnitUIMgr:GetUINode(ui, "label_tip")
    label_tip:Hide()
    if self.datas.curTalent and self.datas.curTalent.talentId == data.talentId then
        label_tip:Show()
    end
    
    local img_tip = wolf.UnitUIMgr:GetUINode(ui, "img_tip")
    if self.select_idx == index then
        img_tip:SetImageInfo("common_gou")
        img_tip:Show()
    else
        -- img_tip:SetImageInfo("common_cha")
        img_tip:Hide()
    end
end

function DynastySelectView:Select( idx )
    local result = false
    local item = nil

    if self.select_idx == idx then
        return result
    end

    if self.select_idx > 0 then
        item = self.box:GetItemControl(self.select_idx - 1)
        local img_tip = wolf.UnitUIMgr:GetUINode(item, "img_tip")
        img_tip:Hide()
    end    

    self.select_idx = idx

    item = self.box:GetItemControl(idx - 1)
    local img_tip = wolf.UnitUIMgr:GetUINode(item, "img_tip")
    img_tip:SetImageInfo("common_gou")
    img_tip:Show()

    local data = self.datas.allTalents[idx]
    self:UpdateSwitchUI(data)

    return result
end

function DynastySelectView:UpdateSwitchUI( data )
    local item = wolf.UnitUIMgr:GetUINode(self.select_talent, "item")
    local label_name = wolf.UnitUIMgr:GetUINode(self.select_talent, "label_name")
    local label_des = wolf.UnitUIMgr:GetUINode(self.select_talent, "label_des")

    UIicon.SetItem(item,UIicon.DynastyTalentData( data ))
    label_name:SetTextStr(data.name)
    label_des:SetTextStr(data.intro)
    self.tid = data.talentId

    local label_condition1 = wolf.UnitUIMgr:GetUINode(self.select_talent, "label_condition1")
    local label = wolf.UnitUIMgr:GetUINode(label_condition1, "label")
    label:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_dynasty_stargazing_level_title2"),tostring(self.datas.section)))

    local label_condition2 = wolf.UnitUIMgr:GetUINode(self.select_talent, "label_condition2")
    label_condition2:Hide()
    if false then
        label_condition2:Show()
    end
end

return DynastySelectView