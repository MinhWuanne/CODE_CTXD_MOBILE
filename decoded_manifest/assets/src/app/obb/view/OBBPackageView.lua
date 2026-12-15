local OBBPackageView = class("OBBPackageView")


-- 用于辅助btn
local UIbtn = {}

-- ui   (按钮模板)
-- text (按钮文字)
-- func (按钮回调)
function UIbtn.MakeBtn(ui, text, func)
    assert(ui, "UIbtn.MakeBtn ui error")
    --
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    if func then
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    end
    --
    local label = wolf.UnitUIMgr:GetUINode(ui, "btn/label")
    label:SetTextStr(text)
end

function UIbtn.ForbidBtn(ui)
    assert(ui, "UIbtn.ForbidBtn ui error")
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:UIForbid()
end

function UIbtn.ActiveBtn(ui)
    assert(ui, "UIbtn.ActiveBtn ui error")
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:UIActive()
end

function UIbtn.MakeBtnLarge(ui, num, text, func)
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    if func then
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    end
    --
    for i=1,9 do
        local label = wolf.UnitUIMgr:GetUINode(ui, "btn/" .. i)
        if label then
            label:Hide()
        end
    end
    local label = wolf.UnitUIMgr:GetUINode(ui, "btn/" .. num)
    label:SetTextStr(text)
    label:Show()
end

function UIbtn.ForbidBtnLarge(ui)
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:UIForbid()
end

function UIbtn.ActiveBtnLarge(ui)
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:UIActive()
end


function OBBPackageView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/download_package.layout", true)
    self.root   = wolf.UnitUIMgr:GetUINode(self.layout, "rootview/root")

    self.ui_bar      = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/bar")
    self.ui_bar_act  = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/bar_act/act")
    self.ui_tips_net = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/tips_net")
    self.ui_tips_bar = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/tips_progress")
    self.tips        = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/tips")
    self.tips:SetTextStr("android_obb_connect_tip")
    local button_close = wolf.UnitUIMgr:GetUINode(self.root, "closebtn")
    button_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function () self:_DoCloseView() end)
    button_close:Hide()
    -- self.button_not = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/ui_btn_blue")
    -- UIbtn.MakeBtn(self.button_not, "download_package_btn_not", function() self:_DoDownloadCancel() end)
    self.button_continue = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/ui_btn_yellow")
    UIbtn.MakeBtn(self.button_continue, "download_package_btn_continue", function() self:_DoDownloadContinue() end)
    self.button_continue:Hide()
    --隐藏的部分
    local panel_info = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/panel_info")
    panel_info:Hide()

    local tips_reward = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/tips_reward")
    tips_reward:Hide()

    local box_rewards = wolf.UnitUIMgr:GetUINode(self.root, "panel_progress/box_rewards")
    box_rewards:Hide()
end

function OBBPackageView:Start()
    self.root:Show()

    self.ui_bar:SetMaxNum(1000)
    self.ui_bar:SetCurNum(0, true)

    if Network.GetNetState() == 2 then
        self.ui_tips_net:SetTextStr("download_package_tips_net_1")
    else
        self.ui_tips_net:SetTextStr("download_package_tips_net_2")
    end
end

function OBBPackageView:Over()
    self.root:Hide()
    TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboLv8Begin,false,"")
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/download_package.layout")
end

function OBBPackageView:UpdateView( tips,downloadState )
    if downloadState then
        UIbtn.MakeBtn(self.button_continue, "download_package_btn_not", function() self:_DoDownloadCancel() end)
    else
        UIbtn.MakeBtn(self.button_continue, "download_package_btn_continue", function() self:_DoDownloadContinue() end)
    end
    if not tips or string.len(tips) < 3 then
        tips = "android_obb_downloading_tip"
    end
    self.tips:SetTextStr(tips)
end


function OBBPackageView:_TranslateSize(size)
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

function OBBPackageView:_UpdateProgress(pro_str)
    local infos = string.split(pro_str,",")
    local total_size = infos[2]
    local cur_size = infos[1]
    self.ui_bar:SetMaxNum(total_size)
    self.ui_bar:SetCurNum(cur_size, true)
    
    if cur_size == total_size then
        self.ui_tips_bar:SetTextStr("download_package_complete")
        self.ui_bar_act:Hide()
        OBBPackageMgr._UnZip()
    else
        local progress_text = self:_TranslateSize(cur_size) .. "M / " .. self:_TranslateSize(total_size) .. "M"
        self.ui_tips_bar:SetTextStr(progress_text)
        self.ui_bar_act:SetLocalPos(cc.p(self.ui_bar:GetSize().x * self.ui_bar:GetPercentage(), 0))
    end
end

function OBBPackageView:_DoCloseView()
end

function OBBPackageView:_DoDownloadCancel()
    OBBPackageMgr.PauseDownLoad()
    --
    -- self.ui_tips_net:Hide()
    -- self.button_not:Hide()
    -- self.button_continue:Hide()
end

function OBBPackageView:_DoDownloadContinue()
    OBBPackageMgr.StartDownload()
    --
    --
    -- self.ui_tips_net:Hide()
    -- self.button_not:Hide()
    -- self.button_continue:Hide()
end

return OBBPackageView