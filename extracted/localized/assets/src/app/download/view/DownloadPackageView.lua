local DownloadPackageView = class("DownloadPackageView")

function DownloadPackageView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/download_package.layout", true)
    self.root   = wolf.UnitUIMgr:GetUINode(self.layout, "rootview/root")

    self.ui_bar      = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/bar")
    self.ui_bar_act  = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/bar_act/act")
    self.ui_tips_net = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/tips_net")
    self.ui_tips_bar = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/tips_progress")

    local button_close = wolf.UnitUIMgr:GetUINode(self.root, "closebtn")
    button_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function () self:_DoCloseView() end)

    self.button_not = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/ui_btn_blue")
    UIbtn.MakeBtn(self.button_not, "download_package_btn_not", function() self:_DoDownloadCancel() end)
    self.button_continue = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/ui_btn_yellow")
    UIbtn.MakeBtn(self.button_continue, "download_package_btn_continue", function() self:_DoDownloadContinue() end)
end

function DownloadPackageView:Start()
    self.root:Show()

    self.ui_bar:SetMaxNum(1000)
    self.ui_bar:SetCurNum(0, true)

    if Network.GetNetState() == 2 then
        self.ui_tips_net:SetTextStr("download_package_tips_net_1")
    else
        self.ui_tips_net:SetTextStr("download_package_tips_net_2")
    end

    --
    DownloadPackageMgr.StartDownload(function(var1, var2) self:_UpdateProgress(var1, var2) end)
    DownloadPackageMgr.ViewListener(DownloadPackageMgr.DownloadSize, DownloadPackageMgr.DownloadSizeTotal)
end

function DownloadPackageView:Over()
    AppUser.RemoveUpdate("DownloadPackageMgr")

    self.root:Hide()
    --
    DownloadPackageMgr.CancelDownload()
    TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboLv8Begin,false,"")
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/download_package.layout")
end

function DownloadPackageView:_TranslateSize(size)
    local str_result = tostring(size / 1024 / 1024)
    local num_strs = string.split(str_result, ".")

    if     #num_strs == 0 then
        str_result = "0.0000"
    elseif #num_strs == 1 then
        str_result = num_strs[1] .. ".0000"
    else
        str_result = num_strs[1] .. "." .. string.sub(num_strs[2], 1, 4)
    end

    return str_result
end

function DownloadPackageView:_UpdateProgress(cur_size, total_size)
    self.ui_bar:SetMaxNum(total_size)
    self.ui_bar:SetCurNum(cur_size, true)
    
    if cur_size == total_size then
        self.ui_tips_bar:SetTextStr("download_package_complete")
        self.ui_bar_act:Hide()
    else
        local progress_text = self:_TranslateSize(cur_size) .. "M / " .. self:_TranslateSize(total_size) .. "M"
        self.ui_tips_bar:SetTextStr(progress_text)
        self.ui_bar_act:SetLocalPos(cc.p(self.ui_bar:GetSize().x * self.ui_bar:GetPercentage(), 0))
    end
end

function DownloadPackageView:_DoCloseView()
    PageMgr.CloseView()
end

function DownloadPackageView:_DoDownloadCancel()
    PageMgr.CloseView()
    --
    -- self.ui_tips_net:Hide()
    -- self.button_not:Hide()
    -- self.button_continue:Hide()
end

function DownloadPackageView:_DoDownloadContinue()
    --
    AppUser.AddUpdate("DownloadPackageMgr", DownloadPackageMgr.Update)
    --
    -- self.ui_tips_net:Hide()
    -- self.button_not:Hide()
    -- self.button_continue:Hide()
end

return DownloadPackageView