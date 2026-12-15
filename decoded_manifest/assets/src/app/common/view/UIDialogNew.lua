local UIDialogNew = class("UIDialogNew")

-- dialog_type (弹出窗类型，common.lua DialogType)
function UIDialogNew:ctor(dialog_type, not_screen_close)
    -- 根节点
    self._layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/ui_dialog_new.layout")
    
    -- 关闭按钮
    self._close     = wolf.UnitUIMgr:GetUINode(self._layout, "close")
    self._close_btn = wolf.UnitUIMgr:GetUINode(self._close,  "btn")

    -- 全屏关闭&全屏遮罩
    self._screen       = wolf.UnitUIMgr:GetUINode(self._layout, "screen")
    self._screen_btn   = wolf.UnitUIMgr:GetUINode(self._screen, "btn")
    self._screen_matte = wolf.UnitUIMgr:GetUINode(self._screen, "matte")

    -- dialog部分
    self._root = wolf.UnitUIMgr:GetUINode(self._layout, "root/root")

    self._dialog_f = {}
    self._dialog_m = {}
    self._dialog_b = {}
    for i=1,3 do
        self._dialog_f[i] = wolf.UnitUIMgr:GetUINode(self._root, "front/dialog_" .. i)
        self._dialog_m[i] = wolf.UnitUIMgr:GetUINode(self._root, "middle/dialog_" .. i)
        self._dialog_b[i] = wolf.UnitUIMgr:GetUINode(self._root, "back/dialog_" .. i)
        self._dialog_f[i]:Hide()
        self._dialog_m[i]:Hide()
        self._dialog_b[i]:Hide()
    end

    self._dialog        = wolf.UnitUIMgr:GetUINode(self._root,   "dialog")
    self._dialog:Hide()
    self._dialog_btn    = wolf.UnitUIMgr:GetUINode(self._dialog, "btn")
    self._dialog_bg = {}
    for i=1,3 do
        self._dialog_bg[i] = wolf.UnitUIMgr:GetUINode(self._dialog, "dialog_" .. i)
        self._dialog_bg[i]:Hide()
        wolf.UnitUIMgr:GetUINode(self._dialog_bg[i], "bg_btn"):Hide()
        wolf.UnitUIMgr:GetUINode(self._dialog_bg[i], "bg"):Hide()
    end
    
    --
    self.use_btn = false
    self.dialog_type = dialog_type

    -- 是否播放动画
    self.playdialog = true

    --
    self.func_close  = nil
    self.func_screen = nil

    --
    self.size_user   = 320
    self.size_btn_bg = 79

    --
    self.root_user        = nil
    self.root_user_parent = nil

    self.node_order        = nil
    self.node_order_parent = nil

    --设置不能屏幕关闭
    self.not_screen_close = not_screen_close
end

-- ui_node      (要处理的节点，不能是layout类型，其尺寸决定了弹出框尺寸)
-- title        (标题，字符串)
-- close        (是否显示关闭按钮)
-- matte        (是否显示遮罩)
-- screen_close (是否使用全屏点击关闭)
-- closeFunc    (点击关闭按钮时的回调)
-- screenFunc   (点击全屏时的回调)
function UIDialogNew:Start(ui_node, title, close, matte, screen_close, closeFunc, screenFunc)
    assert(ui_node, "UIDialogNew: ui_node error")
    --
    if nil == close then close = true end
    if nil == matte then matte = true end
    --
    local ui_title = self:SetTitle(title)
    --
    self.func_close = nil
    if close then
        self._close_btn:Show()
        --
        if closeFunc and "function" == type(closeFunc) then
            self.func_close = closeFunc
        end
        --
        local function Close()
            PageMgr.CloseView()
        end
        self._close_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)
    else
        self._close_btn:Hide()
    end

    if matte then
        self._screen_matte:Show()
    else
        self._screen_matte:Hide()
    end
    
    self.func_screen = nil

    local down = wolf.UnitUIMgr:GetUINode(self._root, "down")

    --设置非特殊类弹窗点击空白处关闭界面
    if self.dialog_type ~= DialogType.black and not self.not_screen_close then
        screen_close = true
    end

    if screen_close then
        if screenFunc and "function" == type(screenFunc) then
            self.func_screen = screenFunc
        end
        --
        local function Close()
            PageMgr.CloseView()
        end
        self._screen_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)
        down:Show()
    else
        local function Touch()
            if screenFunc and "function" == screenFunc then
                screenFunc()
            end
        end
        self._screen_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Touch)
        down:Hide()
    end
    --
    self.root_user = ui_node
    self.root_user:Hide()
    self.root_user_parent = self.root_user:GetParent()

    self._dialog:AddChild(self.root_user)
    self.root_user:SetLocalPos(cc.p(0, 0))

    self.size_user = self.root_user:GetSize().y
    --
    self._dialog_btn:Hide()
    self._dialog_bg[self.dialog_type]:Show()
    local dialogBg = wolf.UnitUIMgr:GetUINode(self._dialog_bg[self.dialog_type], "bg")
    if dialogBg then dialogBg:Show() end
    --
    self._close: Hide()
    self._screen:Show()
    --
    self._screen_btn:Hide()
    --
    if DialogType.huode == self.dialog_type and self.playdialog then
        self.root_user:Hide()
        --
        self._dialog:Hide()
        self._dialog_f[self.dialog_type]:Show()
        self._dialog_m[self.dialog_type]:Hide()
        self._dialog_b[self.dialog_type]:Hide()
        --
        local function ScreenShake()
            if not self._dialog_b or not self._dialog_b[self.dialog_type] then return end
            Common.ScreenShake(0.05, 20)
            DoAction.RunAction(self._dialog_b[self.dialog_type], DoActionConfig.UIDialogNew_effect)
        end
        local function TitleOver()
            if not self.root_user or not self._dialog or not self._dialog_m or not self._dialog_m[self.dialog_type] then return end
            local function ActionOver()
                if not self.root_user then return end
                self.root_user:Show()
                --
                if self.func_action then
                    self.func_action()
                else
                    self:DoAfterAction()
                end
            end
            DoAction.RunAction(self._dialog, DoActionConfig.UIDialogNew_dialog)
            DoAction.RunAction(self._dialog_m[self.dialog_type], DoActionConfig.UIDialogNew_dialog, {}, {ActionOver})
        end
        DoAction.RunAction(ui_title, DoActionConfig.UIDialogNew_title, {}, {ScreenShake, TitleOver})
    else
        self.root_user:Show()
        --
        self._dialog:Show()
        self._dialog_f[self.dialog_type]:Show()
        self._dialog_m[self.dialog_type]:Show()
        self._dialog_b[self.dialog_type]:Show()
        --
        local function ShowOver()
            if close then
                self._close:Show()
            end
            --
            self._screen_btn:Show()
            --
            self:ShowOver()
        end
        self._root:AddEventLua(Evt.Evt_Core_UI_Show_Over, ShowOver)
        self._root:Hide()
        self._root:PlayShow()
    end
    --
    self:Format()
end

function UIDialogNew:Over()
    print("UIDialogNew:Over")
    -----
    self._close_btn: RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    self._screen_btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    --
    self._close: Hide()
    self._screen:Hide()
    -----
    if self.func_close then
        print("UIDialogNew:Over self.func_close s")
        self.func_close()
        print("UIDialogNew:Over self.func_close e")
    end
    --
    if self.func_screen then
        print("UIDialogNew:Over self.func_screen s")
        self.func_screen()
        print("UIDialogNew:Over self.func_screen e")
    end
    -----
    local function HideOver()
        print("UIDialogNew:Over HideOver")
        --
        self:ReturnUserNode()
        --
        self:OnHideOver()
        --
        wolf.UnitUIMgr:GetInstance():RemoveUIMult(self._layout)
    end
    --
    self:ReturnUserNode()
    self._root:AddEventLua(Evt.Evt_Core_UI_Hide_Over, HideOver)
    print("UIDialogNew:Over self._root:PlayHide s")
    self._root:PlayHide()
    print("UIDialogNew:Over self._root:PlayHide e")
end

function UIDialogNew:OnHideOver()
    print("UIDialogNew:OnHideOver")
end

-- 提前交还user_node
function UIDialogNew:ReturnUserNode()
    if self.root_user then
        self.root_user:Hide()
        self.root_user_parent:AddChild(self.root_user)
        --
        self.root_user = nil
        self.root_user_parent = nil
    end
    if self.node_order then
        self.node_order_parent:AddChild(self.node_order)
        --
        self.node_order = nil
        self.node_order_parent = nil
    end
end

function UIDialogNew:SetTitle(title)
    local ui_title = wolf.UnitUIMgr:GetUINode(self._dialog_f[self.dialog_type], "up/title")
    if ui_title then
        if not title or "string" ~= type(title) or "" == title then
            ui_title:Hide()
        else
            ui_title:Show()
            ui_title:SetTextStr(title)
        end
    end
    return ui_title
end

-- text_1 (按钮文字_1，不填默认san_slg_common_ok)
-- func_1 (按钮回调_1，必须填)
-- text_2 (按钮文字_2，不填默认san_slg_common_cancel)
-- func_2 (按钮回调_2，填了为两个按钮，不填为1个按钮，没有按钮则不要调该函数)
function UIDialogNew:SetBtn(text_1, func_1, text_2, func_2)
    if not func_1 and not func_2 then return end
    --
    print("UIDialogNew:SetBtn")
    self.use_btn = true
    --
    if DialogType.huode == self.dialog_type and self.playdialog then
        self._dialog_btn:Hide()
    else
        self._dialog_btn:Show()
    end
    wolf.UnitUIMgr:GetUINode(self._dialog_bg[self.dialog_type], "bg_btn"):Show()
    --
    text_1 = text_1 or "san_slg_common_ok"
    text_2 = text_2 or "san_slg_common_cancel"
    --
    local ui_btn_1 = wolf.UnitUIMgr:GetUINode(self._dialog_btn, "btn_1")
    local ui_btn_2 = wolf.UnitUIMgr:GetUINode(self._dialog_btn, "btn_2")
    --
    if func_1 and not func_2 then
        ui_btn_1:Show()
        ui_btn_2:Hide()
        UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(ui_btn_1, "ui_btn_yellow"), text_1, func_1)
    else
        ui_btn_1:Hide()
        ui_btn_2:Show()
        UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(ui_btn_2, "ui_btn_yellow"), text_1, func_1)
        UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(ui_btn_2, "ui_btn_red"),    text_2, func_2)
    end
    --
    self:Format()
end

-- func_immediate (立即显示)
-- func_action    (动画显示)
function UIDialogNew:SetActionStep(func_immediate, func_action)
    self.func_immediate = func_immediate
    self.func_action    = func_action
end

function UIDialogNew:DoAfterAction()
    if self.use_btn then
        local function BtnOver()
            self._close:Show()
            self._screen_btn:Show()
            --
            self:ShowOver()
        end
        -- GuideMgr.ShowCover()
        DoAction.RunAction(self._dialog_btn, DoActionConfig.UIDialogNew_btn, {}, {BtnOver})
    else
        self._close:Show()
        self._screen_btn:Show()
        --
        self:ShowOver()
    end
end

-- 出现动画全部结束后
function UIDialogNew:ShowOver()
    --
end

function UIDialogNew:Format()
    if not self.root_user   then return end
    --
    local user_size = self.size_user
    local btn_size  = 0
    --
    if wolf.UnitUIMgr:GetUINode(self._dialog_bg[self.dialog_type], "bg_btn"):IsVisible() then
        btn_size = self.size_btn_bg
    else
        btn_size = 0
    end
    --
    local dialog_bg = wolf.UnitUIMgr:GetUINode(self._dialog_bg[self.dialog_type], "bg")
    --
    UIHelper.SetUISize(self._dialog, 1334, user_size+btn_size+20)
    UIHelper.SetUISize(dialog_bg, dialog_bg:GetSize().x, user_size+btn_size)
    UIHelper.SetUISize(self._dialog_m[self.dialog_type], 1334, user_size+btn_size+20)
    --
    if DialogType.tishi == self.dialog_type then
        local dialog_bg_left  = wolf.UnitUIMgr:GetUINode(self._dialog_bg[self.dialog_type], "left")
        local dialog_bg_right = wolf.UnitUIMgr:GetUINode(self._dialog_bg[self.dialog_type], "right")
        UIHelper.SetUISize(dialog_bg_left,  dialog_bg_left :GetSize().x, user_size+btn_size+138)
        UIHelper.SetUISize(dialog_bg_right, dialog_bg_right:GetSize().x, user_size+btn_size+138)
    end
    --
    if DialogType.huode == self.dialog_type and self.playdialog then
        self._dialog:Hide()
        self._dialog_m[self.dialog_type]:Hide()
    end
    --
    self.root_user:SetLocalPos(cc.p(0, btn_size))
    --
    local ui_up = nil
    ui_up = wolf.UnitUIMgr:GetUINode(self._dialog_f[self.dialog_type], "up")
    if ui_up then 
        ui_up:SetLocalPos(cc.p(0, user_size+btn_size))
    end
    ui_up = wolf.UnitUIMgr:GetUINode(self._dialog_m[self.dialog_type], "up")
    if ui_up then 
        ui_up:SetLocalPos(cc.p(0, user_size+btn_size))
    end
    ui_up = wolf.UnitUIMgr:GetUINode(self._dialog_b[self.dialog_type], "up")
    if ui_up then 
        ui_up:SetLocalPos(cc.p(0, user_size+btn_size))
    end
    --
    local size = 750-user_size-btn_size
    if size <= 100 then
        size = 0
    else
        size = size-100
    end
    self._dialog:SetLocalPos(cc.p(0, math.floor(size/2)))
    self._dialog_f[self.dialog_type]:SetLocalPos(cc.p(0, math.floor(size/2)))
    self._dialog_m[self.dialog_type]:SetLocalPos(cc.p(0, math.floor(size/2)))
    self._dialog_b[self.dialog_type]:SetLocalPos(cc.p(0, math.floor(size/2)))
end

function UIDialogNew:ResetNodeOrder(node, idx)
    self.node_order = node
    self.node_order_parent = self.node_order:GetParent()
    local _tChild = {}
    for i = 0, self._root:GetChildNum()-1 do
        table.insert(_tChild, self._root:GetChildAt(i))
    end
    for k, child in ipairs(_tChild) do
        self._root:AddChild(child)
        if k == idx then
            local wPos = node:GetWorldPos()
            self._root:AddChild(node)
            node:SetWorldPos(wPos)
        end
    end
end

function UIDialogNew:SetPlayShow(state)
    self.playdialog = state
end

function UIDialogNew:SetCloseBtnVisible(visible)
    self._close_btn:SetVisible(visible)
end

function UIDialogNew:SetScreenBtnVisible(visible)
    self._screen_btn:SetVisible(visible)
end

function UIDialogNew:SetDownTipsVisible(visible)
    wolf.UnitUIMgr:GetUINode(self._root, "down"):SetVisible(visible)
end

function UIDialogNew:SharkDialog()
    self._root:PlayUser(UIAct.user_0)
end

function UIDialogNew:GetConfirmBtn()
    local ui_btn_1 = wolf.UnitUIMgr:GetUINode(self._dialog_btn, "btn_1")
    if ui_btn_1 and ui_btn_1:IsVisible() then
        return wolf.UnitUIMgr:GetUINode(ui_btn_1, "ui_btn_yellow")
    end
    --
    local ui_btn_2 = wolf.UnitUIMgr:GetUINode(self._dialog_btn, "btn_2")
    if ui_btn_2 and ui_btn_2:IsVisible() then
        return wolf.UnitUIMgr:GetUINode(ui_btn_2, "ui_btn_yellow")
    end
    --
    if self._close_btn:IsVisible() then
        return self._close_btn
    end
    --
    return self._screen_btn
end

return UIDialogNew
