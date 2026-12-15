local SuitDecoSelectView = class("SuitDecoSelectView", require "src.app.common.view.UIDialogNew")

function SuitDecoSelectView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/deco_select.layout")
    --
    self.tab_idx = 1
    self.selectIdx = nil
    self.selectVid = nil
    self.selectList = {}
    --
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root")
    self.box_deco = wolf.UnitUIMgr:GetUINode(self.ui, "panel_deco/box_deco")
    self.btn_left = wolf.UnitUIMgr:GetUINode(self.ui, "panel_deco/left")
    self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "panel_deco/right")
    self.box_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab/box_tab")
    self.img_num = wolf.UnitUIMgr:GetUINode(self.ui, "img_num")
    self.lbl_num = wolf.UnitUIMgr:GetUINode(self.img_num, "num")
    self.btn_confirm = wolf.UnitUIMgr:GetUINode(self.ui, "btn_confirm")

    self.box_deco:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetDecoBox(evt)
    end)
    self.box_tab:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetTabBox(evt)
    end)
    --
    UIbtn.MakeBtn(self.btn_confirm, "san_slg_common_confirm", function()
        -- if #self.selectList == 0 then
        --     MessageInfo.ShowMsgError("suits_deco_select_info_6")
        -- else
            if self.confirmFunc then
                self.confirmFunc(self.multiSelectList)
            end
        -- end
    end)

    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_deco, 383)
    self.super.ctor(self, DialogType.tishi)
end

function SuitDecoSelectView:Start(decoTypeList, decoList, selectCnt, multiSelectList, firstIdx, title, confirmFunc)
    self.decoTypeList = decoTypeList
    self.decoList = decoList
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
    self.box_tab:SetItemNum(#decoTypeList)
    self.box_tab:SetFirstItem(self.tab_idx-1)
    self.super.Start(self, self.ui, title or "", true, nil, false)
end

function SuitDecoSelectView:Over()
    self.selectList = {}
    self.super.Over(self)
end

function SuitDecoSelectView:GetFirstTypeIndex()
    for idx, info in ipairs(self.decoTypeList) do
        if 0 ~= #self.decoList[info.setType] then
            return idx
        end
    end
    return 1
end

function SuitDecoSelectView:SetTabBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.decoTypeList[index]
    --
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local img_select = wolf.UnitUIMgr:GetUINode(btn, "img_select")
    local icon       = wolf.UnitUIMgr:GetUINode(btn, "icon")
    local rich_name  = wolf.UnitUIMgr:GetUINode(btn, "rich_name")
    --
    local i, j = string.find(data.pic, "_"..Utils.GetQuality(data.quality))
    icon:SetImageInfo(string.sub(data.pic, 1, i-1))
    local cnt = self.decoList[data.setType] and #self.decoList[data.setType] or 0
    rich_name:SetTextStr(string.format(Utils.GetString("suits_deco_select_info_5"), "new_"..Utils.GetQuality(data.quality).."2", data.name, cnt))
    img_select:SetVisible(self.tab_idx==index)
    if self.tab_idx == index then
        self.selectVid = nil
        self.decoType = data.setType
        self._tDecoInfo = self.decoList[data.setType] or {}
        self.box_deco:SetItemNum(#self._tDecoInfo)
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if self.tab_idx == index then return end
        self.tab_idx = index
        self.box_tab:RefreshItem()
    end)
end

function SuitDecoSelectView:SetDecoBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self._tDecoInfo[index]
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
    lbl_star:SetTextStr(string.format(Utils.GetString("suits_deco_select_info_3"), data.star))
    lbl_name:SetTextStr(data.name)
    lbl_name:SetTextTemplate("new_"..Utils.GetQuality(data.quality))
    img_qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(data.quality))
    local iconDeco = require("src.app.suits.view.SuitsDeocItem").new(icon)
    iconDeco:Start(data, data.pos, 3)
    --
    img_gou:SetVisible(table.indexof(self.selectList, data.bagVid)~=false)
    --
    local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
    attrDef:SetData(data.mainAttr.currMainStr)
    wolf.UnitUIMgr:GetUINode(panel_base, "lbl_attr"):SetTextStr(attrDef:GetNameString()..attrDef:GetValueString())
    --
    -- for i = 1, 4 do
    --     local attr = data.extraAttr.attrs[i]
    --     local rich_attr = wolf.UnitUIMgr:GetUINode(panel_random, "rich_attr"..i)
    --     local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
    --     attrDef:SetData(attr.delta)
    --     rich_attr:SetTextStr(Utils.GenerateHtmlStr({
    --         attrDef:GetNameString()..attrDef:GetValueString(),
    --         attr.isActivated and "new_zhanli2" or "new_common2", 20}))
    -- end
    local page = wolf.UnitUIMgr:GetUINode(panel_random, "page")
    page:ClearPage()
    for i, attr in ipairs(data.extraAttr.attrs) do
        local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
        attrDef:SetData(attr.delta)
        local richtext = UIHelper.CreateUIRichText(350, {attrDef:GetNameString()..attrDef:GetValueString(), attr.isActivated and "new_zhanli2" or "new_common2", 20})
        page:AddPage(richtext)
        if i ~= #data.extraAttr.attrs then
            page:AddPage(5)
        end
    end
    --
    local str = ""
    for i = 1, 2 do
        -- local rich_attr = wolf.UnitUIMgr:GetUINode(panel_trigger, "rich_attr"..i)
        -- rich_attr:SetTextStr(Utils.GenerateHtmlStr({data.setDesc[i], "new_common2", 20}))
        -- str = str .. string.format(Utils.GetString("suits_attr_info_7"), "new_common2", ((i==1) and "" or "\n")..data.setDesc[i] .. '')
        str = str ..  ((i==1) and "" or "\n") .. data.setDesc[i]
    end
    local lbl_attr = wolf.UnitUIMgr:GetUINode(panel_trigger, "lbl_attr")
    lbl_attr:SetTextStr(str)
    --
    local function SelectDeco()
        local idx = table.indexof(self.selectList, data.bagVid)
        if false == idx then
            if #self.selectList >= self.selectCnt then
                self.selectList[self:GetLastActiveIdx()] = data.bagVid
                if self.multiSelectList then
                    self.multiSelectList[self:GetLastActiveIdx()] = data.bagVid
                end
                self.box_deco:RefreshItem()
            else
                img_gou:Show()
                table.insert(self.selectList, data.bagVid)
                if self.multiSelectList then
                    self.multiSelectList[self:GetActiveIdx()] = data.bagVid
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

function SuitDecoSelectView:GetLastActiveIdx()
    for i = #self.multiSelectList, -1, 1 do
        if -1 ~= self.multiSelectList[i] then
            return i
        end
    end
    return 1
end

function SuitDecoSelectView:GetActiveIdx()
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

return SuitDecoSelectView