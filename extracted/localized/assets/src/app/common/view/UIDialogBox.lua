local UIDialogBox = class("UIDialogBox", require("src.app.common.view.UIDialogNew"))

function UIDialogBox:ctor()
    self.super.ctor(self, DialogType.tishi)
end

-- title_text  (标题，普通文本)
-- read_text_1 (文字内容_1，富文本)
-- read_text_2 (文字内容_2，同上，不填则表示单行文字)
-- text_1      (按钮文字_1，不填默认san_slg_common_ok)
-- func_1      (按钮回调_1)
-- text_2      (按钮文字_2，不填默认san_slg_common_cancel)
-- func_2      (按钮回调_2)
-- show_close  (是否显示关闭按钮，默认显示)
-- select_func  (选择回调)
-- select_tip  (选择提示)
function UIDialogBox:Start(title_text, read_text_1, read_text_2, text_1, func_1, text_2, func_2, show_close,select_func,select_tip)
    if nil == show_close then show_close = true end
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/ui_dialog_box.layout")
    --
    self.root   = nil
    self.root_1 = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root_1")
    self.root_2 = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root_2")
    --
    if read_text_2 and "string" == type(read_text_2) then
        self.root_1:Hide()
        self.root_2:Show()
        self.root = self.root_2
        --
        local rich_text_1 = wolf.UnitUIMgr:GetUINode(self.root, "rich_text_1")
        rich_text_1:SetTextStr(read_text_1)
        local rich_text_2 = wolf.UnitUIMgr:GetUINode(self.root, "rich_text_2")
        rich_text_2:SetTextStr(read_text_2)
    else
        self.root_1:Show()
        self.root_2:Hide()
        self.root = self.root_1
        --
        local rich_text = wolf.UnitUIMgr:GetUINode(self.root, "rich_text")
        rich_text:SetTextStr(read_text_1)
    end
    --
    local ok = function()
        if func_1 and "function" == type(func_1) then
            PageMgr.CloseView()
            if DialogBox.BTN_NOT_CLOSE == func_1() then

            else
                
            end
        else
            PageMgr.CloseView()
        end
    end
--    if not func_1 or "function" ~= type(func_1) then
--        ok = nil
--    end
    --
    local cancel = function()
        if func_2 and "function" == type(func_2) then
            if DialogBox.BTN_NOT_CLOSE == func_2() then
            else
                PageMgr.CloseView()
            end
        else
            PageMgr.CloseView()
        end
    end
    if not func_2 or "function" ~= type(func_2) then
        cancel = nil
    end
    --
    self.super.Start(self, self.root, title_text, show_close, true, false)
    print("self.super.Start")
    self.super.SetBtn(self, text_1, ok, text_2, cancel)
    print("self.super.SetBtn")

    if select_func then
        local panel_select_tip = wolf.UnitUIMgr:GetUINode(self.root, "panel_select_tip")
        local btn_select_box = wolf.UnitUIMgr:GetUINode(panel_select_tip, "btn_select_box")
        local img_select = wolf.UnitUIMgr:GetUINode(btn_select_box, "img_select")
        local _select = false
        btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            _select = not _select
            if _select then
                img_select:Show()
            else
                img_select:Hide()
            end
            select_func(_select)
        end)
        panel_select_tip:Show()
        local rich = wolf.UnitUIMgr:GetUINode(panel_select_tip, "rich")
        rich:SetTextStr(select_tip)
    end
end

function UIDialogBox:Over()
    self.super.Over(self)
end

function UIDialogBox:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
end

function UIDialogBox:ShowOver()
    -- 祭坛引导判断
    if     GuideMgr.curpid == GuideRes.JsClick 
        or GuideMgr.curpid == GuideRes.JsComfirm
        or GuideMgr.curpid == GuideRes.ZzClick 
        or GuideMgr.curpid == GuideRes.ZzComfirm then
        GuideMgr.CheckShow()
    end
end

function UIDialogBox:AddCompents( compent,pos )

    if not compent then
            return
    end

    self.root:AddChild(compent)
    pos = pos or cc.p(0,0)
    compent:SetLocalPos(pos)
end

return UIDialogBox
