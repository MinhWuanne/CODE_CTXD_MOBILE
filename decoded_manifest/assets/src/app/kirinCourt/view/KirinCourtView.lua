local KirinCourtView = class("KirinCourtView")

function KirinCourtView:ctor( )
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/kirin_court.layout")
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    self.Layout_back = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_back")
    self.Layout_back:Hide()
    local back = wolf.UnitUIMgr:GetUINode(self.Layout_back, "root/back")
    back:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.Layout_back:Hide()
        self.panel_detail:Hide()
        self.panel_enter:Show()
    end)
    local bg_2 = wolf.UnitUIMgr:GetUINode(self.Layout_back, "root/bg_2")
    bg_2:Hide()
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    self.panel_detail = wolf.UnitUIMgr:GetUINode(layout, "panel_detail")
    self.panel_detail:Hide()
    self.panel_enter = wolf.UnitUIMgr:GetUINode(layout, "panel_enter")

    self.pos = {}
    for i=1,4 do
        local panel = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_"..i)
        local pos = panel:GetLocalPos()
        local size = panel:GetSize()
        panel:SetAnchorPoint(cc.p(0.5,0.5))
        pos.x = pos.x + size.x / 2
        pos.y = pos.y + size.y / 2
        panel:SetLocalPos(pos)
        self.pos[panel] = pos
        local btn = wolf.UnitUIMgr:GetUINode(panel, "btn")
        local pos = btn:GetLocalPos()
        btn:SetLocalPos(cc.p(pos.x - size.x / 2,pos.y - size.y / 2))
    end
end

function KirinCourtView:Destory( )
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function KirinCourtView:RefreshView( viewDatas )
    local count = math.max(#viewDatas,4)

    for i=1,count do
        local panel = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_"..i)
        self:UpdatePanel(panel,viewDatas[i],i)
    end

    self.panel_enter:Show()
    self.panel_detail:Hide()
    self.Layout_back:Hide()
end

-- function KirinCourtView:ShowItem( event )
--     local item  = event:GetData_object()
--     local ui   = item:GetUIControl()
--     local index = item:GetIndex() + 1
    
--     local data = KirinCourtMgr.GetDataByIdx( index )
--     local img_close = wolf.UnitUIMgr:GetUINode(ui, "img_close")
--     local img_open = wolf.UnitUIMgr:GetUINode(ui, "img_open")
    
--     if not data then
--         img_close:Show()
--         img_open:Hide()
--         return
--     end

--     local btn = wolf.UnitUIMgr:GetUINode(img_open, "btn")
--     btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
--         KirinCourtMgr.TryToGetDetailInfo( data.type )
--     end)

--     local label_name = wolf.UnitUIMgr:GetUINode(img_open, "label_name")
--     label_name:SetTextStr(data["name"])
--     img_close:Hide()
--     img_open:Show()
-- end



function KirinCourtView:UpdatePanel( panel,data,idx )
    panel:SetLocalScale(cc.p(1.0,1.0))
    local o_pos = self.pos[panel]
    panel:SetLocalPos(o_pos)
    local btn = wolf.UnitUIMgr:GetUINode(panel, "btn")
    if data then 
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            KirinCourtMgr.TryToGetDetailInfo( data.type )
        end)
        local label_name = wolf.UnitUIMgr:GetUINode(btn, "label_name")
        label_name:SetTextStr(data.name)
        btn:SetUIState(true)
    else
        local offset = cc.p(9,5)
        local scale = 0.97
        if idx == 1 then

        elseif idx == 2 then

        elseif idx == 3 then
            offset = cc.p(2,-5)
        elseif idx == 4 then
            scale = 0.96
            offset = cc.p(3,5)
        end
        panel:SetLocalPos(cc.p(o_pos.x + offset.x, o_pos.y + offset.y))
        panel:SetLocalScale(cc.p(scale,scale))
        btn:SetUIState(false)
    end

end

function KirinCourtView:ShowDetailView( data )
    self.detail_datas  = data
    self.panel_enter:Hide()
    self:UpDateDetail(1)
    self.panel_detail:Show()
    self.Layout_back:Show()
end

function KirinCourtView:UpDateDetail( idx )
    -- idx = idx or self.last_vip_idx
    local data = self.detail_datas[idx]
    local img_book = wolf.UnitUIMgr:GetUINode(self.panel_detail, "img_book")
    local label = wolf.UnitUIMgr:GetUINode(img_book, "img_front_page/label")
    label:SetTextStr(tostring(idx))
    local label = wolf.UnitUIMgr:GetUINode(img_book, "img_back_page/label")
    label:SetTextStr(tostring(idx + 1))
    local left_btn = wolf.UnitUIMgr:GetUINode(img_book, "panel_left_btn/btn")
    left_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:UpDateDetail(idx - 2)
    end)
    wolf.UnitUIMgr:GetUINode(img_book, "panel_left_btn/btn"):SetUIState(true)
    wolf.UnitUIMgr:GetUINode(img_book, "panel_left_btn"):SetUIState(true)
    local right_btn = wolf.UnitUIMgr:GetUINode(img_book, "panel_right_btn/btn")
    right_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:UpDateDetail(idx + 2)
    end)
    wolf.UnitUIMgr:GetUINode(img_book, "panel_right_btn/btn"):SetUIState(true)
    wolf.UnitUIMgr:GetUINode(img_book, "panel_right_btn"):SetUIState(true)

    if idx - 2 < 1 then
        wolf.UnitUIMgr:GetUINode(img_book, "panel_left_btn/btn"):SetUIState(false)
        wolf.UnitUIMgr:GetUINode(img_book, "panel_left_btn"):SetUIState(false)
    end

    if idx + 2 > #self.detail_datas then
        wolf.UnitUIMgr:GetUINode(img_book, "panel_right_btn/btn"):SetUIState(false)
        wolf.UnitUIMgr:GetUINode(img_book, "panel_right_btn"):SetUIState(false)
    end

    wolf.UnitUIMgr:GetUINode(img_book, "label_title1"):Show()
    wolf.UnitUIMgr:GetUINode(img_book, "label_title1_intro"):Show()
    wolf.UnitUIMgr:GetUINode(img_book, "panel_info_1"):Show()
    wolf.UnitUIMgr:GetUINode(img_book, "panel_none1"):Show()

    wolf.UnitUIMgr:GetUINode(img_book, "label_title2"):Show()
    wolf.UnitUIMgr:GetUINode(img_book, "label_title2_intro"):Show()
    wolf.UnitUIMgr:GetUINode(img_book, "panel_info_2"):Show()
    wolf.UnitUIMgr:GetUINode(img_book, "panel_none2"):Show()

    if not data then
        wolf.UnitUIMgr:GetUINode(img_book, "label_title1"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "label_title1_intro"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "panel_info_1"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "panel_none1"):Hide()

        wolf.UnitUIMgr:GetUINode(img_book, "label_title2"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "label_title2_intro"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "panel_info_2"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "panel_none2"):Hide()
        return
    end

    local label_title1 = wolf.UnitUIMgr:GetUINode(img_book, "label_title1")
    label_title1:SetTextStr(data.title)

    local label_title1_intro = wolf.UnitUIMgr:GetUINode(img_book, "label_title1_intro")
    label_title1_intro:SetTextStr(data.intro)

    self:UpDateDetailInfoPanel(data,img_book,1)
    
    local data = self.detail_datas[idx + 1]

    if not data then
        wolf.UnitUIMgr:GetUINode(img_book, "label_title2"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "label_title2_intro"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "panel_info_2"):Hide()
        wolf.UnitUIMgr:GetUINode(img_book, "panel_none2"):Hide()
        return
    end

    local label_title2 = wolf.UnitUIMgr:GetUINode(img_book, "label_title2")
    label_title2:SetTextStr(data.title)

    local label_title2_intro = wolf.UnitUIMgr:GetUINode(img_book, "label_title2_intro")
    label_title2_intro:SetTextStr(data.intro)

    self:UpDateDetailInfoPanel(data,img_book,2)
end

function KirinCourtView:UpDateDetailInfoPanel( data,img_book,idx )
    local panel_info = wolf.UnitUIMgr:GetUINode(img_book, "panel_info_"..idx)
    local img_none = wolf.UnitUIMgr:GetUINode(img_book, "panel_none"..idx)
    if not data.firstForceId or data.firstForceId == 0 then
        panel_info:Hide()
        img_none:Show()
        return
    end

    panel_info:Show()
    img_none:Hide()

    local img_nation = wolf.UnitUIMgr:GetUINode(panel_info, "img_nation")
    img_nation:SetImageInfo("img_force_"..data.firstForceId)

    local label = nil
    label = wolf.UnitUIMgr:GetUINode(panel_info, "label_king/label")
    label:SetTextStr(data.kingName)

    local name = data.counsellorName or " "
    if name:len() < 2 then
        name = "kirin_court_none_tip"
    end

    label = wolf.UnitUIMgr:GetUINode(panel_info, "label_counsellor/label")
    label:SetTextStr(name)

    label = wolf.UnitUIMgr:GetUINode(panel_info, "label_time/label")
    label:SetTextStr(os.date("%Y-%m-%d",data.finishDate / 1000))

    local label_sever = wolf.UnitUIMgr:GetUINode(panel_info, "label_sever")
    if not data.secondForceId or data.secondForceId == 0 then
        label_sever:Hide()
    else
        label = wolf.UnitUIMgr:GetUINode(label_sever, "label")
        label:SetTextStr(Utils.GetNationName_2(data.secondForceId))
        label:SetTextTemplate("new_"..Utils.GetForceName(data.secondForceId).."3")
    end

    local btn_detail = wolf.UnitUIMgr:GetUINode(panel_info, "btn_detail")
    btn_detail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenView("src.app.kirinCourt.view.KirinCourtTipView", Common.Pack(data))
    end)

end


return KirinCourtView