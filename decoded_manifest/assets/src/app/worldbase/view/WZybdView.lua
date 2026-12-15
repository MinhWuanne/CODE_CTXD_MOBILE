WZybdView = class("WZybdView")

function WZybdView:ctor() 
    local cityplist = "Data/Art/UI_new/world/world_city.plist"
    self.node  = display.newNode()
    self.node:NotReleaseByParent()

    self.ivbg = display.newScale9()
    self.ivbg:SetFileInfo(cityplist)
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetContentSize(cc.p(110,24))
    self.ivbg:SetRenderLayer(1)
    self.node:AddChild(self.ivbg)

    self.lbname = display.newText()
    local attr = self.lbname:GetTextData()
    attr:SetFontTemplate("new_common")
    attr:SetRectW(self.ivbg:GetRect().w)
    attr:SetRectH(self.ivbg:GetRect().h)
    attr:SetText(Utils.GetString("world_city_zybd"))
    attr:SetHorAligment(1)
    attr:SetFontSize(20)
    self.lbname:SetText(attr)
    self.lbname:SetRenderLayer(2)
    self.node:AddChild(self.lbname)
end

function WZybdView:UpdatePos(pos)
    if self.node then
        self.node:SetLocalPos(pos)
    end
end

function WZybdView:LeaveParent()
    if self.node then
        self.node:Hide()
        self.node:LeaveParent()
    end
end

function WZybdView:SetParent(parent)
    if self.node then
        self.node:Show()
        parent:AddChild(self.node)
    end
end

function WZybdView:Free()
    if self.node then
        self.node:LeaveParent()
        self.node:UnActive()
        self.node = nil
    end
end
