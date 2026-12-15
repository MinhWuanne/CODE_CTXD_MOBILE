local DecoStatusItem = class("DecoStatusItem")

function DecoStatusItem:ctor(ui)
    self.ui = ui
    --
    self.DecoStatus = {NONE = 1, HAVE = 2, DRESS = 3}
    self.showTips = false
    self.plusAction = nil
    --
    self.btn = wolf.UnitUIMgr:GetUINode(self.ui, "btn")
    self.img_select = wolf.UnitUIMgr:GetUINode(self.btn, "img_select")
    self.panel_arrow = wolf.UnitUIMgr:GetUINode(self.btn, "panel_arrow")
    self.lbl_lv = wolf.UnitUIMgr:GetUINode(self.btn, "lbl_lv")
    self.lbl_star = wolf.UnitUIMgr:GetUINode(self.btn, "lbl_star")
    self.img_bg1 = wolf.UnitUIMgr:GetUINode(self.btn, "bg1")
    self.img_bg2 = wolf.UnitUIMgr:GetUINode(self.btn, "bg2")
    --
end

function DecoStatusItem:Start(info, pos, status, plusFunc, clickFunc, touchFunc)
    self:SetItem(info, pos, status, plusFunc, clickFunc)
    --
    self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, touchFunc)
end

function DecoStatusItem:Over()
end

function DecoStatusItem:SetItem(info, pos, status, plusFunc, clickFunc)
    local quality = info and info.quality or 1
    --
    self.lbl_lv:SetTextStr("")
    self.lbl_star:SetTextStr("")
    self.img_bg2:SetImageInfo("deco_jiagu_bg2_"..Utils.GetQuality(quality))
    self.img_bg1:SetImageInfo("deco_jiagu_bg_"..Utils.GetQuality(quality))
    --
    if self.DecoStatus.NONE == status then
        wolf.UnitUIMgr:GetUINode(self.btn, "1"):Show()
        wolf.UnitUIMgr:GetUINode(self.btn, "2"):Hide()
        local btn_plus = wolf.UnitUIMgr:GetUINode(self.btn, "1/btn_plus")
        local lbl_num = wolf.UnitUIMgr:GetUINode(self.btn, "1/lbl_num")
        lbl_num:SetTextStr(Utils.GetString("san_slg_zn_num_")..pos or 1)
        btn_plus:Hide()
    elseif self.DecoStatus.HAVE == status then
        wolf.UnitUIMgr:GetUINode(self.btn, "1"):Show()
        wolf.UnitUIMgr:GetUINode(self.btn, "2"):Hide()
        local btn_plus = wolf.UnitUIMgr:GetUINode(self.btn, "1/btn_plus")
        local lbl_num = wolf.UnitUIMgr:GetUINode(self.btn, "1/lbl_num")
        lbl_num:SetTextStr(Utils.GetString("san_slg_zn_num_")..pos or 1)
        --
        if not self.plusAction then
            self.plusAction = DoAction.RunAction(btn_plus, DoActionConfig.tintAction, {}, {})
        end
        if plusFunc and "function" == type(plusFunc) then
            btn_plus:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                plusFunc()
            end)
        end
    elseif self.DecoStatus.DRESS == status then
        wolf.UnitUIMgr:GetUINode(self.btn, "1"):Hide()
        wolf.UnitUIMgr:GetUINode(self.btn, "2"):Show()
        local btn = wolf.UnitUIMgr:GetUINode(self.btn, "2/btn")
        local icon = wolf.UnitUIMgr:GetUINode(btn, "icon")
        local img_hw1 = wolf.UnitUIMgr:GetUINode(btn, "img_hw1")
        local img_hw2 = wolf.UnitUIMgr:GetUINode(btn, "img_hw2")
        local pic = string.sub(info.pic, 1, -3)
        icon:SetImageInfo(pic)
        img_hw1:SetImageInfo("deco_jiagu_bg_hw1_"..Utils.GetQuality(quality))
        img_hw2:SetImageInfo("deco_jiagu_bg_hw2_"..Utils.GetQuality(quality))
        if info.lv then
            self.lbl_lv:SetTextStr(info.lv)
        end
        self.lbl_lv:SetVisible(nil~=info.lv)
        if info.star then
            self.lbl_star:SetTextStr(string.format(Utils.GetString("equipment_refine_lv"), info.star))
        end
        self.lbl_star:SetVisible(nil~=info.star)
        --
        if clickFunc and "function" == type(clickFunc) then
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                clickFunc()
            end)
        else
            if self.showTips then
                btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                    local data = UIicon.ActivityFestivalPropData(info)
                    data.type = SanItemType.TYPE_SUIT
                    data.pos = cc.p(0, 0)
                    data.intro = ""
                    UIInfoTip.ShowItemTip(data)
                end)
            end
        end
    end
    --
    for i = 1, 6 do
        wolf.UnitUIMgr:GetUINode(self.panel_arrow, tostring(i)):SetVisible(pos==i)
    end
    if pos then
        wolf.UnitUIMgr:GetUINode(self.panel_arrow, string.format("%d/arrow", pos)):SetImageInfo("deco_jiagu_arrow_"..Utils.GetQuality(quality))
    end
end

function DecoStatusItem:SelectItem(select)
    self.img_select:SetVisible(select)
end

return DecoStatusItem