WYsbdView = class("WYsbdView")

function WYsbdView:ctor() 
    self.node  = display.newNode()
    self.node:NotReleaseByParent()

    self.scale  = cc.p(0.6,0.6)
    --1.事件背景
    self.ivIconBg = display.newFrame()
    self.ivIconBg:SetFileInfo("Data/Art/UI_new/func_item.plist")
    self.ivIconBg:SetFrame("icon_daoju_120_bg")
    self.ivIconBg:SetLocalScale(self.scale)
    self.ivIconBg:SetLocalPos(cc.p(0,110))
    self.ivIconBg:SetRenderLayer(1)
    self.node:AddChild(self.ivIconBg)

    --2.图标
    self.ivIcon = display.newFrame()
    self.ivIcon:SetFileInfo("Data/Art/UI_new/icon_item.plist") 
    self.ivIcon:SetAnchorPoint(cc.p(0.5, 0.5))
    self.ivIcon:SetLocalScale(self.scale)
    self.ivIcon:SetLocalPos(cc.p(0,110))
    self.ivIcon:SetRenderLayer(2)
    self.node:AddChild(self.ivIcon)

    --4.事件品质
    self.ivQulity = display.newFrame()
    self.ivQulity:SetFileInfo("Data/Art/UI_new/func_item.plist")
    self.ivQulity:SetFrame("icon_daoju_120_white")
    self.ivQulity:SetLocalScale(self.scale)
    self.ivQulity:SetLocalPos(cc.p(0,110))
    self.ivQulity:SetRenderLayer(5)
    self.node:AddChild(self.ivQulity)

    --5.事件背景
    self.ivbg = display.newScale9()
    self.ivbg:SetFileInfo("Data/Art/UI_new/ui_city.plist")
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetLocalPos(cc.p(0,165))
    self.ivbg:SetContentSize(cc.p(128, 34))
    self.ivbg:SetRenderLayer(6)
    self.node:AddChild(self.ivbg)

    --6.名字
    self.name = display.newText()
    local attr = self.name:GetTextData()
    attr:SetFontTemplate("new_red") 
    attr:SetRectW(self.ivbg:GetRect().w)
    attr:SetRectH(self.ivbg:GetRect().h)
    attr:SetFontSize(20)
    attr:SetHorAligment(1)
    self.name:SetText(attr)
    self.name:SetAnchorPoint(cc.p(0, 1))
    self.name:SetLocalPos(cc.p(0,165))
    self.name:SetRenderLayer(7)
    self.node:AddChild(self.name)
end

function WYsbdView:TouchAction(touchtype)
    if touchtype == TouchType.Touch_Push then
        self.node:SetLocalScale(cc.p(0.95,0.95))
        return
    end
    if touchtype == TouchType.Touch_Release then
        self.node:SetLocalScale(cc.p(1,1))
        return
    end
end

function WYsbdView:UpdateIcon(data)
    self.ivIcon:SetFileInfo("Data/Art/UI_new/pic_hero_120.plist")
    self.ivIcon:SetFrame(data.armyPic)
    self.ivIcon:Show()
    self.name:SetTextStr(data.armyName)
end

function WYsbdView:UpdatePos(data)
    self.node:SetLocalPos(data.pos)
end

--添加父亲
function WYsbdView:SetParent()
    WViewMgr.EtNd:AddChild(self.node)
end

--重置
function WYsbdView:LeaveParent()
    self.node:LeaveParent()
end

function WYsbdView:Free()
    if self.ivIcon then
        self.ivIcon:LeaveParent()
        self.ivIcon:UnActive()
        self.ivIcon = nil
    end

    if self.node then
        self.node:LeaveParent()
        self.node:UnActive()
        self.node = nil
    end
end

function WYsbdView:SetVisible(visible)
     if self.node then
        self.node:SetVisible(visible)
    end
end

function WYsbdView:GetClickBtn()
    return self.btn
end

