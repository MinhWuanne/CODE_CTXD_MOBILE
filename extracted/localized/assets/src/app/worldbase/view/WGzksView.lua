WGzksView = class("WGzksView")

function WGzksView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_city_gzks", true)
    self.rtview:NotReleaseByParent()
    self.lbtime = wolf.UnitUIMgr:GetUINode(self.rtview, "lbtime")
    self.btnTip = wolf.UnitUIMgr:GetUINode(self.rtview, "btntip")

    self.btnTip:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
         PageMgr.OpenView("src.app.common.view.UIDialogBox",Common.Pack("message_box_title",Common.DialogBox_Str2("world_hint_gjrwks"),nil,nil,nil,nil,nil,false))
    end)
end

function WGzksView:SetTime(time)
    if self.rtview then
        self.lbtime:SetTextStr(time)
    end
end

function WGzksView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WGzksView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WGzksView:SetParent()
    if self.rtview then
        self.rtview:Show()
        self.rtview:SetRenderLayer(1)
        WViewMgr.GZNd:AddChild(self.rtview)
    end
end

function WGzksView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
