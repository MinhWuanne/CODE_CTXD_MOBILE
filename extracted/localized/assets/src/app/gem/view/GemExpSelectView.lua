local GemExpSelectView = class("GemExpSelectView", require "src.app.common.view.UIDialogNew")

function GemExpSelectView:ctor(ui)
    self.ui = ui
    
    self.selectList = {}
    self.gemList = {}
    self.selectCnt = nil

    self.sel_num_bg = wolf.UnitUIMgr:GetUINode(self.ui, "select_nums")
    self.sel_num    = wolf.UnitUIMgr:GetUINode(self.ui, "select_nums/num")
    self.box        = wolf.UnitUIMgr:GetUINode(self.ui, "box_items")
    
    self.super.ctor(self, DialogType.tishi)

    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetBoxItem(event)
    end)
end

function GemExpSelectView:Start(gemList, selectCnt, multiSelectList, firstIdx, confirmFunc)
    self.gemList        = gemList
    self.selectCnt       = selectCnt or 1
    self.firstIdx        = firstIdx or 1
    self.multiSelectList = multiSelectList
    --
    self.sel_num_bg:SetVisible(0 ~= self:GetSelectCnt())
    self.sel_num:SetTextStr(self:GetSelectCnt())
    self.box:SetItemNum(#(self.gemList))
    --
    local function SelectOK()
        if confirmFunc then
            confirmFunc(self.multiSelectList)
        end
        PageMgr.CloseView()
    end
    self.super.Start(self, self.ui, "gem_info_5")
    self.super.SetBtn(self, nil, SelectOK)
end

function GemExpSelectView:Over()
    self.super.Over(self)
end

function GemExpSelectView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex()+1

    local btn_select    = wolf.UnitUIMgr:GetUINode(ui, "ui_btn_select")
    local img_yes       = wolf.UnitUIMgr:GetUINode(ui, "img_yes")
    local hero_icon     = wolf.UnitUIMgr:GetUINode(ui, "common_item_90")
    local rich_exp      = wolf.UnitUIMgr:GetUINode(ui, "rich_exp")
    local equip_name    = wolf.UnitUIMgr:GetUINode(ui, "name")
    local quality_bg    = wolf.UnitUIMgr:GetUINode(ui, "qual_bg")    
    
    local data = self.gemList[index]

    local isSelect, _ = self:IsSelectIdx(index)
    img_yes:SetVisible(isSelect)

    local function SelectDeco()
        --
        local isSelect, idx = self:IsSelectIdx(index)
        if isSelect then
            self.multiSelectList[idx].num = self.multiSelectList[idx].num - 1
            if self.multiSelectList[idx].num == 0 then
                self.multiSelectList[idx].bagVid = -1
            end
            table.removebyvalue(self.multiSelectList[idx].index, index)
            img_yes:Hide()
        else
            if self:GetSelectCnt() >= self.selectCnt then
                MessageInfo.ShowMsgError(string.format(Utils.GetString("gem_info_9"), self.selectCnt))
            else
                local isSelect, idx = self:IsSelectVid(data.itemInfo.bagVid)
                if not isSelect then
                    idx = self:GetActiveIdx()
                    self.multiSelectList[idx].bagVid = data.itemInfo.bagVid
                end
                self.multiSelectList[idx].num = self.multiSelectList[idx].num + 1
                table.insert(self.multiSelectList[idx].index, index)
                img_yes:Show()
            end
        end
        self.sel_num_bg:SetVisible(self.selectCnt > 1 and 0 ~= self:GetSelectCnt())
        self.sel_num:SetTextStr(self:GetSelectCnt())
    end
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectDeco)
    
    UIicon.SetItem(hero_icon, UIicon.SoliderEquipData(data.itemInfo))
    --
    local html_str = Utils.GenerateHtmlStr({"equip_treasure_strength", "new_ts1", 24}, {"+" .. data.exp, "new_common_24", 24})
    rich_exp:SetTextStr(html_str)
    equip_name:SetTextStr(data.itemInfo.name)
    equip_name:SetTextTemplate("new_"..Utils.GetQuality(data.itemInfo.quality))
    quality_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(data.itemInfo.quality))
end

---------------------------------------------------

function GemExpSelectView:GetActiveIdx()
    if -1 == self.multiSelectList[self.firstIdx].bagVid then
        return self.firstIdx
    else
        for idx, info in ipairs(self.multiSelectList) do
            if -1 == info.bagVid then
                return idx
            end
        end
    end
end

function GemExpSelectView:IsSelectIdx(idx)
    for i, info in ipairs(self.multiSelectList) do
        if table.indexof(info.index, idx) ~= false then
            return true, i
        end
    end
    return false, nil
end

function GemExpSelectView:IsSelectVid(bagVid)
    for i, info in ipairs(self.multiSelectList) do
        if info.bagVid == bagVid then
            return true, i
        end
    end
    return false, nil
end

function GemExpSelectView:GetSelectCnt()
    local cnt = 0
    for _, info in ipairs(self.multiSelectList) do
        cnt = cnt + info.num
    end
    return cnt
end

function GemExpSelectView:GetSelectInfo(bagVid)
    local cnt = 0
    for _, info in ipairs(self.multiSelectList) do
        if info.bagVid == bagVid then
            return info
        end
    end
end

return GemExpSelectView