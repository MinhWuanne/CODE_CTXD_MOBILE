WEvtView = class("WEvtView")

function WEvtView:ctor() 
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

    --3.事件特效
    self.dbgold = display.newDragonBones()
    self.dbgold:SetFileInfo("Data/Art/DragonBones/world/ziyuan/ziyuan.xml")
    self.dbgold:SetResData("export/ziyuan/ziyuan")
    self.dbgold:SetLocalPos(cc.p(3,114))
    self.dbgold:SetRenderLayer(3)
    self.node:AddChild(self.dbgold)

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

    --7.msg背景
    self.ivmsgbg = display.newScale9()
    self.ivmsgbg:SetFileInfo("Data/Art/UI_new/ui_city.plist")
    self.ivmsgbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivmsgbg:SetContentSize(cc.p(120,30))
    self.ivmsgbg:SetLocalPos(cc.p(0,50))
    self.ivmsgbg:SetRenderLayer(8)
    self.node:AddChild(self.ivmsgbg)

    --8.击退入侵
    self.lbmsg = display.newText()
    local attr = self.lbmsg:GetTextData()
    attr:SetFontTemplate("new_common") 
    attr:SetRectW(self.ivbg:GetRect().w)
    attr:SetRectH(self.ivbg:GetRect().h)
    attr:SetFontSize(20)
    attr:SetHorAligment(1)
    attr:SetText(Utils.GetString("world_info_jtrq"))
    self.lbmsg:SetText(attr)
    self.lbmsg:SetAnchorPoint(cc.p(0, 1))
    self.lbmsg:SetLocalPos(cc.p(-50,68))
    self.lbmsg:SetRenderLayer(9)
    self.node:AddChild(self.lbmsg)

    --9事件描述
    self.lbtip = display.newText()
    local attr = self.lbtip:GetTextData()
    attr:SetFontTemplate("new_ts4") 
    attr:SetRectW(self.ivbg:GetRect().w)
    attr:SetRectH(self.ivbg:GetRect().h)
    attr:SetFontSize(20)
    attr:SetHorAligment(1)
    attr:SetText(Utils.GetString(""))
    self.lbtip:SetText(attr)
    self.lbtip:SetAnchorPoint(cc.p(0, 1))
    self.lbtip:SetLocalPos(cc.p(0,68))
    self.lbtip:SetRenderLayer(10)
    self.node:AddChild(self.lbtip)

end

--更新时间
function WEvtView:UpdateTime(data)
    local attr = self.lbtime:GetTextData()
    local time = "00:00:00"
    if data.cdtime > 0 then
        time = Utils.Time2HMS(data.cdtime/1000)
    end
    attr:SetText(time)
    self.lbtime:SetText(attr)
end

--更新时间
function WEvtView:TouchAction(touchtype)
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
function WEvtView:UpdateIcon(data)
    if data.type == WTag.XSRW_EVT or data.type == WTag.BFMS_EVT or data.type == WTag.SJBS_EVT then
        self.ivIcon:SetFileInfo("Data/Art/UI_new/pic_hero_120.plist")
    elseif data.type == WTag.SJRW_EVT then
        self.ivIcon:SetFileInfo(UIicon.GetFile(data.itemtype))
    else
        self.ivIcon:SetFileInfo("Data/Art/UI_new/icon_item.plist")
    end
    self.ivIcon:SetFrame(data.pic)
    self.ivIcon:SetLocalScale(self.scale)
    if WTag.CFT_PHA_EVT == data.type then
        self.ivIcon:SetFileInfo("Data/Art/UI_new/icon_item.plist")
        self.ivIcon:SetFrame("icon_shengji_wujiang")
    elseif WTag.CFT_TOK_EVT == data.type then
        self.ivIcon:SetFileInfo("Data/Art/UI_new/icon_item.plist")
        self.ivIcon:SetFrame("icon_junling_zhaobingling")
    elseif WTag.CFT_BUF_EVT == data.type then
        self.ivIcon:SetFileInfo("Data/Art/UI_new/icon_new_item.plist")
        self.ivIcon:SetFrame("icon_buff_evt")
        self.ivIcon:SetLocalScale(cc.p(0.3,0.3))
    end
    self.ivIcon:Show()
end

--更新事件描述
function WEvtView:UpdateTip(data)
    local attr = self.lbtip:GetTextData()
    local txt = ""
    local type = data.type or -1
    local intro = nil
    if WTag.CFT_PHA_EVT == data.type then
        intro = Utils.GetString("cross_nation_confrontation_evt_pha")
    elseif WTag.CFT_TOK_EVT == data.type then
        intro = Utils.GetString("cross_nation_confrontation_evt_tok")
    elseif WTag.CFT_BUF_EVT == data.type then
        intro = Utils.GetString("cross_nation_confrontation_evt_buf")
    end
    if intro then
        self:LoadRes()
        self.dbgold:Play()
        self.dbgold:Show()
        txt = intro
    end
    attr:SetText(txt)
    self.lbtip:SetText(attr)
end

--更新位置
function WEvtView:UpdatePos(data)
    local pos = data.pos
    self.node:SetLocalPos(data.pos)

    if data.pic == "diamond" or self:IsCFTEvent(data) or data.type == WTag.SJBS_EVT then
        self.dbgold:Play()
        self.dbgold:Show()
    else
        self.dbgold:Stop()
        self.dbgold:Hide()
    end
    if data.type == WTag.ZYZS_EVT or data.type == WTag.XSRW_EVT or data.type == WTag.SJRW_EVT or data.type == WTag.BFMS_EVT then
        self.lbtime:Show()
        self.ivbg:Show()
    else
        self.lbtime:Hide()
        self.ivbg:Hide()
    end

    self.ivmsgbg:SetVisible(data.type == WTag.SJRW_EVT)
    self.lbmsg:SetVisible(data.type == WTag.SJRW_EVT)

    if data.type == WTag.BFMS_EVT then
        local attr = self.lbtime:GetTextData()
        attr:SetText(string.format(Utils.GetString("world_bfms_6"),data.heroName))
        self.lbtime:SetText(attr)
    end
end

function WEvtView:IsCFTEvent( data )
    return WTag.CFT_PHA_EVT == data.type or
        WTag.CFT_TOK_EVT == data.type or
        WTag.CFT_BUF_EVT == data.type
end

--添加父亲
function WEvtView:SetParent()
    WViewMgr.EtNd:AddChild(self.node)
end

--重置
function WEvtView:LeaveParent()
    if self.dbgold then
        self.dbgold:Stop()
        self.dbgold:Hide()
    end
    if self.ivIcon then
        self.ivIcon:Hide()
    end
    self.node:LeaveParent()
end

function WEvtView:Free()
    if self.dbgold then
        self.dbgold:Stop()
        self.dbgold:Hide()
    end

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

function WEvtView:SetVisible(visible)
     if self.node then
        self.node:SetVisible(visible)
    end
end

function WEvtView:GetClickBtn()
    return self.btn
end

-- function WEvtView:SetGoldEffectsVisible( visible )
--     if visible then
--         self.dbgold:Play()
--         self.dbgold:Show()
--     else
--         self.dbgold:Stop()
--         self.dbgold:Hide()
--     end
-- end

function WEvtView:LoadRes()
    if self.dbgold then
        self.dbgold:SetFileInfo("Data/Art/DragonBones/world/ziyuan/ziyuan.xml")
        self.dbgold:SetResData("export/ziyuan/ziyuan")
    end
end

function WEvtView:FreeRes()
    if self.dbgold then
        self.dbgold:Stop()
        self.dbgold:SetResData("")
    end
end