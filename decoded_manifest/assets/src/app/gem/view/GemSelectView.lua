local GemSelectView = class("GemSelectView", require "src.app.common.view.UIDialogNew")

function GemSelectView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/gem_select.layout")
    --
    self.tab_idx = 1
    self.selectIdx = nil
    self.selectVid = nil
    self.selectList = {}
    --
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root")
    self.box_gem = wolf.UnitUIMgr:GetUINode(self.ui, "panel_gem/box_gem")
    self.btn_left = wolf.UnitUIMgr:GetUINode(self.ui, "panel_gem/left")
    self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "panel_gem/right")
    self.box_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab/box_tab")
    self.img_num = wolf.UnitUIMgr:GetUINode(self.ui, "img_num")
    self.lbl_num = wolf.UnitUIMgr:GetUINode(self.img_num, "num")
    self.btn_confirm = wolf.UnitUIMgr:GetUINode(self.ui, "btn_confirm")

    self.box_gem:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetGemBox(evt)
    end)
    self.box_tab:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetTabBox(evt)
    end)
    --
    UIbtn.MakeBtn(self.btn_confirm, "san_slg_common_confirm", function()
        if self.confirmFunc then
            self.confirmFunc(self.multiSelectList)
        end
    end)

    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_gem, 383)
    --
    self.super.ctor(self, DialogType.tishi)
end

function GemSelectView:Start(gemTypeList, gemList, selectCnt, multiSelectList, firstIdx, title, confirmFunc)
    self.gemTypeList = gemTypeList    
    self.gemList = gemList
    self.selectCnt = selectCnt or 1
    self.firstIdx = firstIdx or 1
    self.multiSelectList = clone(multiSelectList)
    if multiSelectList then
        for _, vid in pairs(multiSelectList) do
            if vid ~= -1 then
                table.insert(self.selectList, vid)
            end
        end
    end
    self.confirmFunc = confirmFunc
    --    
    self.img_num:SetVisible(self.selectCnt > 1 and 0 ~= #self.selectList)
    self.lbl_num:SetTextStr(#self.selectList)
    --
    self.tab_idx = self:GetFirstTypeIndex()
    self.box_tab:SetItemNum(#gemTypeList)
    self.box_tab:SetFirstItem(self.tab_idx-1)
    --
    self.super.Start(self, self.ui, title or "", true, nil, false)
end

function GemSelectView:Over()
    self.selectList = {}
    --
    self.super.Over(self)
end

function GemSelectView:GetFirstTypeIndex()
    for idx, info in ipairs(self.gemTypeList) do
        if self.gemList[info.stoneId] and 0 ~= #self.gemList[info.stoneId] then
            return idx
        end
    end
    return 1
end

function GemSelectView:SetTabBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.gemTypeList[index]
    if not data then return end
    --
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local img_select = wolf.UnitUIMgr:GetUINode(btn, "img_select")
    local icon       = wolf.UnitUIMgr:GetUINode(btn, "icon")
    local rich_name  = wolf.UnitUIMgr:GetUINode(btn, "rich_name")
    --
    icon:SetImageFileInfo("Data/Art/UI_new/icon_gem.plist")
    icon:SetImageInfo(data.stonePic)
    local cnt = self.gemList[data.stoneId] and #self.gemList[data.stoneId] or 0
    rich_name:SetTextStr(string.format(Utils.GetString("suits_deco_select_info_5"), "new_"..Utils.GetQuality(data.quality).."2", data.stoneName, cnt))
    img_select:SetVisible(self.tab_idx==index)
    if self.tab_idx == index then
        self.selectVid = nil
        self._tGemInfo = self.gemList[data.stoneId] or {}
        self.box_gem:SetItemNum(#self._tGemInfo)
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if self.tab_idx == index then return end
        self.tab_idx = index
        self.box_tab:RefreshItem()
    end)
end

function GemSelectView:SetGemBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self._tGemInfo[index]
    if not data then return end
    --
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local panel_trigger = wolf.UnitUIMgr:GetUINode(btn, "panel_trigger")
    local panel_random = wolf.UnitUIMgr:GetUINode(btn, "panel_random")
    local panel_base = wolf.UnitUIMgr:GetUINode(btn, "panel_base")
    local rich_lv = wolf.UnitUIMgr:GetUINode(btn, "rich_lv")
    local lbl_star = wolf.UnitUIMgr:GetUINode(btn, "lbl_star")
    local img_gou = wolf.UnitUIMgr:GetUINode(btn, "img_gou")
    local lbl_name = wolf.UnitUIMgr:GetUINode(btn, "lbl_name")
    local img_qual_bg = wolf.UnitUIMgr:GetUINode(btn, "img_qual_bg")
    local icon = wolf.UnitUIMgr:GetUINode(btn, "icon/panel_suits_decoration")
    --
    rich_lv:SetTextStr(string.format(Utils.GetString("suits_deco_select_info_2"), data.lv))
    lbl_star:SetTextStr("")
    lbl_name:SetTextStr(data.itemInfo.name)
    lbl_name:SetTextTemplate("new_"..Utils.GetQuality(data.itemInfo.quality))
    img_qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(data.itemInfo.quality))
    local iconDeco = require("src.app.gem.view.GemItem").new(icon)
    iconDeco:Start(data.itemInfo, nil, GemMgr.GemItemStatus.DRESS)
    --
    img_gou:SetVisible(table.indexof(self.selectList, data.itemInfo.bagVid)~=false)
    --
    wolf.UnitUIMgr:GetUINode(panel_base, "lbl_attr"):SetTextStr(data.attrs[1].attrDef:GetNameString()..data.attrs[1].attrDef:GetValueString())
    --
    for i = 1, 3 do
        local attr = data.attrs[i+1]
        local html_str = Utils.GenerateHtmlStr({attr.attrDef:GetNameString()..attr.attrDef:GetValueString(), attr.isActivated and "new_zhanli2" or "new_common2", 20})
        local rich_attr = wolf.UnitUIMgr:GetUINode(panel_random, "rich_attr"..i)
        rich_attr:SetTextStr(html_str)
    end
    --
    local function SelectDeco()
        local idx = table.indexof(self.selectList, data.itemInfo.bagVid)
        if false == idx then
            if #self.selectList >= self.selectCnt then
                self.selectList[self:GetLastActiveIdx()] = data.itemInfo.bagVid
                if self.multiSelectList then
                    self.multiSelectList[self:GetLastActiveIdx()] = data.itemInfo.bagVid
                end
                self.box_gem:RefreshItem()
            else
                img_gou:Show()
                table.insert(self.selectList, data.itemInfo.bagVid)
                if self.multiSelectList then
                    self.multiSelectList[self:GetActiveIdx()] = data.itemInfo.bagVid
                end
            end
        else
            local vid = table.remove(self.selectList, idx)
            if self.multiSelectList then
                self.multiSelectList[table.indexof(self.multiSelectList, vid)] = -1
            end
            img_gou:Hide()
        end
        self.img_num:SetVisible(self.selectCnt > 1 and 0 ~= #self.selectList)
        self.lbl_num:SetTextStr(#self.selectList)
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectDeco)
end

function GemSelectView:GetLastActiveIdx()
    for i = #self.multiSelectList, -1, 1 do
        if -1 ~= self.multiSelectList[i] then
            return i
        end
    end
    return 1
end

function GemSelectView:GetActiveIdx()
    if -1 == self.multiSelectList[self.firstIdx] then
        return self.firstIdx
    else
        for idx, vid in ipairs(self.multiSelectList) do
            if -1 == vid then
                return idx
            end
        end
    end
end

return GemSelectView