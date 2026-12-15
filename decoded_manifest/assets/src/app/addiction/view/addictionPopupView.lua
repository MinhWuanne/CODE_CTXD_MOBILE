local addictionPopupView = class("addictionPopupView", require("src.app.common.view.UIDialogNew"))

function addictionPopupView:ctor(text)
    self.super.ctor(self, DialogType.tishi)

    self.ui_layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/addiction_tips.layout",true)
    self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_tips/root")

    local rich_text = wolf.UnitUIMgr:GetUINode(self.root, "text/rich_text")
    rich_text:SetTextStr(Utils.GenerateHtmlStr({text, "new_common", 26}))

    local button_1 = wolf.UnitUIMgr:GetUINode(self.root, "dialog/btn/ui_btn_yellow")
    UIbtn.MakeBtn(button_1, "addiction_know", function() self:_DoCancelView() end)
    local button_2 = wolf.UnitUIMgr:GetUINode(self.root, "dialog/btn/ui_btn_blue")
    UIbtn.MakeBtn(button_2, "addiction_edit", function() self:_DoShowAuth() end)
    self.force_exit = true
end

function addictionPopupView:Start()
    self.super.Start(self, self.root, "addiction_tips", true, true, false)

    self.root:Show()
end

function addictionPopupView:Over()
    self.root:Hide()

    self.super.Over(self)

    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/addiction_tips.layout")
    if self.force_exit then
        os.exit(0)
    end
end

function addictionPopupView:OnHideOver()
    -- do nothing.
end

function addictionPopupView:_DoShowAuth()
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        YmnSdkMgr.AuthRealNameCallBack = function (  )
            if not SdkMgr.hasAuth or  SdkMgr.isNonage then -- 未成年不关闭弹窗view，如果强制关闭的话就退出游戏
                MessageInfo.ShowMsgError("请去对应的认证界面认证身份证!")
                return 
            end
            SdkMgr.GetRoleInfoComplete()
            MessageInfo.ShowMsgError("同步成功")
            self.force_exit = false
            PageMgr.CloseView()
            return
        end
        YmnSdkMgr.CallYmnCallFunction("show_verify_realname", SdkMgr.cjson.encode({}))
        return
    end
    self.force_exit = false
    PageMgr.CloseView()
    --
    PageMgr.OpenView("src.app.addiction.view.addictionView", Common.Pack(true), Common.Pack(true), false)
end

function addictionPopupView:_DoCancelView()
    PageMgr.CloseView()
end

return addictionPopupView
