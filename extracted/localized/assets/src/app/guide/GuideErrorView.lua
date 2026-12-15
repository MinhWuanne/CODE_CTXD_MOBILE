local GuideErrorView = class("GuideErrorView")

function GuideErrorView:ctor()
    self.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/guide_error.layout", true)

    self.root = wolf.UnitUIMgr:GetUINode(self.ui_root, "Layout_guide_error/Panel")
    self.root:Hide()

    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui_root)
    wolf.UnitUIMgr:GetInstance():SetUILevel(self.ui_root, 6)

    self.hasshow = false
end

function GuideErrorView:Free()
	self:Close()

	self.ui_root = nil
	self.root    = nil
    self.hasshow = false

	wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/guide_error.layout")
end

function GuideErrorView:Show(text)
    local button_relogin = wolf.UnitUIMgr:GetUINode(self.root, "content/dialog/btn/ui_btn_yellow")
    UIbtn.MakeBtn(button_relogin, "network_btn_logout", function() self:BackToLogin() end)

    local rich_text = wolf.UnitUIMgr:GetUINode(self.root, "content/text/rich_text")
    rich_text:SetTextStr(Common.DialogBox_Str(wolf.TranslateMgr:GetInstance():GetText(text)))

    self.root:Show()

    self.hasshow = true
end

function GuideErrorView:Close(right_guide)
    self.root:Hide()

    if right_guide ~= nil then
        self.hasshow = false
    end
end

function GuideErrorView:IsShow()
    if self.hasshow == nil then
        return false
    else
        return self.hasshow
    end
end

function GuideErrorView:BackToLogin()
	Network.ReLogin()
end

return GuideErrorView
