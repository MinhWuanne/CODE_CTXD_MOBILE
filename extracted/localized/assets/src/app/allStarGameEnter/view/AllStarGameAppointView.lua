local AllStarGameQueueView = class("AllStarGameQueueView",require("src.app.common.view.UIDialogNew"))

function AllStarGameQueueView:ctor(root)
    self.cur_select_idx = 0
    self.official_data = nil
    self.player_uniqueId = nil
    self.official_id = nil
    self.exist_btn_sure = false
    self.callback = nil

    self.super.ctor(self, DialogType.tishi)
    self.ui = root
    self.ui:Show()

    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:UpdateBoxItem(event)
    end)
end

function AllStarGameQueueView:Start(data, pUid, callback)
    self.super.Start(self, self.ui, true, true, nil, false, false)
    self:SetTitle("all_star_game_appoint_official_title")

    self.player_uniqueId = pUid
    self.official_data = data.guanzhiInfo
    self.callback = callback
    self.box:SetItemNum(#self.official_data)
end

function AllStarGameQueueView:Over()
    self.ui:Hide()
    self.super.Over(self)
end

function AllStarGameQueueView:UpdateBoxItem(event)
    local objectData = event:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()
    local data = self.official_data[index]

    local img_flag = wolf.UnitUIMgr:GetUINode(item, "img_flag")
    local label_official = wolf.UnitUIMgr:GetUINode(item, "label_official")
    if index == 1 then
        img_flag:SetImageInfo("image_appoint_junshi")
        label_official:SetTextStr("all_star_game_appoint_junshi_title")
    else
        img_flag:SetImageInfo("image_appoint_yipin")
        label_official:SetTextStr("all_star_game_appoint_yipin_title")
    end

    local btn_select_box = wolf.UnitUIMgr:GetUINode(item, "btn_select_box")
    btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        if self.cur_select_idx == index then
            return
        end
        for i=1,#self.official_data do
            wolf.UnitUIMgr:GetUINode(self.box:GetItemControl(i - 1), "btn_select_box/img_select"):Hide()
        end
        self.cur_select_idx = index
        wolf.UnitUIMgr:GetUINode(item, "btn_select_box/img_select"):Show()
        self.official_id = data.guanzhiId
    end)

    local img_select = wolf.UnitUIMgr:GetUINode(item, "btn_select_box/img_select")
    img_select:Hide()

    local panel_role = wolf.UnitUIMgr:GetUINode(item, "panel_role")
    if data.info then
        btn_select_box:Hide()
        panel_role:Show()

        UIicon.SetItem(panel_role, UIicon.RolePicsWithName(data.info))

    else
        btn_select_box:Show()
        panel_role:Hide()

        if self.exist_btn_sure == false then
            self.exist_btn_sure = true

            self.super.SetBtn(self, nil, function ( ... )
                if self.official_id then
                    PageMgr.CloseView()
                    AllStarGameEnterMgr.ShowRule("all_star_game_appoint_confirm_tips", function ( ... )
                        AllStarGameEnterMgr.ToAppoint(self.player_uniqueId, self.official_id, self.callback)
                    end)
                else
                    MessageInfo.ShowMsgError("all_star_game_appoint_tips")
                end
            end)
        end
    end
end
return AllStarGameQueueView