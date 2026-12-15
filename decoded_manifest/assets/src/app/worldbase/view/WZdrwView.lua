WZdrwView = class("WZdrwView")

function WZdrwView:ctor() 
    self.node  = display.newNode()
    self.node:NotReleaseByParent()
    self.scale  = cc.p(0.6,0.6)

    --1.图标
    self.ivIcon = display.newFrame()
    self.ivIcon:SetFileInfo("Data/Art/UI_new/icon_item.plist") 
    self.ivIcon:SetAnchorPoint(cc.p(0.5, 0.5))
    self.ivIcon:SetLocalScale(self.scale)
    self.ivIcon:SetLocalPos(cc.p(0,110))
    self.ivIcon:SetRenderLayer(2)
    self.ivIcon:SetFrame("juedou")
    self.node:AddChild(self.ivIcon)

    --2.事件背景
    self.ivbg = display.newScale9()
    self.ivbg:SetFileInfo("Data/Art/UI_new/ui_city.plist")
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetLocalPos(cc.p(0,165))
    self.ivbg:SetRenderLayer(6)
    self.node:AddChild(self.ivbg)

    --3.倒计时
    self.lbtime = display.newText()
    local attr = self.lbtime:GetTextData()
    attr:SetFontTemplate("new_red") 
    attr:SetRectW(self.ivbg:GetRect().w)
    attr:SetRectH(self.ivbg:GetRect().h)
    attr:SetFontSize(20)
    attr:SetHorAligment(1)
    self.lbtime:SetText(attr)
    self.lbtime:SetAnchorPoint(cc.p(0, 1))
    self.lbtime:SetLocalPos(cc.p(0,165))
    self.lbtime:SetRenderLayer(7)
    self.node:AddChild(self.lbtime)
end

--更新时间
function WZdrwView:UpdateTime(cdtime)
    local attr = self.lbtime:GetTextData()
    local time = "00:00:00"
    if cdtime > 0 then
        time = Utils.Time2HMS(cdtime/1000)
    end
    attr:SetText(time)
    self.lbtime:SetText(attr)
end

--更新时间
function WZdrwView:TouchAction(touchtype)
    if touchtype == TouchType.Touch_Push then
        self.node:SetLocalScale(cc.p(0.95,0.95))
        return
    end
    if touchtype == TouchType.Touch_Release then
        self.node:SetLocalScale(cc.p(1,1))
        return
    end
end

function WZdrwView:UpdatePos(pos)
    self.node:SetLocalPos(pos)
end

function WZdrwView:LeaveParent()
    self.node:LeaveParent()
end

function WZdrwView:SetParent()
    WViewMgr.ZdNd:AddChild(self.node)
end

function WZdrwView:Free()
    if self.node then
        self.node:LeaveParent()
        self.node:UnActive()
        self.node = nil
    end
end
