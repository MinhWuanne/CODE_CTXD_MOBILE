local WXSLView = class("WXSLView", require "src.app.common.view.UIDialogNew")

function WXSLView:ctor() 
    self.super.ctor(self, DialogType.tishi)
end

function WXSLView:Start(data,state,cb)
    self.rtview   = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_catch_detail.layout", true)
    self.ltdetail = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview")
    wolf.UnitUIMgr:GetUINode(self.ltdetail, "lbname"):SetTextStr(data.name)
    wolf.UnitUIMgr:GetUINode(self.ltdetail, "lbdesc"):SetTextStr(data.desc)
    wolf.UnitUIMgr:GetUINode(self.ltdetail, "ivcatch"):SetVisible(state == WTag.XSL_OVER)

    local hpic = wolf.UnitUIMgr:GetUINode(self.ltdetail, "ivpic")
    local path = state == WTag.XSL_DO and data.pic or data.hero_pic
    hpic:SetImageFileInfo("Data/Art/Frame/pic/hero/" .. path .. ".plist")
    hpic:SetImageInfo(path)
    hpic:SetAnchorPoint(cc.p(0.5,0.5))

    wolf.UnitUIMgr:GetUINode(self.ltdetail, "thbtn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        self.ltdetail:Hide()
        PageMgr.CloseView()
        if cb then cb() end
    end)
end

function WXSLView:Over()
    if self.rtview then
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.rtview)
        self.rtview = nil
    end
    self.super.Over(self)
end

return WXSLView