local AppointDiceView = class("AppointDiceView",require("src.app.common.view.UIDialogNew"))

function AppointDiceView:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.ui = root
    self.ui:Show()

    self.cur_dice_index = 1
end

function AppointDiceView:Start()
    self.super.Start(self, self.ui, true, true, nil, false, false)
    self:SetTitle("yysz_dice_desc2")

    self.box_dice = wolf.UnitUIMgr:GetUINode(self.ui, "img_bg/box_dice")
    self.box_dice:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:UpdatecBoxDiceItem(event)
    end)
    self.box_dice:SetItemNum(6)

    self.super.SetBtn(self, nil, function ( ... )
        YunYouShenZhouMgr.GetMoveData(self.cur_dice_index, function ()
            local data = YunYouShenZhouMgr.dataMgr:GetMoveData()
            if data then
                PageMgr.CloseView()
                YunYouShenZhouMgr.ShowHeroRunAction()
            end
        end)
    end)
end

function AppointDiceView:Over()
    self.ui:Hide()
    self.super.Over(self)
end

function AppointDiceView:UpdatecBoxDiceItem( evt )
    local objectData = evt:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()

    local btn_dice = wolf.UnitUIMgr:GetUINode(item, "btn_dice")
    btn_dice:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        self.cur_dice_index = index
        self.box_dice:SetItemNum(6)
    end)

    local img_bg = wolf.UnitUIMgr:GetUINode(btn_dice, "img_bg")
    if index == self.cur_dice_index then
        img_bg:Show()
    else
        img_bg:Hide()
    end

    local img_dice = wolf.UnitUIMgr:GetUINode(btn_dice, "img_dice")
    img_dice:SetImageInfo("yysz_dice_"..index)
end

return AppointDiceView