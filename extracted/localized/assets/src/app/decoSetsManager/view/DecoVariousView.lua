local DecoVariousView = class("DecoVariousView", require "src.app.common.view.UIDialogNew")

function DecoVariousView:ctor(ui)
    self.ui = ui

    self.selectType = nil

    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.btn_left = wolf.UnitUIMgr:GetUINode(self.ui, "left")
    self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "right")

    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetDecoBox(evt)
    end)

    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box, 383)
    self.super.ctor(self, DialogType.tishi)
end

function DecoVariousView:Start(setDesc, setType, callback)
    self.setDesc = setDesc
    self.selectType = setType
    --
    self.box:SetItemNum(#self.setDesc)
    --
    self.super.Start(self, self.ui, "deco_manager_info_7", true, nil, false)
    self.super.SetBtn(self, "san_slg_common_ok", function()
        if callback then
            callback(self.selectType)
        end
        PageMgr.CloseView()
    end)
end

function DecoVariousView:Over()
    self.super.Over(self)
end

function DecoVariousView:SetDecoBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.setDesc[index]
    --
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local lbl_eff = wolf.UnitUIMgr:GetUINode(btn, "lbl_eff")
    local rich_lv = wolf.UnitUIMgr:GetUINode(btn, "rich_lv")
    local lbl_star = wolf.UnitUIMgr:GetUINode(btn, "lbl_star")
    local img_gou = wolf.UnitUIMgr:GetUINode(btn, "img_gou")
    local lbl_name = wolf.UnitUIMgr:GetUINode(btn, "lbl_name")
    local img_qual_bg = wolf.UnitUIMgr:GetUINode(btn, "img_qual_bg")
    local icon = wolf.UnitUIMgr:GetUINode(btn, "icon")
    --
    rich_lv:SetTextStr(string.format(Utils.GetString("deco_manager_info_9"), DecoSetsMgr.decoSetsCtrl:GetDecoNum(data.setType)))
    lbl_star:SetVisible(false)
    lbl_name:SetTextStr(data.name)
    lbl_name:SetTextTemplate("new_"..Utils.GetQuality(data.quality))
    img_qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(data.quality))
    data.type = SanItemType.TYPE_SUIT
    local i, j = string.find(data.pic, "_"..Utils.GetQuality(data.quality))
    icon:SetImageInfo(string.sub(data.pic, 1, i-1))
    --
    img_gou:SetVisible(self.selectType==data.setType)
    --
    local str = ""
    for i = 1, 2 do
        str = str ..  ((i==1) and "" or "\n") .. data.setDetails[i]
    end
    lbl_eff:SetTextStr(str)
    --
    local function SelectDeco()
        if self.selectType == data.setType then
            self.selectType = nil
        else
            self.selectType = data.setType
        end
        self.box:RefreshItem()
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectDeco)
end

return DecoVariousView