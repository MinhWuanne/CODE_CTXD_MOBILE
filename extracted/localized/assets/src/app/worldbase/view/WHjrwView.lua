WHjrwView = class("WHjrwView")

function WHjrwView:ctor() 
    self.node  = display.newNode()
    self.node:NotReleaseByParent()

    self.scale  = cc.p(0.58,0.58)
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
    self.ivQulity:SetFrame("icon_daoju_120_zhuose")
    self.ivQulity:SetLocalScale(cc.p(0.63,0.63))
    self.ivQulity:SetLocalPos(cc.p(0,110))
    self.ivQulity:SetRenderLayer(5)
    self.node:AddChild(self.ivQulity)

    --5.事件背景
    self.ivbg = display.newScale9()
    self.ivbg:SetFileInfo("Data/Art/UI_new/ui_city.plist")
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetLocalPos(cc.p(0,165))
    self.ivbg:SetRenderLayer(6)
    self.node:AddChild(self.ivbg)

    --6.倒计时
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
function WHjrwView:UpdateTime(refreshTime)
    local attr = self.lbtime:GetTextData()
    local time = "00:00:00"
    if refreshTime > 0 then
        time = Utils.Time2HMS(refreshTime/1000)
    end
    attr:SetText(time)
    self.lbtime:SetText(attr)
end

--更新时间
function WHjrwView:TouchAction(touchtype)
    if touchtype == TouchType.Touch_Push then
        self.node:SetLocalScale(cc.p(0.95,0.95))
        return
    end
    if touchtype == TouchType.Touch_Release then
        self.node:SetLocalScale(cc.p(1,1))
        return
    end
end

--更新事件图标
function WHjrwView:UpdateIcon(heropic,isgold)
    self.ivIcon:SetFileInfo("Data/Art/UI_new/pic_hero_120.plist")
    self.ivIcon:SetFrame(heropic)
    self.ivIcon:Show()

    if isgold == true then
        self.ivQulity:SetLocalColor(cc.c4b(240, 239, 70, 255))
    else
        self.ivQulity:SetLocalColor(cc.c4b(221, 21, 20, 255))
    end
end

--更新位置
function WHjrwView:UpdatePos(pos)
    self.node:SetLocalPos(pos)
end

--添加父亲
function WHjrwView:SetParent(parent)
    parent:AddChild(self.node)
end

--重置
function WHjrwView:LeaveParent()
    self.node:LeaveParent()
end

function WHjrwView:Free()
    if self.node then
        self.node:LeaveParent()
        self.node:UnActive()
        self.node = nil
    end
end

