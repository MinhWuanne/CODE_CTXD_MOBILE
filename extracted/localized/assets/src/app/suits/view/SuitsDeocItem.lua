local SuitsDeocItem = class("SuitsDeocItem")

function SuitsDeocItem:ctor(ui)
    self.ui = ui
    --
    self.DecoStatus = {NONE = 1, HAVE = 2, DRESS = 3}
    self.showTips = true
    --
    self.con = wolf.UnitUIMgr:GetUINode(self.ui, "con")
    self.lbl_lv = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_lv")
    self.lbl_star = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_star")
    self.img_select = wolf.UnitUIMgr:GetUINode(self.ui, "img_select")
    self.panel_arrow = wolf.UnitUIMgr:GetUINode(self.ui, "panel_arrow")
    self.img_bg1 = wolf.UnitUIMgr:GetUINode(self.ui, "bg1")
    self.img_bg2 = wolf.UnitUIMgr:GetUINode(self.ui, "bg2")
end

function SuitsDeocItem:Start(info, pos, status, plusFunc, clickFunc)
    self:SetItem(info, pos, status, plusFunc, clickFunc)
end

function SuitsDeocItem:Over()
end

function SuitsDeocItem:SetItem(info, pos, status, plusFunc, clickFunc)
    local quality = info and info.quality or 1
    --
    self.lbl_lv:SetTextStr("")
    self.lbl_star:SetTextStr("")
    self.img_bg2:SetImageInfo("deco_jiagu_bg2_"..Utils.GetQuality(quality))
    self.img_bg1:SetImageInfo("deco_jiagu_bg_"..Utils.GetQuality(quality))
    --
    if self.DecoStatus.NONE == status then
        self.con:SetIndex(0)
        local btn = wolf.UnitUIMgr:GetUINode(self.con:GetControlByIndex(0), "btn")
        local lbl_num = wolf.UnitUIMgr:GetUINode(self.con:GetControlByIndex(0), "lbl_num")
        lbl_num:SetTextStr(Utils.GetString("san_slg_zn_num_")..pos or 1)
        -- btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        --     PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.BagItemInfo(item_info)))
        -- end)
    elseif self.DecoStatus.HAVE == status then
        self.con:SetIndex(1)
        local btn_add = wolf.UnitUIMgr:GetUINode(self.con:GetControlByIndex(1), "btn_add")
        --
        if plusFunc and "function" == type(plusFunc) then
            btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                plusFunc()
            end)
        end
    elseif self.DecoStatus.DRESS == status then
        self.con:SetIndex(2)
        local btn = wolf.UnitUIMgr:GetUINode(self.con:GetControlByIndex(2), "btn")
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
                    data.type = 114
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

function SuitsDeocItem:SelectItem(select)
    self.img_select:SetVisible(select)
end

function SuitsDeocItem:SetTips()
end

return SuitsDeocItem