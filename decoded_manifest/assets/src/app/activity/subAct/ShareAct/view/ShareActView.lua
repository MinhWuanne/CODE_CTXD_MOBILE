local ShareActView = class("ShareActView")

function ShareActView:ctor(owner)
    self.owner = owner

    self.taskStatus = {UNREACH = 1, REACH = 2, COMPLETE = 3, OVERDUE = 4}
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/share_activity.layout")
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_share")

    self.image_qrcode   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_qrcode/image_qrcode")

    self.btn_share      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_qrcode/btn_recv/btn")
    self.btn_share:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        PageMgr.OpenView("src.app.share.view.ShareView", Common.Pack(nil), Common.Pack(0, nil), false)
    end)

    self.box            = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()

        self:_UpdateBoxItem(item, index)
    end)
end

function ShareActView:Start(datas)
    --
    ActivityMgr.SetTime(-1)
    --
    self:UpdateUI(datas)
    --
    self.ui:Show()
    -- 更新玩家信息
    local file_name = string.format("%sQRcode_%s_%s_144.png", wolf.Utility:GetUserSaveDirectory(), PlayerData.uniqueId, "4")
    if cc.FileUtils:getInstance():isFileExist(file_name) == false then
        if ProductLine.efunXM then
            self.image_qrcode:SetImageFileInfo("Data/Art/UI_new/ui_activity.plist")
            self.image_qrcode:SetImageInfo("hw_xm_qrcode")
            self.image_qrcode:SetLocalScale(0.3)
        else
            self.image_qrcode:SetImageFileInfo("Data/Art/UI_new/ui_activity.plist")
            self.image_qrcode:SetImageInfo("huodong_erweima")
            self.image_qrcode:SetLocalScale(1.0)
        end
    else
        self.image_qrcode:SetImage(file_name)
        self.image_qrcode:SetLocalScale(cc.p(0.7, 0.7))
    end
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_qrcode/btn_recv/btn/label"):SetTextStr("activity_share_btn_share")
    --
    DoEvent.AddListenEvent(Evt.Evt_Share_Activity_Update, function ( ... ) end)
end

function ShareActView:Over()
    DoEvent.RemoveEvent(Evt.Evt_Share_Activity_Update, self.resultID)
    DoEvent.RemoveListenEvent(Evt.Evt_Share_Activity_Update)
    --
    self.ui:Hide()

    self.data = nil
    self.share_type = nil
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function ShareActView:UpdateUI(datas)
    self.data = {}
    for idx = 1, #datas.taskList do
        if datas.taskList[idx].state ~= self.taskStatus.UNREACH then
            table.insert(self.data, datas.taskList[idx])
        end
    end
    self.box:SetItemNum(#self.data)
end

function ShareActView:_UpdateBoxItem(item, index)
    local task_info = self.data[index]

    -- 信息
    local label_text = wolf.UnitUIMgr:GetUINode(item, "label_text")
    label_text:SetTextStr(string.format('<FONT "template"="new_common" "size"="20">%s</FONT>', task_info.requestList[1].requestName))
    local label_number = wolf.UnitUIMgr:GetUINode(item, "label_number")
    label_number:SetTextStr(string.format('<FONT "template"="new_common" "size"="20">(%s/%s)</FONT>', task_info.requestList[1].currVal, task_info.requestList[1].needVal))

    -- 奖励
    for idx = 1, 2 do
        local node_reward = wolf.UnitUIMgr:GetUINode(item, "panel_rewards/reward" .. tostring(idx))
        local info = task_info.rewardList[idx]
        if info ~= nil then
            local data = UIicon.CreateItemData()
            data.id    = info.itemId
            data.type  = info.type
            data.name  = info.name
            data.num   = info.num
            data.pic   = info.pic or ""
            data.quality = info.quality or 0
            data.rare  = info.rare or false
            data.tip     = true
            UIicon.SetItem(node_reward, data, nil)
        else
            node_reward:Hide()
        end
    end

    -- 领取
    local btn_reward = wolf.UnitUIMgr:GetUINode(item, "panel_btns/btn_reach/btn")
    local img_recv = wolf.UnitUIMgr:GetUINode(item, "panel_btns/img_recv")
    if     task_info.state == self.taskStatus.UNREACH
        or task_info.state == self.taskStatus.REACH then
        btn_reward:Show()
        img_recv:Hide()

        
        if task_info.completed == true then
            local function ClickShare()
                local function Response( ... )
                    self.owner:CallGetShareTaskInfo(function ( args )
                        self:UpdateUI(args)
                    end)
                end
                self.resultID = DoEvent.RequestEvent(Evt.Evt_Share_Activity_Update, Response)
                PageMgr.OpenView("src.app.share.view.ShareView", Common.Pack(nil), Common.Pack(0, task_info.taskId, task_info.taskPic), false)
            end
            local function ClickReward()
                self.owner:CallGetReward(task_info.taskId, function ()
                    self.data[index].state = self.taskStatus.OVERDUE
                    self:_UpdateBoxItem(item, index)
                end)
            end

            if task_info.isShared then
                wolf.UnitUIMgr:GetUINode(btn_reward, "label"):SetTextStr("activity_share_btn_got")
                btn_reward:UIActive()
                btn_reward:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClickReward)
            else
                wolf.UnitUIMgr:GetUINode(btn_reward, "label"):SetTextStr("activity_share_btn_share")
                btn_reward:UIActive()
                btn_reward:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClickShare)
            end
        else
            wolf.UnitUIMgr:GetUINode(btn_reward, "label"):SetTextStr("activity_share_btn_share")
            btn_reward:UIForbid()
            btn_reward:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        end
    elseif task_info.state == self.taskStatus.COMPLETE then
        btn_reward:Hide()
        img_recv:Show()
    elseif task_info.state == self.taskStatus.OVERDUE then
        btn_reward:Hide()
        img_recv:Show()
    end
end

return ShareActView