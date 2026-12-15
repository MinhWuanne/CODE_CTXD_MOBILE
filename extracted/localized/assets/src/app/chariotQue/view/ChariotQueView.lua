local ChariotQueView = class("ChariotQueView")

function ChariotQueView:ctor( )
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/chariot_queue.layout")
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    self.box = wolf.UnitUIMgr:GetUINode(layout, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowChariot(event)
    end)
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function(event) 
        self:HideChariot(event) 
    end)

    local btn_chariot = wolf.UnitUIMgr:GetUINode(layout, "btn_chariot")
    btn_chariot:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenMgr("WorkShopMgr")
    end)
end

function ChariotQueView:Destory( )
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function ChariotQueView:RefreshView( viewDatas )
    self.box:SetItemNum(#viewDatas)
end

function ChariotQueView:ShowChariot( event )
    local item  = event:GetData_object()
    local ui   = item:GetUIControl()
    local index = item:GetIndex() + 1
    
    local data = ChariotQueMgr.GetDataByIdx( index )
    local img_seq = wolf.UnitUIMgr:GetUINode(ui, "img_seq")
    local label = wolf.UnitUIMgr:GetUINode(img_seq, "label")
    label:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("hero_avatar_army"),data.armyId))
    if data.armyId < 1 then
        img_seq:Hide()
    else
        img_seq:Show()
    end

    local panel_star = wolf.UnitUIMgr:GetUINode(ui, "panel_star")
    self:UpdateStarPanel(panel_star,data.star,data.quality)
    local img_chariot = wolf.UnitUIMgr:GetUINode(ui, "img_chariot")
    Utils.SetChariotBigModeByName( img_chariot,data.pic )
    local panel_tip = wolf.UnitUIMgr:GetUINode(ui, "panel_tip")
    panel_tip:Hide()
    if data.chipNum and not data.lock then
        local rich = wolf.UnitUIMgr:GetUINode(panel_tip, "rich")
        local tips = Utils.CombinationRichText("chariot_que_chip_tip",{temp = "new_ts3",size = 26},
                Utils.CombinationRichText(data.chipNum .. "/" .. data.chipMax,{temp = "new_common",size = 26})
                )
        rich:SetTextStr(tips)
        panel_tip:Show()
    elseif data.lock then
        local rich = wolf.UnitUIMgr:GetUINode(panel_tip, "rich")
        local tips = Utils.GenerateHtmlStr({string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_que_lock_tip"),data.lockedLv), "new_ts4", 26})
        rich:SetTextStr(tips)
        panel_tip:Show()
    end

    local label_name = wolf.UnitUIMgr:GetUINode(ui, "panel_name/label")
    local name = nil
    if data.lv == 0 then
        name = data.name
    else
        name = data.name .. "+" .. data.lv
    end
    -- name = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_name"),data.terrainName,name)
    label_name:SetTextStr(name)
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.quality))

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")

    if data.armyId > 0 then
        RedPointMgr.AddRdEvent("ChariotQueMgr",RedPointType.ZhanCheLieBiao, {chariotVid = data.chariotVid}, btn,true)
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )

        if data.lock then
            MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_level_limit"),tostring(data.lockedLv)))
            return
        end

        if data.chipNum and data.chipNum >= data.chipMax then
            ChariotQueMgr.TryToRecruit(data.chariotId)
        elseif not data.chipNum then
            ChariotQueMgr.EneterDevelopByVid(data.chariotVid)
        else
            local tipData = UIicon.ChariotQueItemData(data)
            tipData.pos = cc.p(0,0)
            UIInfoTip.ShowInfoViewEx(tipData)
        end
    end)
    local panel_attr = wolf.UnitUIMgr:GetUINode(ui, "panel_attr")
    panel_attr:Show()
    local label = nil
    --att
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_att/label")
        label:SetTextStr(data.attAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.attColor))
    --def
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_def/label")
        label:SetTextStr(data.defAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.defColor))
    --hp
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_hp/label")
        label:SetTextStr(data.hpAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.hpColor))
end

function ChariotQueView:UpdateStarPanel( panel,star,quality )
    local star_node = nil
    local max = 10
    if quality < 6 or SanChariotStarLimit < 10 then
        max = 6 
    end

    local node_list = {}
    for i=1,10 do
        star_node = wolf.UnitUIMgr:GetUINode(panel, "img_star"..i)
        star_node:Show()
        if star >= i then
            star_node:SetImageInfo("common_xing1")
            table.insert(node_list, star_node)
        elseif i > max then
            star_node:Hide()
        else
            star_node:SetImageInfo("common_xing2")
            table.insert(node_list, star_node)
        end
    end

    UIHelper.RearrangementPos(panel, node_list)
    
    -- local img_juexing = wolf.UnitUIMgr:GetUINode(panel, "img_juexing")
    -- if star > 0 then
    --     img_juexing:Show()
    --     -- img_juexing:SetUIState(true)
    -- else
    --     img_juexing:Hide()
    --     -- img_juexing:SetUIState(false)
    -- end
end

function ChariotQueView:HideChariot(event)
    local index = event:GetData_int() + 1
    local chariot_def = ChariotQueMgr.GetDataByIdx(index)
    RedPointMgr.ReturnChitRpById(RedPointType.ZhanCheLieBiao,chariot_def.chariot_def)
end

return ChariotQueView