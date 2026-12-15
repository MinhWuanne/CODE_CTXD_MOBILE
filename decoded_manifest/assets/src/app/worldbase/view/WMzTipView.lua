WMzTipView = class("WMzTipView")

function WMzTipView:ctor() 
    self.node  = display.newNode()
    self.node:NotReleaseByParent()

	--1.蛮族图标
    self.ivIcon = display.newFrame()
    self.ivIcon:SetFileInfo("Data/Art/UI_new/world/world_city.plist") 
    self.ivIcon:SetFrame("icon_qizhi_huang")
    self.ivIcon:SetLocalPos(cc.p(35,35))
    self.ivIcon:SetRenderLayer(1)
    self.node:AddChild(self.ivIcon)

    --2.时间背景
    self.ivbg = display.newScale9()
    self.ivbg:SetFileInfo("Data/Art/UI_new/ui_city.plist")
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetLocalPos(cc.p(35,120))
    self.ivbg:SetRenderLayer(2)
    self.node:AddChild(self.ivbg)

    --3.层名字
    self.lbtime = display.newText()
    local attr = self.lbtime:GetTextData()
    attr:SetFontTemplate("new_red")
    attr:SetRectW(self.ivbg:GetRect().w)
    attr:SetRectH(self.ivbg:GetRect().h)
    attr:SetFontSize(20)
    attr:SetHorAligment(1)
    self.lbtime:SetText(attr)
    self.lbtime:SetAnchorPoint(cc.p(0, 1))
    self.lbtime:SetLocalPos(cc.p(35,120))
    self.lbtime:SetRenderLayer(3)
    self.node:AddChild(self.lbtime)
end

--点击相应
function WMzTipView:TouchAction(touchtype)
    if touchtype == TouchType.Touch_Push then
        self.node:SetLocalScale(cc.p(0.95,0.95))
        return
    end
    if touchtype == TouchType.Touch_Release then
        self.node:SetLocalScale(cc.p(1,1))
        return
    end
end

--更新时间
function WMzTipView:UpdateData(mzdata)
    local attr = self.lbtime:GetTextData()
    if mzdata.cdtime <= 0 then
        attr:SetFontTemplate("new_talk")
        attr:SetRectW(200)
        attr:SetRectH(self.ivbg:GetRect().h)
        attr:SetText(Utils.GetString("world_task_mzrq_gjnjl1"))
    else
        attr:SetText(Utils.Time2HMS(mzdata.cdtime/1000))
    end
    self.lbtime:SetText(attr)
end

--更新时间
function WMzTipView:UpdatePos(mzdata)
    self.node:SetLocalPos(mzdata.pos)
end

--添加父亲
function WMzTipView:SetParent()
    WViewMgr.EtNd:AddChild(self.node)
end

function WMzTipView:GetClickBtn()
    if self.pnbtn then
        return wolf.UnitUIMgr:GetUINode(self.pnbtn, "btn")
    else
        return nil
    end
end

--重置
function WMzTipView:LeaveParent()
    if self.node then
        self.node:LeaveParent()
    end
end

function WMzTipView:Free()
    if self.node then
        self.node:LeaveParent()
        self.node:UnActive()
    end
    self.node = nil
end