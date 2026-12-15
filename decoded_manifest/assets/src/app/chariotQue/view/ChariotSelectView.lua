local ChariotSelectView = class("ChariotSelectView",require("src.app.common.view.UIDialogNew"))

function ChariotSelectView:ctor( armyId )
    self.super.ctor(self, DialogType.tishi)
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/chariot_select.layout")
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    self.root = wolf.UnitUIMgr:GetUINode(layout, "panen_content")
    self.box = wolf.UnitUIMgr:GetUINode(self.root, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowChariot(event)
    end)
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(event)
        self:Show(event)
    end)

    local btn_left = wolf.UnitUIMgr:GetUINode(self.root, "panel_left_btn/btn")
    local btn_right = wolf.UnitUIMgr:GetUINode(self.root, "panel_right_btn/btn")
    UIHelper.SetBoxLRBtnActive(btn_left, btn_right, self.box, 400)

    self.armyId = armyId
    self.selects = {-1,-1,-1}
end

function ChariotSelectView:Over( )
    self.super.Over(self)
end

function ChariotSelectView:ShowOver(  )
    --
    GuideMgr.CheckShow()
end

function ChariotSelectView:OnHideOver(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
    if self.calBack then
        self.calBack()
    end
end

function ChariotSelectView:Start( viewDatas,calBack )
    self.super.Start(self, self.root, "chariot_select_title", true, true, false)
    self.datas = viewDatas
    self.calBack = calBack
    self.box:SetItemNum(#viewDatas)
    local count = math.min(3,#viewDatas)
    -- for i=1,count do
    --     self.selects[i] = i
    -- end
    -- self:UpdateButtonPanel()
    -- if #viewDatas > 3 then
    --     self.box:SetFirstItem(1)
    -- end
end

function ChariotSelectView:ShowChariot( event )
    local item  = event:GetData_object()
    local ui   = item:GetUIControl()
    local index = item:GetIndex() + 1
    
    local data = self.datas[index]
    
    local panel = wolf.UnitUIMgr:GetUINode(ui, "panel_btn1")
    local panel_chariot = wolf.UnitUIMgr:GetUINode(ui, "item_chariot")

    local img_seq = wolf.UnitUIMgr:GetUINode(panel_chariot, "img_seq")
    local label = wolf.UnitUIMgr:GetUINode(img_seq, "label")
    label:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("hero_avatar_army"),data.armyId))
    if data.armyId < 1 then
        img_seq:Hide()
    else
        img_seq:Show()
    end
    local img_chariot = wolf.UnitUIMgr:GetUINode(panel_chariot, "img_chariot")
    Utils.SetChariotBigModeByName( img_chariot,data.pic )
    local panel_star = wolf.UnitUIMgr:GetUINode(panel_chariot, "panel_star")
    self:UpdateStarPanel(panel_star,data.star,data.quality)

    local panel_tip = wolf.UnitUIMgr:GetUINode(panel_chariot, "panel_tip")
    panel_tip:Hide()
    if data.chipNum then
        local rich = wolf.UnitUIMgr:GetUINode(panel_tip, "rich")
        local tips = Utils.CombinationRichText("chariot_que_chip_tip",{temp = "new_common",size = 26},
                Utils.CombinationRichText(data.chipNum .. "/" .. data.chipMax,{temp = "new_ts2",size = 26})
                )
        rich:SetTextStr(tips)
        panel_tip:Show()
    elseif data.lock then
        local rich = wolf.UnitUIMgr:GetUINode(panel_tip, "rich")
        local tips = Utils.GenerateHtmlStr({"chariot_que_lock_tip", "ts4", 35})
        rich:SetTextStr(tips)
        panel_tip:Show()
    end

    local label_name = wolf.UnitUIMgr:GetUINode(panel_chariot, "panel_name/label")
    local name = nil
    if data.lv == 0 then
        name = data.name
    else
        name = data.name .. "+" .. data.lv
    end
    -- name = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_name"),data.terrainName,name)
    label_name:SetTextStr(name)
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.quality))
    
    local panel_attr = wolf.UnitUIMgr:GetUINode(panel_chariot, "panel_attr")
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

    local btn_develop = wolf.UnitUIMgr:GetUINode(panel, "btn_develop")
    UIbtn.MakeBtn(btn_develop, "title_yangcheng", function()
        self.calBack = nil
        PageMgr.CloseView()
        ChariotQueMgr.EneterDevelopByVid(data.chariotVid)
    end)

    local btn_equip = wolf.UnitUIMgr:GetUINode(panel, "btn_equip")
    UIbtn.MakeBtn(btn_equip, "world_ui_equip", function()
        self:Equiped(data.chariotVid,data.armyId)
    end)

    local btn_off = wolf.UnitUIMgr:GetUINode(panel, "btn_off")
    UIbtn.MakeBtn(btn_off, "equipment_btn_text_unload", function()
        self:UnEquiped(data.chariotVid,data.armyId)
    end)
    panel:Show()

    local btn_switch = wolf.UnitUIMgr:GetUINode(panel, "btn_switch")
    UIbtn.MakeBtn(btn_switch, "equip_equipment_replace", function()
        self:SwitchChariot(data.armyId)
    end)
    btn_switch:Hide()

    local node_list = {}
    if data.armyId ~= 0 then
        btn_equip:Hide()
        btn_off:Show()

        if data.armyId ~= self.armyId then
            btn_switch:Show()
            table.insert(node_list, btn_switch)
        end
        table.insert(node_list, btn_off)
    else
        btn_equip:Show()
        btn_off:Hide()

        table.insert(node_list, btn_equip)
    end
    table.insert(node_list, btn_develop)
    UIHelper.EquidistanceRearrangementPos(panel, node_list)

    local btn = wolf.UnitUIMgr:GetUINode(panel_chariot, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        -- local tipData = UIicon.ChariotFormationItemData(data)
        -- tipData.pos = cc.p(0,0)
        -- UIInfoTip.ShowInfoViewEx(tipData)
    end)

    local label = wolf.UnitUIMgr:GetUINode(ui, "label")
    local rich_skill = wolf.UnitUIMgr:GetUINode(ui, "rich_skill")
    local rich_str = ""
    if data.skillDo then
        rich_str = Utils.GenerateHtmlStr({"chariot_develop_info_skill_title", "new_ts1", 24})
        rich_str = rich_str .. data.skillDo.intro
        label:Hide()
    else
        label:Show()
    end
    rich_skill:SetTextStr(rich_str)
end

function ChariotSelectView:UpdateStarPanel( panel,star,quality )
    -- local img_juexing = wolf.UnitUIMgr:GetUINode(panel, "img_juexing")
    -- if star > 0 then
    --     img_juexing:Show()
    --     --img_juexing:SetUIState(true)
    -- else
    --     img_juexing:Hide()
    --     --img_juexing:SetUIState(false)
    -- end

    local max = 10
    if quality < 6 or SanChariotStarLimit < 10 then
        max = 6
    end
    local node_list = {}
    for i=1,10 do
        local star_node = wolf.UnitUIMgr:GetUINode(panel, "img_star"..i)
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
end

function ChariotSelectView:UpdateButtonPanel( )

end

function ChariotSelectView:Equiped( vid,armyId )
    if armyId ~= 0 then
        MessageInfo.ShowMsgError("chariot_select_equip_error_tip")
        return
    end
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            MessageInfo.ShowMsgError("equipment_dress_success")
            PageMgr.CloseView()
        else
            print(recv_data.data.msg)
        end
    end

    local ret = Network.Send_A("chariot@loadChariot",{["vid"] = vid,["armyId"] = self.armyId},recv)
    if ret == -1 then
    end
end

function ChariotSelectView:UnEquiped( vid,armyId )
    if armyId == 0 then
        MessageInfo.ShowMsgError("chariot_select_off_error_tip")
        return
    end
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            MessageInfo.ShowMsgError("chariot_select_off_tip")
            PageMgr.CloseView()
        else
            print(recv_data.data.msg)
        end
    end

    local ret = Network.Send_A("chariot@unloadChariot",{["vid"] = vid,["armyId"] = self.armyId},recv)
    if ret == -1 then
    end
end

function ChariotSelectView:Show( event )
    local index = event:GetData_int() + 1
    self.selects[1] = index - 1
    self.selects[2] = index
    self.selects[3] = index + 1
    self:UpdateButtonPanel()
end

function ChariotSelectView:GetEquipBtn()
    local box_item = self.box:GetItemControl(0)
    if box_item ~= nil then
        return wolf.UnitUIMgr:GetUINode(box_item, "panel_btn1/btn_equip/btn")
    else
        return nil
    end
end

function ChariotSelectView:SwitchChariot(to_armyId)
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            MessageInfo.ShowMsgError("chariot_switch_tip")
            PageMgr.CloseView()
        else
            print(recv_data.data.msg)
        end
    end
    Network.Send_A("chariot@exchangeChariot",{["armyFromId"] = self.armyId, ["armyToId"] = to_armyId},recv)
end

return ChariotSelectView