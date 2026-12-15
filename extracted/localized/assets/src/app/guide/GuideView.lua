local GuideView = class("GuideView")

function GuideView:ctor()
    self.mainui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/guide.layout",true)

    wolf.UnitUIMgr:GetInstance():ShowUI(self.mainui)
    wolf.UnitUIMgr:GetInstance():SetUILevel(self.mainui, 5)

    self.rootview = wolf.UnitUIMgr:GetUINode(self.mainui,"mainview/panel")
    self.rootview:Hide()

    self.SW = math.floor(wolf.SystemData:GetScreenW()/wolf.SystemData:GetScaleMin())
    self.SH = math.floor(wolf.SystemData:GetScreenH()/wolf.SystemData:GetScaleMin())

    self.matelist = {} 
    self.btnlist  = {}
    for i=1,4 do
        self.matelist[i] = wolf.UnitUIMgr:GetUINode(self.rootview, "cm" .. i)
        self.btnlist[i]  = wolf.UnitUIMgr:GetUINode(self.rootview, "btn" .. i)
    end

    self.pAnimate        = wolf.UnitUIMgr:GetUINode(self.rootview, "panel_animate")
    self.pAnimateFinger  = wolf.UnitUIMgr:GetUINode(self.rootview, "panel_animate/panel_finger")
    self.pAnimateQuan    = wolf.UnitUIMgr:GetUINode(self.rootview, "panel_animate/img_animate_quan")
    self.pTalkTips       = wolf.UnitUIMgr:GetUINode(self.rootview, "panel_tips")
    self.pDragFinger     = wolf.UnitUIMgr:GetUINode(self.rootview, "panel_drag_finger")
    self.pArrow          = wolf.UnitUIMgr:GetUINode(self.rootview, "panel_drag")
    self.pArmy           = wolf.UnitUIMgr:GetUINode(self.rootview, "panel_army")
    self.lbstate         = wolf.UnitUIMgr:GetUINode(self.rootview, "lbstate")
    self.tgbtn           = wolf.UnitUIMgr:GetUINode(self.rootview, "tgbtn")

    local armfile = "Data/Art/DragonBones/xinshouyindao/xinshouyindao.xml"
    self.pAnimateDaQuan = display.newDragonBones()
    self.pAnimateDaQuan:SetFileInfo(armfile)
    self.pAnimateDaQuan:SetDragonBones("quanquanda/quanquanda")
    self.pAnimate:AddChildAt(self.pAnimateDaQuan, 1)
    self.pAnimateDaQuan:Hide()
    self.pAnimateDaQuan:SetLocalScale(1.5)

    self.amt2worked = false
    self.pAnimateDaQuan:AddEventLua(Evt.Evt_Core_DB_COMPLETE, function()
        self.pAnimateDaQuan:Hide()
        self.amt2worked = false
    end)

    self.lbstate:SetTextStr("Close")
    if ConstantConfig.isDebug then
        self.lbstate:Show()
        self.tgbtn:Show()
    else
        self.lbstate:Hide()
        self.tgbtn:Hide()
    end

    self.tgbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        GuideMgr.funcctr = false
        GuideMgr.inGuide = false
        GuideMgr.CheckClose()
        GuideMgr.gwaiting.Hide(true)
    end)

    self.hasshow = false
end

function GuideView:Show(guide)
    -- 关闭世界拖动动画
    if guide.tid == 12010 then
        WDragMgr.CloseDrag(true)
    end
    --
    if guide.hide then
        for i=1,4 do
            self.matelist[i]:SetVisible(false)
            self.btnlist[i]:Hide()
        end
        self.pAnimate:Hide()
    else
        if guide.cover == false then
            for i=1,4 do
                self.matelist[i]:SetVisible(false)
                self.btnlist[i]:Hide()
            end
        else
            local function Click()
                if self.amt2worked == false then
                    MessageInfo.ShowMsgError("guide_click_tips") 
                    self.amt2worked = true
                    self.pAnimateDaQuan:Show()
                    self.pAnimateDaQuan:Play("quanquanda/quanquanda")
                end
            end

            for i=1,4 do
                self.matelist[i]:SetVisible(true)
                self.btnlist[i]:Show()
                self.btnlist[i]:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Click)
            end
        end

        if guide.ctn == nil then
            self.pTalkTips:SetVisible(false)
        else
            print(guide.dirc_tips)
            self.pTalkTips:SetVisible(true)
            local tipCtrl = self.pTalkTips:GetControlByIndex(guide.dirc_tips)
            local lb = wolf.UnitUIMgr:GetUINode(tipCtrl, "lbctn")
            if lb then
                lb:SetTextStr(guide.ctn)
                if not lb._qktqOrigPos then
                    lb._qktqOrigPos = lb:GetLocalPos()
                end
                local resolved = wolf.TranslateMgr:GetInstance():GetText(tostring(guide.ctn))
                if not resolved or resolved == "" then resolved = tostring(guide.ctn) end
                if string.len(resolved) > 18 then
                    lb:SetLocalScale(0.84)
                    lb:SetLocalPos(cc.p(lb._qktqOrigPos.x - 14, lb._qktqOrigPos.y + 6))
                else
                    lb:SetLocalScale(0.95)
                    lb:SetLocalPos(cc.p(lb._qktqOrigPos.x, lb._qktqOrigPos.y + 4))
                end
            end
            self.pTalkTips:SetIndex(guide.dirc_tips)
        end

        if guide.isdrag then
            self.pAnimateQuan:Hide()
            self.pAnimateFinger:Hide()
            self.pDragFinger:Show()
            self.pDragFinger:SetIndex(guide.dirc_hand)
        else
            self.pAnimate:Show()
            self.pAnimateFinger:SetIndex(guide.dirc_hand)
        end

        self:UpdatePos(guide)
    end
    self.rootview:Show()
    self.hasshow = true
    --
    GuideMgr.gwaiting.Hide(true)
end

function GuideView:UpdatePos(guide)
    local width  = guide.rt.w
    local height = guide.rt.h

    local rect = {x = guide.rt.x+math.floor((guide.rt.w-width)/2), y = guide.rt.y, w = width, h = height}
    local data = {
        [1] = {anchor = cc.p(0, 0), pos = cc.p(-4, rect.y + rect.h - 4),        size = {self.SW + 8, self.SH - (rect.y + rect.h) + 8} },
        [2] = {anchor = cc.p(-1,0), pos = cc.p(-4, rect.y - 4),                 size = {rect.x + 8, rect.h + 8} },
        [3] = {anchor = cc.p(0, 0), pos = cc.p(rect.x + rect.w - 4, rect.y -4), size = {self.SW - (rect.x + rect.w) + 8, rect.h + 8} },
        [4] = {anchor = cc.p(0,-1), pos = cc.p(-4, -4),                         size = {self.SW + 8, rect.y + 8} }
    }

    for i=1,4 do
        self.matelist[i]:SetAnchorPoint(data[i].anchor) 
        UIHelper.SetUISize(self.matelist[i],data[i].size[1],data[i].size[2])
        self.matelist[i]:SetLocalPos(data[i].pos) 

        self.btnlist[i]:SetAnchorPoint(data[i].anchor) 
        UIHelper.SetUISize(self.btnlist[i],data[i].size[1],data[i].size[2])
        self.btnlist[i]:SetLocalPos(data[i].pos) 
    end

    local pos = cc.p(rect.x+rect.w/2,rect.y+rect.h/2)
    self.pTalkTips:SetLocalPos(cc.pAdd(pos, guide.offset_tips))
    self.pAnimate:SetLocalPos(pos)

    if self.hasshow == false then
        if guide.isdrag then
            self.pDragFinger:SetLocalPos(pos)

            if guide.world then
                self.pArmy:SetLocalPos(pos)
                self.pArmy:Show()

                local center = cc.pAdd(pos, guide.dragto)
                center = cc.pAdd(pos, center)
                center = cc.p(center.x / 2.0 - 20, center.y / 2.0 + 50)
                local a = wolf.DoBezierTo:Create(1.5, cc.pAdd(pos, guide.dragto), center, center)
                local b = wolf.DoBezierTo:Create(1.5, pos, center, center)
                local action = wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a, b))
                self.pDragFinger:RunAction(action:Clone())
                self.pArmy:RunAction(action)

                self.pArrow:SetLocalPos(cc.pAdd(pos, guide.dragto))
                self.pArrow:Show()
                local distance = cc.pGetDistance(self.pDragFinger:GetLocalPos(), self.pArrow:GetLocalPos())
                UIHelper.SetUISize(self.pArrow:GetChildByName("drag_arr"), nil, distance - 180)
                local c = wolf.DoMoveBy:Create(0.2, cc.p(-4, -2))
                local d = wolf.DoMoveBy:Create(0.4, cc.p(8, 4))
                local e = wolf.DoMoveBy:Create(0.2, cc.p(-4, -2))
                local action_ex = wolf.DoRepeatForever:Create(wolf.DoSequence:Create(c, d, e))
                self.pArrow:RunAction(action_ex)

                --
                local army = WArmyMgr.GetArmyDataById(WArmyMgr.GetIdByArmyId(1))
                UIicon.SetIcon(wolf.UnitUIMgr:GetUINode(self.pArmy, "guide_army/clip/icon"), 102, army.mainGeneralPic)
            else
                local fm = self.pDragFinger:GetLocalPos()
                local to = cc.pAdd(fm,cc.p(0,-20))
                local a = wolf.DoMoveBy:Create(1.5, guide.dragto)
                local b = wolf.DoMoveBy:Create(1.5, cc.pMul(guide.dragto,-1))
                if guide.dragdt == nil then
                    self.pDragFinger:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
                else
                    self.pDragFinger:RunAction(wolf.DoSequence:Create(wolf.DoDelayTime:Create(guide.dragdt), wolf.DoCallFunc:Create(function (  )
                        self.pDragFinger:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
                    end)))
                end
            end
        end
    end
end

function GuideView:Close(waiting)
    --
    GuideMgr.gwaiting.Show(true, waiting)
    --
    self.rootview:Hide()
    self.hasshow = false
end

function GuideView:Free()
    self.mainui = nil
    self.rootview = nil
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/guide.layout")
end

function GuideView:IsShow()
    if self.hasshow == nil then
        return false
    else
        return self.hasshow
    end
end

function GuideView:AddBtn(btn)
    wolf.UnitUIMgr:GetUINode(self.mainui,"mainview"):AddChildAt(btn,1)
end

function GuideView:MoveTo(root, duration, from, to)
    local a1  = wolf.DoMoveTo:Create(duration, to)
    local a2  = wolf.DoMoveTo:Create(duration*0.6, from)
    root:RemoveAllAction()
    root:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a1, a2)))
end

return GuideView

