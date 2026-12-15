local ZipPackageView = class("ZipPackageView")

function ZipPackageView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/download_package.layout", true)
    self.root   = wolf.UnitUIMgr:GetUINode(self.layout, "rootview/root")

    self.ui_bar      = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/bar")
    self.ui_bar_act  = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/bar_act/act")
    self.ui_tips_net = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/tips_net")
    self.ui_tips_bar = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/tips_progress")

    self.rewardsList = {}
    self.box_rewards = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/box_rewards")
    self.box_rewards:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:_SetBoxItem(evt) 
    end)

    local button_close = wolf.UnitUIMgr:GetUINode(self.root, "closebtn")
    button_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function () self:_DoCloseView() end)

    self.button_continue = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/ui_btn_yellow")
    UIbtn.MakeBtn(self.button_continue, "download_package_btn_continue", function()
        wolf.UnitUIMgr:GetUINode(self.root, "closebtn"):Hide()
        UIbtn.ForbidBtn(self.button_continue)
        ZipPackageMgr.StartDownload()
    end)
end

function ZipPackageView:Start()
    self.root:Show()

    self.ui_bar:SetMaxNum(1000)
    self.ui_bar:SetCurNum(0, true)

    if Network.GetNetState() == 2 then
        self.ui_tips_net:SetTextStr("download_package_tips_net_1")
    else
        self.ui_tips_net:SetTextStr("download_package_tips_net_2")
    end

    if ZipPackageMgr.CheckDownloadStatus() then
        wolf.UnitUIMgr:GetUINode(self.root, "closebtn"):Hide()
        UIbtn.ForbidBtn(self.button_continue)
    else
        UIbtn.ActiveBtn(self.button_continue)
        if ValueModify.GetValue(ValueModify.type.player_lv) >= 8 then
            wolf.UnitUIMgr:GetUINode(self.root, "closebtn"):Hide()
        else
            wolf.UnitUIMgr:GetUINode(self.root, "closebtn"):Show()
            wolf.UnitUIMgr:GetUINode(self.root, "closebtn/img_yd"):Hide()
        end
    end
    --
    self:_GetDownloadReward()
    ZipPackageMgr.Start(function(var1, var2, code) self:_UpdateProgress(var1, var2, code) end)
end

function ZipPackageView:Over()
    if self.root then
        self.root:Hide()
        ZipPackageMgr.Over()
        --
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/download_package.layout")
        self.root = nil
    end
end

function ZipPackageView:_TranslateSize(size)
    local str_result = tostring(size / 1024 / 1024)
    local num_strs = string.split(str_result, ".")

    if     #num_strs == 0 then
        str_result = "0.00"
    elseif #num_strs == 1 then
        str_result = num_strs[1] .. ".00"
    else
        str_result = num_strs[1] .. "." .. string.sub(num_strs[2], 1, 2)
    end

    return str_result
end

function ZipPackageView:_UpdateProgress(cur_size, total_size, code)
    self.ui_bar:SetMaxNum(total_size)
    self.ui_bar:SetCurNum(cur_size, true)
    
    --
    if "DOWNLOAD" == code then
        local progress_text = self:_TranslateSize(cur_size) .. "M / " .. self:_TranslateSize(total_size) .. "M"
        self.ui_tips_bar:SetTextStr(progress_text)
        self.ui_bar_act:SetLocalPos(cc.p(self.ui_bar:GetSize().x * self.ui_bar:GetPercentage(), -8))
    elseif "UNZIP" == code then
        self.ui_tips_bar:SetTextStr("hot_update_info_105")
    elseif "FINISH" == code then
        self.ui_tips_bar:SetTextStr("download_package_complete")
        self.ui_bar_act:Hide()
        wolf.UnitUIMgr:GetUINode(self.root, "closebtn"):Show()
        wolf.UnitUIMgr:GetUINode(self.root, "closebtn/img_yd"):Show()
    else
        wolf.UnitUIMgr:GetUINode(self.root, "closebtn"):Show()
        wolf.UnitUIMgr:GetUINode(self.root, "closebtn/img_yd"):Hide()
    end
end

function ZipPackageView:_DoCloseView()
    PageMgr.CloseView()
end

function ZipPackageView:_SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.rewardsList[index]
    if not data then return end

    UIicon.SetItem(ui, UIicon.ItemDataWithTips(data))
end

function ZipPackageView:_GetDownloadReward()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.rewardsList = recv_data.data.rewardItems
            self.box_rewards:SetItemNum(#self.rewardsList)
        end
    end
    Network.Send_A("player@preViewPackageReward", {}, Recv)
end

return ZipPackageView