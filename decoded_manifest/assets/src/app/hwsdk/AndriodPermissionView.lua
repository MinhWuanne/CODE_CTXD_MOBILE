local AndriodPermissionView = class("AndriodPermissionView", require("src.app.common.view.UIDialogNew"))

--游戏公告
function AndriodPermissionView:ctor()
    self.super.ctor(self, DialogType.tishi)
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/andriod_tip.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")

    --
    self.callback   = nil
end

function AndriodPermissionView:Start( callback)
    self.super.Start(self, self.root, "android_permission_tip", false, false, false, function() self:OkClick() end)

    self.callback = callback
    local function Close( ... )
        PageMgr.CloseView()
    end
    local function Request( )
        HwSdkMgr.RequestGooglePermissions(Close)
    end
    self:SetBtn("san_slg_common_ok",Request)
end

function AndriodPermissionView:Over()
    self.super.Over(self)
    self.root:Hide()
end

function AndriodPermissionView:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

return AndriodPermissionView