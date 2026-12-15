local ChariotDevelopImproveView = class("ChariotDevelopImproveView")

function ChariotDevelopImproveView:ctor( ui )
	self.ui = ui
    self.panel_tip          = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tip")
    self.panel_master       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")
    self.panel_cost         = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cost")
    self.label_cost         = wolf.UnitUIMgr:GetUINode(self.ui, "label_cost")
    self.panel_title        = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")
    self.panel_attr         = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr")
    self.panel_info         = wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")
    local btn_help          = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btn/btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowTip()
    end)
end

function ChariotDevelopImproveView:Destory( )

end

function ChariotDevelopImproveView:Start( viewDatas )
    self:SetTip()
    self:SetMaster(viewDatas.magicWeapon,viewDatas.current.level)
    self:UpdateCost(viewDatas)
    self:UpdateTitle()
    self:UpdateAttr(viewDatas)
    self:TransformMaxDef(viewDatas)
end

function ChariotDevelopImproveView:SetTip( tip )
    -- body
end

function ChariotDevelopImproveView:SetMaster( info,lv )
    local btn_weapon = wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_weapon")
    btn_weapon:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       ChariotDevelopMgr.ShowMasterTipView(info,lv)
    end)
    self.panel_master:Show()
end

function ChariotDevelopImproveView:UpdateCost( info )
   if not info.hasItem[1] or not info.cost[1] then
        self.panel_cost:Hide()
        self.label_cost:Show()
        return
   end
   local lbl_limit = wolf.UnitUIMgr:GetUINode(self.panel_cost, "lbl_limit")
   lbl_limit:Hide()

   local lbl_cost = wolf.UnitUIMgr:GetUINode(self.panel_cost, "lbl_cost")
   lbl_cost:Hide()

   local img_coin = wolf.UnitUIMgr:GetUINode(self.panel_cost, "img_coin")
   img_coin:Hide()

   self.cost_limit_data = nil
   local btn_upqual = wolf.UnitUIMgr:GetUINode(self.panel_cost, "btn_upqual")
   UIbtn.MakeBtn(btn_upqual, "chariot_develop_improve_title", function()
        if self.cost_limit_data then
            -- MessageInfo.ShowMsgError("chariot_develop_limit_tip")
            ChariotDevelopMgr.OpenAccessView(self.cost_limit_data)
            return
        end
        ChariotDevelopMgr.TryToImprove(ChariotDevelopMgr.view.chariotVid,function ( datas )
            if datas then
                self.cost_limit_data = nil
            end
        end)
    end)

   local count = #info.cost
   for i=1,3 do
        local icon_daoju = wolf.UnitUIMgr:GetUINode(self.panel_cost, "icon_daoju"..i)
        local data = info.cost[i]
        if data then
            data.hasNum =  info.hasItem[i].num
            data = UIicon.ChariotDevelopImproveItemData(data)
            if data.need > data.num and not self.cost_limit_data then
                self.cost_limit_data = data
            end
            UIicon.SetItem(icon_daoju,data,function ( ... )
               ChariotDevelopMgr.OpenAccessView(data)
           end)
            local num = wolf.UnitUIMgr:GetUINode(icon_daoju, "item/common_item/btn/num")
            num:SetLocalScale(cc.p(1.3,1.3))
            icon_daoju:Show()
        else
            icon_daoju:Hide()
        end
   end

   self:LayoutCostItem(count)

   self.panel_cost:Show()
   self.label_cost:Hide()
end

function ChariotDevelopImproveView:LayoutCostItem( count )
    local panal = self.panel_cost
    local item = wolf.UnitUIMgr:GetUINode(self.panel_cost, "icon_daoju1")
    local img_effects = nil
    local availableWidth = panal:GetSize().x
    local itemSize = item:GetSize()
    local interval = itemSize.x / 2
    local totalWidth = itemSize.x * count + interval * (count - 1)
    local posX = availableWidth / 2 - totalWidth / 2
    local pos = item:GetLocalPos()
    for idx=1, 3 do
        item = wolf.UnitUIMgr:GetUINode(self.panel_cost, "icon_daoju"..idx)
        if idx <= count then
            posX = posX
            item:SetLocalPos(cc.p(posX,pos.y))
            item:Show()
            posX = posX + itemSize.x + interval
        else
            item:Hide()
        end
    end
end

function ChariotDevelopImproveView:UpdateTitle( )
    local name = ChariotDevelopMgr.view.cur_chariot_info.name
    local cur = ChariotDevelopMgr.view.cur_chariot_info.lv
    local rich_name_bef = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cur/rich_name")
    local texts = nil
    local temp = "new_" .. Utils.GetColorByAptitude(ChariotDevelopMgr.view.cur_chariot_info.quality).."2"
    if cur == 0 then
        texts = Utils.GenerateHtmlStr({name, temp, 26})
    else
        texts = Utils.GenerateHtmlStr({name .. "+" .. cur, temp, 26})
    end
    rich_name_bef:SetTextStr(texts)

    local rich_name_aft = wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/rich_name")
    local texts = Utils.GenerateHtmlStr({name .. "+" .. (cur + 1), temp, 26})
    rich_name_aft:SetTextStr(texts)
end

function ChariotDevelopImproveView:UpdateAttr( info )
    if not info then
        return
    end

    local datas = {cur = {att = "0",def = "0",maxHp = "0"}, next = {att = "0",def = "0",maxHp = "0"}}
    local attrs = string.split(info.current.attribute,";") or {}
    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        datas.cur[attribute_def.attribute_type] = attribute_def:GetValueString()
    end

    info.next = info.next or info.current
    local attrs = string.split(info.next.attribute,";") or {}

    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        datas.next[attribute_def.attribute_type] = attribute_def:GetValueString()
    end

    local panel_name = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cur/panel_name")
    local attr = {"att", "def", "maxHp"}
    local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["hp"] = "maxHp"}
    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_name, "panel_"..v.."/img_icon"):SetImageInfo("common_icon_" .. v)
        wolf.UnitUIMgr:GetUINode(panel_name, "panel_"..v.."/lbl_attr"):SetTextStr("san_slg_attribute_"..v)
    end

    local panel_val = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cur/panel_val_bf")
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_att"):SetTextStr(datas.cur.att)
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_def"):SetTextStr(datas.cur.def)
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_hp"):SetTextStr(datas.cur.maxHp)


    local panel_name = wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/panel_name")
    local attr = {"att", "def", "maxHp"}
    local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["hp"] = "maxHp"}
    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_name, "panel_"..v.."/img_icon"):SetImageInfo("common_icon_" .. v)
        wolf.UnitUIMgr:GetUINode(panel_name, "panel_"..v.."/lbl_attr"):SetTextStr("san_slg_attribute_"..v)
    end

    if info.next == info.current then
        wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/label_max_tip"):Show()

        wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/panel_val_bf"):Hide()
        wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/rich_name"):Hide()
        wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/panel_name"):Hide()
    else
        wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/label_max_tip"):Hide()

        wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/rich_name"):Show()
        wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/panel_name"):Show()

        local panel_val = wolf.UnitUIMgr:GetUINode(self.ui, "panel_next/panel_val_bf")
        panel_val:Show()
        wolf.UnitUIMgr:GetUINode(panel_val, "lbl_att"):SetTextStr(datas.next.att)
        wolf.UnitUIMgr:GetUINode(panel_val, "lbl_def"):SetTextStr(datas.next.def)
        wolf.UnitUIMgr:GetUINode(panel_val, "lbl_hp"):SetTextStr(datas.next.maxHp)
    end

end

function ChariotDevelopImproveView:Over(  )
    -- body
end

function ChariotDevelopImproveView:ShowTipsByStatue( statue,diamonds,extern,times )
    -- self:HideRewards()
    local func = nil
    local tips  = nil
    local extern_tips = nil
    local btnStr = nil
    local idx = WorkShopMgr.GetCastIdx()
    if statue == 2 then
        tips = Utils.GenerateHtmlStr({"sacrifice_tip_charge", "new_common", 35})
        btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_charge")
        PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tips))
    elseif statue == 1 then
        local cost = diamonds
        btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_ok")
        func = function ( ... )
            WorkShopMgr.SetDefaultBuyType(true)
            WorkShopMgr.TryToCasting(idx,times)

            -- 引导强制关闭
            if GuideMgr.curpid == GuideRes.JsClick or GuideMgr.curpid == GuideRes.JsComfirm then
                GuideMgr.CheckClose(true)
            end
        end
        tips = Common.DialogBox_Str(
                "chariot_cast_tip_front", 
                Common.DialogBox_pic(12, cost))
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("  ", tips, nil--[[txt2]], btnStr, func))
    else
        local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
        btnStr = wolf.TranslateMgr:GetInstance():GetText("sacrifice_show_vip")
        func = function (  )
            wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
                PageMgr.OpenMgr("ChargeMgr",{ChargeMgr.types.Vip})
            end, 0.25, true)
            -- self:HideTips()
        end
        local titles = {"chariot_cast_normal_title","chariot_cast_supper_title"}
        if vipLevel < 7 then

            local title = titles[idx]

            tips = Utils.GenerateHtmlStr(
                {"chariot_cast_vip_tip_1","new_common",25},
                {"chariot_cast_vip","new_ts4",25},
                {tostring(vipLevel), "new_ts4", 25},
                {"，"..wolf.TranslateMgr:GetInstance():GetText(title), "new_common", 25},
                {"chariot_cast_vip_tip_2", "new_common", 25},
                {tostring(extern.cur), "new_ts4", 25},
                {"sacrifice_vip_tip_3", "new_common", 25}
            )

            extern_tips = Utils.GenerateHtmlStr(
                {"chariot_cast_vip_tip_4", "new_common", 25},
                {"chariot_cast_vip", "new_ts2", 25},
                {tostring(vipLevel + 1), "new_ts2", 25},
                {"chariot_cast_vip_tip_5", "new_common", 25},
                {tostring(extern.next),"new_ts2", 25},
                {"chariot_cast_vip_tip_3", "new_common", 25}
                )
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack(title, tips, extern_tips--[[txt2]], btnStr, func))
        else
            tips = Utils.GenerateHtmlStr(
                {title, "new_common", 35},
                {"sacrifice_vip_limit_tip", "new_common", 35}
                )
            btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_ok")
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("  ", tips, nil--[[txt2]]))
        end
    end
end

function ChariotDevelopImproveView:TransformMaxDef( viewDatas )
    self.max_atts = {att = "0",def = "0",maxHp = "0"}

    local attrs = string.split(viewDatas.maxLvAdd,";") or {}
    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        self.max_atts[attribute_def.attribute_type] = attribute_def:GetValueString()
    end
end

function ChariotDevelopImproveView:ShowTip( )
    PageMgr.OpenView("src.app.chariotDevelop.view.ChariotInfoAttrView",{self.max_atts,"chariot_develop_improve_star_intro"},{self.panel_info})
end

function ChariotDevelopImproveView:ShowChariotDatailView( ... )
    -- body
end

function ChariotDevelopImproveView:ClearDirty( )
    -- body
end

return ChariotDevelopImproveView