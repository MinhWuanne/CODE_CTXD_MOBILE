local UIDialog = class("UIDialog")

function UIDialog:ctor(size)
    assert(size.h and size.y, "UIDialog: invalid size")

    self._layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/ui_dialog.layout")
    self._screen = wolf.UnitUIMgr:GetUINode(self._layout, "screen")
    self._screen.btn = wolf.UnitUIMgr:GetUINode(self._screen, "btn")
    self._root = wolf.UnitUIMgr:GetUINode(self._layout, "root")
    self._matte = wolf.UnitUIMgr:GetUINode(self._layout, "matte")
    self._matte.btn = wolf.UnitUIMgr:GetUINode(self._matte, "matte_color_bg/btn")

    self.dialogNode = wolf.UnitUIMgr:GetUINode(self._root, "ui_dialog")
    UIHelper.SetUISize(self.dialogNode, nil, size.h)

    local p = size.y / (wolf.SystemData:GetDefaultScreenH() - size.y - size.h)
    self.dialogNode:SetWorldPos(cc.p(0, (wolf.SystemData:GetScreenH() - size.h * wolf.SystemData:GetScaleMin()) / (1 + p) * p))

    self.pnlHead = wolf.UnitUIMgr:GetUINode(self.dialogNode, "head")
    self.pnlHead:SetLocalPos(cc.p(self.pnlHead:GetLocalPos().x, size.h - self.pnlHead:GetSize().y))

    self.pnlHead.pnlTitle = wolf.UnitUIMgr:GetUINode(self.pnlHead, "title")
    self.pnlHead.pnlTitle.lblTitle = wolf.UnitUIMgr:GetUINode(self.pnlHead.pnlTitle, "text")
    self.pnlHead.pnlTitle.imgTitleBG = wolf.UnitUIMgr:GetUINode(self.pnlHead.pnlTitle, "img_title_bg_2")
    self.pnlHead.btnClose = wolf.UnitUIMgr:GetUINode(self.pnlHead, "close")

    self.pnlFoot = wolf.UnitUIMgr:GetUINode(self.dialogNode, "foot")
    self.pnlFoot.imgIcon = wolf.UnitUIMgr:GetUINode(self.pnlFoot, "icon")
    self.pnlFoot.lblFoot = wolf.UnitUIMgr:GetUINode(self.pnlFoot, "text")
end

function UIDialog:Start(contentNode, showClose--[[true]], showMatte--[[true]], closeCallback--[[nil]],
    closeOnMatteTouched--[[true]], closeOnScreenTouched--[[false]], bgNode--[[nil]], anim--[[true]])
    assert(contentNode, "UIDialog: content node error")

    if nil == showClose then showClose = true end
    if nil == showMatte then showMatte = true end
    if nil == closeOnMatteTouched then closeOnMatteTouched = true end
    if nil == closeOnScreenTouched then closeOnScreenTouched = false end
    if nil == anim then anim = true end
    
    self.dialogNode:Show()

    self.contentNode = contentNode
    self.contentParent = self.contentNode:GetParent()
    self.contentWorldPos = self.contentNode:GetWorldPos()
    self.contentNode:Show()
    
    if bgNode then
        self.bgNode = bgNode
        self.bgParent = self.bgNode:GetParent()
        self.bgWorldPos = self.bgNode:GetWorldPos()
        self.bgNode:Show()
    end

    if self.bgNode then
        self._root:AddChild(self.bgNode)
        self.bgNode:SetWorldPos(self.bgWorldPos)
        self.bgNode:SetLocalDeltaPos(cc.pSub(self.dialogNode:GetLocalPos(), cc.pMul(self.dialogNode:GetSize(), -0.5)))
    end

    self._root:AddChild(self.dialogNode)

    self._root:AddChild(self.contentNode)
    self.contentNode:SetWorldPos(self.contentWorldPos)
    self.contentNode:SetLocalDeltaPos(cc.pSub(self.dialogNode:GetLocalPos(), cc.pMul(self.dialogNode:GetSize(), -0.5)))

    if closeCallback and "function" == type(closeCallback) then
        self.closeCallback = closeCallback
    end

    local function Close()
        PageMgr.CloseView()
    end

    if showClose then
        self.pnlHead.btnClose:Show()
    else
        self.pnlHead.btnClose:Hide()
    end

    self._matte:Hide()
    if showMatte then
        self._matte:PlayShow()
    end

    if closeOnScreenTouched then
        self._screen:Show()
        if "" == self.pnlFoot.lblFoot:GetTextStr() then
            self.pnlFoot.lblFoot:SetTextStr("dialog_touch_screen_continue")
        end
    else
        self._screen:Hide()
    end

    local function OnShowed()
        if showClose then
            self.pnlHead.btnClose:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)
        end
        if showMatte and closeOnMatteTouched then
            self._matte.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)
        end
        if closeOnScreenTouched then
            self._screen.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)
        end

        self:OnOverShowed()
    end

    if anim then
        self._root:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowed)
        self._root:PlayShow()
    else
        self._root:Show()
        OnShowed()
    end
end

function UIDialog:Over(anim--[[true]])
    if nil == anim then anim = true end

    self.pnlHead.btnClose:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    self._matte.btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    self._screen.btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)

    self._screen:Show()

    local function OnHided()
        self._screen:Hide()

        self.contentNode:Hide()
        self.contentParent:AddChild(self.contentNode)
        self.contentNode:SetWorldPos(self.contentWorldPos)

        if self.bgNode then
            self.bgNode:Hide()
            self.bgParent:AddChild(self.bgNode)
            self.bgNode:SetWorldPos(self.bgWorldPos)
        end

        self:OnOverHided()

        wolf.UnitUIMgr:GetInstance():RemoveUIMult(self._layout)
    end
    
    if anim then
        self._root:AddEventLua(Evt.Evt_Core_UI_Hide_Over, OnHided)
        self._root:PlayHide()

        if self._matte:IsVisible() then
            self._matte:PlayHide()
        end
    
    else
        self._root:Hide()
        OnHided()
    end

    if self.closeCallback then
        self.closeCallback()
    end
end

function UIDialog:OnOverShowed()
end

function UIDialog:OnOverHided()
end

---------------------------------------------------------

function UIDialog:SetTitleShow(show)
    if show then
        self.pnlHead.pnlTitle:Show()
    else
        self.pnlHead.pnlTitle:Hide()
    end
end

function UIDialog:SetFootShow(show)
    if show then
        self.pnlFoot:Show()
    else
        self.pnlFoot:Hide()
    end
end

function UIDialog:SetTitle(title)
    if not title or "" == title then
        self:SetTitleShow(false)
    else
        self:SetTitleShow(true)

        self.pnlHead.pnlTitle.lblTitle:SetTextStr(title)
        UIHelper.SetUISize(self.pnlHead.pnlTitle.imgTitleBG, self.pnlHead.pnlTitle.lblTitle:GetContentSize().x + 100)
        self.pnlHead.pnlTitle.imgTitleBG:SetLocalPos(cc.p((self.pnlHead.pnlTitle:GetRect().w - self.pnlHead.pnlTitle.imgTitleBG:GetRect().w) / 2, self.pnlHead.pnlTitle.imgTitleBG:GetLocalPos().y))
    end
end

function UIDialog:SetFootIcon(frameName)
    if not frameName or "" == frameName then
        self.pnlFoot.imgIcon:Hide()
    else
        self:SetFootShow(true)

        self.pnlFoot.imgIcon:Show()
        self.pnlFoot.imgIcon:SetImageInfo(frameName)
    end
end

function UIDialog:SetFootText(foot)
    if "" == foot and self._screen:isVisible() then
        self.pnlFoot.lblFoot:SetTextStr("dialog_touch_screen_to_continue")
    else
        self.pnlFoot.lblFoot:SetTextStr(foot)
    end
end

return UIDialog
