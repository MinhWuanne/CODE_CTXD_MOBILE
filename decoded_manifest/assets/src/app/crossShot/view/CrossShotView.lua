local CrossShotView = class("CrossShotView")

function CrossShotView:ctor( )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/cross_shot.layout")
    self.Layout_ui = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_UI")
    self.Layout_LB = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_LB")
    self.root = wolf.UnitUIMgr:GetUINode(self.Layout_ui, "root")
    self.o_pos = self.root:GetLocalPos()
    self.page = wolf.UnitUIMgr:GetUINode(self.root, "panel_page/page")
    self.label_tip = wolf.UnitUIMgr:GetUINode(self.root, "panel_page/label_tip")
    self.label_tip:Hide()
    local clip_top = wolf.UnitUIMgr:GetUINode(self.root, "clip_top")
    local con_arrow = wolf.UnitUIMgr:GetUINode(clip_top, "con_arrow")
    con_arrow:SetIndex(0)
    local btn = wolf.UnitUIMgr:GetUINode(clip_top, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:PopDetailView()
    end)

    local panel_edit = wolf.UnitUIMgr:GetUINode(self.root, "panel_edit")
    local edit_input = wolf.UnitUIMgr:GetUINode(panel_edit, "edit_input")

    local btn_send = wolf.UnitUIMgr:GetUINode(panel_edit, "btn_send")
    UIbtn.MakeBtn(btn_send, "nation_task_repeat_send", function (  )
        local text = edit_input:GetText()
        if not text or string.len(text) < 1 then
            return
        end
        CrossShot.SendShotMsg(text)
    end)

    local btn_select = wolf.UnitUIMgr:GetUINode(panel_edit, "btn_select")
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ChangeShotEnable()
    end)
    local img_select = wolf.UnitUIMgr:GetUINode(btn_select, "img_select")
    img_select:Hide()
    self.enable = false
    self.layout_shot = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_shot")
    local panel_shot = wolf.UnitUIMgr:GetUINode(self.layout_shot, "panel_shot")
    self.shots = require("src.app.common.message.ShotMessage").new(panel_shot, 160, 10,1)
    self.shots:SetOverlapping(false)
    self.ui:NotReleaseByParent()

    local function PageChangeScroll(event)
        local isTail = self.page:IsOnTail()
        if isTail and self.label_tip:IsVisible() then
            self.label_tip:Hide()
        end
    end
    self.page:GetScroll():SendEvtWhenChange()
    self.page:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, PageChangeScroll)

end

function CrossShotView:Over( )
    if self.shots then
        self.shots:StopShot()
        self.shots:SetShotDatas({})
    end
    self.ui:LeaveParent()
    self.enable = false
end

function CrossShotView:SetReferencePoint(reference)
    print("CrossShotView:SetReferencePoint")
    print(reference)
    if reference == 8 then
        self.Layout_ui:AddChild(self.root)
        self.root:SetLocalPos(self.o_pos)
    elseif reference == 9 then
        self.Layout_LB:AddChild(self.root)
        self.root:SetLocalPos(cc.p(62, self.o_pos.y))
    end
end

function CrossShotView:ChangeShotEnable( )
    self.enable = not self.enable
    local img_select = wolf.UnitUIMgr:GetUINode(self.root, "panel_edit/btn_select/img_select")
    if not self.enable then
        self:StartShot( )
        img_select:Hide()
    else
        self:StopShot( )
        img_select:Show()
    end
end

function CrossShotView:StartShot( datas )
    if datas then
        self:Clear()
        self.shots:SetShotDatas({})
        for i=1,#datas do
            self:AddMsgItem(datas[i])
        end
        self.page:SetCurScroll(self.page:GetScrollLength())
    end
    self.shots:StartShot()
    self.layout_shot:Show()
    self:Show()
end

function CrossShotView:StopShot( )
    self.shots:StopShot()
    self.shots:SetShotDatas({})
    self.layout_shot:Hide()
end

--[[
    page相关
]]

function CrossShotView:AddMsgItem( data )
    local item = wolf.UnitUIMgr:CreateUITemplate("item_shot_msg")
    local image_split = wolf.UnitUIMgr:GetUINode(item, "image_split")
    local img_pos = image_split:GetLocalPos()
    local size = item:GetSize()
    local name = Utils.GenerateHtmlStr(
            {data.name, "new_common", 20},
            {":", "new_common", 20}
        )
    local content = Utils.GenerateHtmlStr(
            {data.content, "new_talk", 18}
        )

    local rich = wolf.UnitUIMgr:GetUINode(item, "rich")
    local rich_size = rich:GetSize()
    rich_size = UIHelper.CalcSizeRichText(name..content, rich_size.x)
    UIHelper.SetUISize(rich,rich_size.x,rich_size.y)
    rich:SetTextStr(name..content)
    local rich_pos = rich:GetLocalPos()
    if rich_size.y > size.y - 5 then
        UIHelper.SetUISize(item,nil,rich_size.y + 5)
        rich:SetLocalPos(cc.p(rich_pos.x,0))
        image_split:SetLocalPos(cc.p(img_pos.x,rich_size.y + 2))
    end
    self.page:AddPage(item)
end

--[[
    外部调用
]]

function CrossShotView:AddShot( msg, insert )
    if not self.enable or self.ui:IsVisible() then
        self.shots:AddShotData(msg,insert)
    end
    
    if insert then
        self.page:SetCurScroll(self.page:GetScrollLength())
    else
        self.label_tip:Show()
    end
end

function CrossShotView:PopDetailView(  )
    local pos = self.root:GetLocalPos()
    local size = self.root:GetSize()
    if pos.y == -287 then
        MainUI.MoveTo(self.root,cc.p(pos.x,pos.y + size.y * 0.86),0.5,function (  )
            local clip_top = wolf.UnitUIMgr:GetUINode(self.root, "clip_top")
            local con_arrow = wolf.UnitUIMgr:GetUINode(clip_top, "con_arrow")
            con_arrow:SetIndex(1)
            local btn = wolf.UnitUIMgr:GetUINode(clip_top, "btn")
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                self:PushDetailView()
            end)
        end)
    end
end

function CrossShotView:PushDetailView( force )
    local pos = self.root:GetLocalPos()
    local size = self.root:GetSize()

    if force then
        self.root:SetLocalPos(cc.p(pos.x, -287))
        local clip_top = wolf.UnitUIMgr:GetUINode(self.root, "clip_top")
        local con_arrow = wolf.UnitUIMgr:GetUINode(clip_top, "con_arrow")
        con_arrow:SetIndex(0)
        local btn = wolf.UnitUIMgr:GetUINode(clip_top, "btn")
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            self:PopDetailView()
        end)
        return
    end

    if pos.y > -287 then
        MainUI.MoveTo(self.root,cc.p(pos.x,pos.y - size.y * 0.86),0.5,function (  )
            local clip_top = wolf.UnitUIMgr:GetUINode(self.root, "clip_top")
            local con_arrow = wolf.UnitUIMgr:GetUINode(clip_top, "con_arrow")
            con_arrow:SetIndex(0)
            local btn = wolf.UnitUIMgr:GetUINode(clip_top, "btn")
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                self:PopDetailView()
            end)
        end)
    end
end

function CrossShotView:Clear( )
    self:StopShot()
    self.page:ClearPage()
    self:ClearEdit()
    self:Hide()
    self:PushDetailView(true)
end

function CrossShotView:ClearEdit( )
    local edit_input = wolf.UnitUIMgr:GetUINode(self.root, "panel_edit/edit_input")
    edit_input:SetText("")
end

function CrossShotView:Show( )
    print("CrossShotView:Show")
    self.ui:Show()
    wolf.UnitUIMgr:GetInstance():ToTop(self.ui)
end

function CrossShotView:Hide( )
    self.ui:Hide()
end

return CrossShotView