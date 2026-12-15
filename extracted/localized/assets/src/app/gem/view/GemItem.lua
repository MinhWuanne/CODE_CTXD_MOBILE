local GemItem = class("GemItem")

function GemItem:ctor(ui)
    self.ui = ui
    --
    self.showTips = true
    --
    self.con = wolf.UnitUIMgr:GetUINode(self.ui, "con")
    self.lbl_lv = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_lv")
    self.lbl_star = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_star")
    self.img_select = wolf.UnitUIMgr:GetUINode(self.ui, "img_select")
    self.panel_arrow = wolf.UnitUIMgr:GetUINode(self.ui, "panel_arrow")
    self.img_bg1 = wolf.UnitUIMgr:GetUINode(self.ui, "bg1")
    self.img_bg2 = wolf.UnitUIMgr:GetUINode(self.ui, "bg2")
    --
    self.panel_arrow:Hide()
end

function GemItem:Start(info, pos, status, plusFunc, clickFunc)
    self:SetItem(info, pos, status, plusFunc, clickFunc)
end

function GemItem:Over()
end

function GemItem:SetItem(info, pos, status, plusFunc, clickFunc)
    local quality = info and info.quality or 1
	--
    self.lbl_lv:SetTextStr("")
    self.lbl_star:SetTextStr("")
    self.img_bg2:SetImageInfo("deco_jiagu_bg2_"..Utils.GetQuality2(quality))
    self.img_bg1:SetImageInfo("deco_jiagu_bg_"..Utils.GetQuality2(quality))
    --
    if GemMgr.GemItemStatus.NONE == status then
        self.con:SetIndex(GemMgr.GemItemStatus.NONE)
        local btn = wolf.UnitUIMgr:GetUINode(self.con:GetControlByIndex(GemMgr.GemItemStatus.NONE), "btn")
        local lbl_num = wolf.UnitUIMgr:GetUINode(self.con:GetControlByIndex(GemMgr.GemItemStatus.NONE), "lbl_num")
        lbl_num:SetTextStr(Utils.GetString("san_slg_zn_num_")..pos)
    elseif GemMgr.GemItemStatus.HAVE == status then
        self.con:SetIndex(GemMgr.GemItemStatus.HAVE)
        local btn_add = wolf.UnitUIMgr:GetUINode(self.con:GetControlByIndex(GemMgr.GemItemStatus.HAVE), "btn_add")
        --
        if plusFunc and "function" == type(plusFunc) then
            btn_add:SetTouchable(true)
            btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                plusFunc()
            end)
        else
            btn_add:SetTouchable(false)
        end
    elseif GemMgr.GemItemStatus.DRESS == status then
        self.con:SetIndex(GemMgr.GemItemStatus.DRESS)
        local btn = wolf.UnitUIMgr:GetUINode(self.con:GetControlByIndex(GemMgr.GemItemStatus.DRESS), "btn")
        local icon = wolf.UnitUIMgr:GetUINode(btn, "icon")
        -- wolf.UnitUIMgr:GetUINode(btn, "img_hw1"):Hide()
        -- wolf.UnitUIMgr:GetUINode(btn, "img_hw2"):Hide()
        wolf.UnitUIMgr:GetUINode(btn, "img_hw1"):SetImageInfo("deco_jiagu_bg_hw1_"..Utils.GetQuality2(quality))
        wolf.UnitUIMgr:GetUINode(btn, "img_hw2"):SetImageInfo("deco_jiagu_bg_hw2_"..Utils.GetQuality2(quality))
        icon:SetImageFileInfo("Data/Art/UI_new/icon_gem.plist")

        icon:SetImageInfo(info.pic)
        if info.lv then
            self.lbl_lv:SetTextStr(info.lv)
        end
        self.lbl_lv:SetVisible(nil~=info.lv)
        --
        if clickFunc and "function" == type(clickFunc) then
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                clickFunc()
            end)
        end
    end
end

function GemItem:SelectItem(select)
    self.img_select:SetVisible(select)
end

return GemItem