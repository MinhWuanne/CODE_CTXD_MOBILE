
local NationBuffView = class("NationBuffView",require("src.app.common.view.UIDialogNew"))

function NationBuffView:ctor(  )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/store_dialog.layout")
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    layout:Hide()
    local box = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_item/box_item")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowStoreItem(event)
    end)

    local btn_left = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_left_btn/btn")
    local btn_right = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_right_btn/btn")

    ---arror
    local isTail = box:IsOnTail()
    local isHead = box:IsOnHead()

    local left = btn_left
    local right = btn_right
    right:SetUIState(true)

    left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()-115, false)
    end)
    right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()+115, false)
    end)

    local function BoxChangeScroll(event)
        local isTail = box:IsOnTail()
        local isHead = box:IsOnHead()
        if isTail and isHead then
            right:SetUIState(false)
            left:SetUIState(false)
        elseif isHead and not isTail then
            right:SetUIState(true)
            left:SetUIState(false)
        elseif isTail and not isHead then
            right:SetUIState(false)
            left:SetUIState(true)
        elseif not isTail and not isHead then
            right:SetUIState(true)
            left:SetUIState(true)
        end
        local num = box:GetItemNum()
        if num < 10 then
            left:SetUIState(false)
            right:SetUIState(false)
        end
    end
    box:GetScroll():SendEvtWhenChange()
    box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()
    
    local btn_refresh = wolf.UnitUIMgr:GetUINode(layout, "panel_content/img_bottom_tips_bg/btn_refresh")
    UIbtn.MakeBtn(btn_refresh, "town_hall_info_10", StoreMgr.TryToRefrshView)
    btn_refresh:Hide()
    self.super.ctor(self,DialogType.tishi)
    StoreMgr.view = self
end

function NationBuffView:Start( data )
    local panel_content = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_content")
    self.panel_content = panel_content
    local title = "nation_buff"
    self:RefreshViewByDatas(data)
    self.super.Start(self, self.panel_content, title, nil, nil, false, nil)
end

function NationBuffView:Over(  )
    self.super.Over(self)
end

function NationBuffView:Destory(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function NationBuffView:OnHideOver(  )
    self:Destory()
    StoreMgr.Over()
end

function NationBuffView:ShowStoreItem( event,index )
    local idx = nil
    local ui = nil
    local box = wolf.UnitUIMgr:GetUINode(self.panel_content, "panel_item/box_item")

    if event then
        local item = event:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
    end

    local data = self.datas[idx + 1]

    if not data then
        ui:Hide()
        return
    end

    local itemInfo = clone(data)
    local buff_type = data.type
    local _type = data.itemType
    itemInfo.type = _type
    itemInfo.buff_type = buff_type
    UIicon.CheckQuality(itemInfo)
    local boxImagName,boxBgName,nameBgName = self:GetQualityBoxImg(itemInfo.quality)
    local img_box_bg = wolf.UnitUIMgr:GetUINode(ui, "store_item/img_icon_bg")

    local img_icon_box_bg = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_icon_box_bg")
    img_icon_box_bg:SetImageInfo(boxBgName)

    local develop = false

    local img_name_bg = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_name_bg")
    img_name_bg:SetImageInfo(nameBgName)

    local label_name = wolf.UnitUIMgr:GetUINode(img_name_bg, "label_name")
    label_name:SetTextStr(itemInfo.name)
    Utils.UpdateFontColorByQuality(label_name, itemInfo["quality"], "new_")

    local item = wolf.UnitUIMgr:GetUINode(img_box_bg, "item")
    local icon_data = UIicon.StoreItem(itemInfo)

    if icon_data.type ~= 1 or not icon_data.pic or #icon_data.pic < 3 then
        icon_data.pic = UIicon.GetPic( icon_data.name )
    end
    UIicon.SetItem(item,icon_data)

    local img_dot = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_tip_halo")

    if develop then
        img_dot:Show()
    else
        img_dot:Hide()
    end

    local img_tips_bg = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_tips_bg")
    img_tips_bg:Hide()

    local img_buy_tip = wolf.UnitUIMgr:GetUINode(ui, "store_item/img_buy_tip")
    img_buy_tip:Hide()

    local panel_limit_tip = wolf.UnitUIMgr:GetUINode(ui, "panel_limit_tip")
    panel_limit_tip:Hide()

    local label_tip = wolf.UnitUIMgr:GetUINode(img_tips_bg,"rich_tips")
    local img_diamond = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg")
    img_diamond:Hide()

    local data = clone(itemInfo)
    local btn = wolf.UnitUIMgr:GetUINode(ui, "store_item/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        UIBuffTip.ShowBuffTip(data)
    end)
    ui:SetUIState(data.has)
end

function NationBuffView:CenterScaleTo( target,scale,durtion,_pos )
    
    if not target then
        return
    end
    local cur_scale = target:GetLocalScale()
    local pos = target:GetLocalPos()
    local size = target:GetSize()
    -- local centerPos = cc.p(0,0)
    local scaleSize = {}
    scaleSize.x = size.x  * (cur_scale.x - scale)
    scaleSize.y = size.y  * (cur_scale.y - scale)

    local target_pos = cc.p(0,0)
    target_pos.x = pos.x - scaleSize.x / 2
    target_pos.y = pos.y - scaleSize.y / 2

    local scale = wolf.DoScaleTo:Create(durtion, scale)
    local move = wolf.DoMoveTo:Create(durtion, _pos)

    local spawn = wolf.DoSpawn:Create(scale, move)
    target:RunAction(spawn)


end

function NationBuffView:ShowBoughtAction( target )
    
    if not target then
        return
    end

    target:Show()
    local size = target:GetSize()
    local pos = target:GetLocalPos()
    local anchor_point = target:GetAnchorPoint()
    local label = wolf.UnitUIMgr:GetUINode(target, "label")
    if anchor_point.x ~= 0.5 then
        target:SetAnchorPoint(cc.p(0.5,0.5))
        target:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
        label:SetAnchorPoint(cc.p(0.5,0.5))
    end
    
    target:SetLocalScale(cc.p(1.8,1.8))
    local scale = wolf.DoScaleTo:Create(0.4, 1.0)
    -- local move = wolf.DoMoveTo:Create(durtion, _pos)

    -- local spawn = wolf.DoSpawn:Create(scale, move)
    target:RunAction(scale)

end

function NationBuffView:RefreshViewByDatas( datas )
    self.panel_content:Show()
    self.datas = datas
    local box = wolf.UnitUIMgr:GetUINode(self.panel_content,"panel_item/box_item")
    box:SetItemNum(#datas)
    box:RefreshItem()
    local img_res_bg = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/img_diamond_bg")
    img_res_bg:Hide()
end

function NationBuffView:ShowRefreshEffects( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local box = wolf.UnitUIMgr:GetUINode(self.panel_content, "panel_item/box_item")

    local fade_out = wolf.DoFadeOut:Create(0)
    local fade_in = wolf.DoFadeIn:Create(1)
    local action = wolf.DoSequence:Create(fade_out,fade_in)
    box:RunAction(action)
end

function NationBuffView:GetQualityBoxImg(quality)
    if nil == quality or 0 == quality or 1 == quality then
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    elseif 2 == quality then
        return "icon_daoju_120_green","common_buzhen_di2","common_buzhen_xian2"
    elseif 3 == quality then
        return "icon_daoju_120_blue","common_buzhen_di3","common_buzhen_xian3"
    elseif 4 == quality then
        return "icon_daoju_120_purple","common_buzhen_di4","common_buzhen_xian4"
    elseif 5 == quality then
        return "icon_daoju_120_orange","common_buzhen_di5","common_buzhen_xian5"
    elseif 6 == quality then
        return "icon_daoju_120_red","common_buzhen_di6","common_buzhen_xian6"
    elseif 7 == quality then
        return "icon_daoju_120_red","common_buzhen_di7","common_buzhen_xian7"
    else
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    end
end

function NationBuffView:SetTips( tips )
    if not tips then
        return
    end

    local _content = ""
    for i=1,#tips do
        local tip = tips[i]
        local content = wolf.TranslateMgr:GetInstance():GetText(tip.content)
        -- if i ~= #tips then
        --     content = content
        -- end
        content = Utils.GenerateHtmlStr(
            {content, tip.temp, tip.size}
        )
        _content = _content..content
    end

    local label_cost_tip = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/label_tips")
    label_cost_tip:SetTextStr(_content)
end

return NationBuffView