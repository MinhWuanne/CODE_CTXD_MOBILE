local ChariotDevelopUpStarView = class("ChariotDevelopUpStarView")

function ChariotDevelopUpStarView:ctor( ui )
    self.ui = ui
    self.panel_tip      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tip")
    self.panel_cur      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_change/panel_cur")
    self.panel_next     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_change/panel_next")
    self.panel_cost     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cost")
    self.label_cost     = wolf.UnitUIMgr:GetUINode(self.ui, "label_cost")
    self.panel_change   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_change")
    self.matter         = wolf.UnitUIMgr:GetUINode(self.ui, "matter")
    self.matter:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.panel_tip:Hide()
        self.matter:Hide()
    end)
    self.panel_info = wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")
    local btn_help          = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tip/panel_attr/btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowTip()
    end)
    self.matter:Hide()
    self.panel_select_chariot = wolf.UnitUIMgr:GetUINode(self.ui, "panel_select_chariot")
    self.cost_box = wolf.UnitUIMgr:GetUINode(self.panel_cost, "box")
    self.cost_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowCostItem(event)
    end)
end

function ChariotDevelopUpStarView:Destory( )

end

function ChariotDevelopUpStarView:Start( viewDatas )
    -- self:UpdateChariot()
    self.viewDatas = viewDatas
    self:UpdateCost(viewDatas)
    self:UpdateStarPanel(viewDatas)
    self:UpdateTip(viewDatas)
    self:TransformMaxDef(viewDatas)
end

function ChariotDevelopUpStarView:Over(  )
    -- body
end

function ChariotDevelopUpStarView:UpdateChariot(  )
    local pic = ChariotDevelopMgr.view.cur_chariot_info.pic
    local cur = ChariotDevelopMgr.view.cur_chariot_info.star
    local next = cur + 1

    local img_juexing = wolf.UnitUIMgr:GetUINode(self.panel_cur, "img_juexing")
    if cur > 0 then
        img_juexing:SetUIState(true)
    else
        img_juexing:SetUIState(false)
    end
    -- self:UpdateStar(panel_star,cur)

    local img_chariot = wolf.UnitUIMgr:GetUINode(self.panel_cur, "img_chariot")
    Utils.SetChariotBigModeByName( img_chariot,pic )

    local img_juexing = wolf.UnitUIMgr:GetUINode(self.panel_next, "img_juexing")
    -- self:UpdateStar(panel_star,next)
    if next > 0 then
        img_juexing:SetUIState(true)
    else
        img_juexing:SetUIState(false)
    end

    local img_chariot = wolf.UnitUIMgr:GetUINode(self.panel_next, "img_chariot")
    Utils.SetChariotBigModeByName( img_chariot,pic )
end


function ChariotDevelopUpStarView:UpdateTip( info,limit_star )
    print("UpdateTip")
    -- local _info = clone(info)
    print(info)
    local btn = wolf.UnitUIMgr:GetUINode(self.panel_tip, "img_bg1/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.panel_tip:Hide()
        self.matter:Hide()
    end)

    local atts = info.current
    atts = atts.attribute
    local attrs = {cur = {att = "0",def = "0",maxHp = "0"}}
    local infos = string.split(atts,";") or {}

    for i=1,#infos do
        if infos[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(infos[i])
        attrs.cur[attribute_def.attribute_type] = attribute_def:GetValueString()
    end

    local cur = attrs.cur

    atts = info.next or atts
    atts = atts.attribute
    local attrs = {cur = {att = "0",def = "0",maxHp = "0"}}
    local infos = string.split(atts,";") or {}

    for i=1,#infos do
        if infos[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(infos[i])
        attrs.cur[attribute_def.attribute_type] = attribute_def:GetValueString()
    end
    
    local next = attrs.cur

    local panel_attr_name = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_attr/panel_name")
    local panel_attr_num = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_attr/panel_val_bf")
    local panel_attr_next_num = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_attr/panel_val_af")
    panel_attr_name:Show()
    local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["hp"] = "maxHp"}
    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "panel_"..v.."/img_icon"):SetImageInfo("common_icon_" .. v)
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "panel_"..v.."/lbl_attr"):SetTextStr("san_slg_attribute_"..v)
        -- wolf.UnitUIMgr:GetUINode(panel_attr_name, "panel_att"..v.."/img_icon"):SetImageInfo("common_icon_" .. v)
    end

    -- local panel_star = wolf.UnitUIMgr:GetUINode(panel_attr_num, "panel_star")
    local label_att = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_att")
    local label_hp = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_hp")
    local label_def = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_def")
    
    -- Utils.ShowStar(panel_star, self.heroDef.star, false)
    label_att:SetTextStr(cur.att)
    label_hp:SetTextStr(cur.maxHp)
    -- label_aptitude:SetTextStr(Utils.GetAptitudeString(self.heroDef.aptitude))
    label_def:SetTextStr(cur.def)

    local label_att = wolf.UnitUIMgr:GetUINode(panel_attr_next_num, "lbl_att")
    local label_hp = wolf.UnitUIMgr:GetUINode(panel_attr_next_num, "lbl_hp")
    local label_def = wolf.UnitUIMgr:GetUINode(panel_attr_next_num, "lbl_def")
    
    -- Utils.ShowStar(panel_star, self.heroDef.star, false)
    label_att:SetTextStr(next.att)
    label_hp:SetTextStr(next.maxHp)
    -- label_aptitude:SetTextStr(Utils.GetAptitudeString(self.heroDef.aptitude))
    label_def:SetTextStr(next.def)

    local panel_skill = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_skill")
    local label_none_skill = wolf.UnitUIMgr:GetUINode(self.panel_tip, "label_none_skill")
    label_none_skill:Hide()
    if not info.skillInfo then
        panel_skill:Hide()
        label_none_skill:Show()
        return
    end
    info.level = info.level or 0
    panel_skill:Show()
    local skill_icon = wolf.UnitUIMgr:GetUINode(panel_skill, "skill_icon")
    local skill_data = UIicon.ChariotSkillItemData(info.skillInfo)
    skill_data.tip = true
    skill_data.sign = 0
    skill_data.skill_lv = info.level
    if limit_star and ChariotDevelopMgr.view.cur_chariot_info.star == limit_star - 1 then
        skill_data.skill_lv = info.level + 1
    end

    UIicon.SetItem(skill_icon,skill_data)
    local rich_name_bef = wolf.UnitUIMgr:GetUINode(panel_skill, "rich_name_bef")
    local rich_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_skill"),skill_data.name,info.level)
    rich_str = Utils.GenerateHtmlStr({rich_str, "new_" .. Utils.GetColorByAptitude(skill_data.quality), 20})
    rich_name_bef:SetTextStr(rich_str)

    local rich_name_bef = wolf.UnitUIMgr:GetUINode(panel_skill, "rich_name_bef")
    local rich_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_skill"),skill_data.name,info.level)
    rich_str = Utils.GenerateHtmlStr({rich_str, "new_" .. Utils.GetColorByAptitude(skill_data.quality), 20})
    rich_name_bef:SetTextStr(rich_str)

    local rich_name_aft = wolf.UnitUIMgr:GetUINode(panel_skill, "rich_name_aft")
    rich_str = string.format(wolf.TranslateMgr:GetInstance():GetText("arena_fight_duanwei_lv"),info.level + 1)
    rich_str = Utils.GenerateHtmlStr({rich_str, "new_" .. Utils.GetColorByAptitude(skill_data.quality), 20})
    rich_name_aft:SetTextStr(rich_str)
end

function ChariotDevelopUpStarView:ShowChariotDatailView( info,is_hide,limit_star )
    if info.specialAdd then
        local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["maxHp"] = "maxHp"}
        local panel_attr_name = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_def/panel_name")
        local panel_attr_num = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_def/panel_val_af")

        local atts = info.specialAdd
        if atts == nil or string.len(atts) < 2 then
            return
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(atts)
        local value = attribute_def:GetValueString()
        local key = string.split(atts,",")
        key = key[1]
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "panel_att/img_icon"):SetImageInfo("common_icon_" .. _tAttrIcon[key])
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "panel_att/lbl_attr"):SetTextStr("san_slg_attribute_".._tAttrIcon[key])

        local label_value = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_att")
        label_value:SetTextStr(value)

        local title = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_ext_title"),info.name)
        local label_title = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_def/label_title")
        label_title:SetTextStr(title)
        local rich_title = wolf.UnitUIMgr:GetUINode(self.panel_tip, "img_bg1/rich_title")
        title = Utils.GenerateHtmlStr({title, "new_ts1", 24})
        if limit_star then
            title = title .. Utils.GenerateHtmlStr({"(" .. string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_star_limit"),limit_star) .. ")", "new_ts4", 24})
        end
        rich_title:SetTextStr(title)
        local refresh_data = self.viewDatas
        refresh_data.skillInfo = info.skillInfo
        if limit_star and is_hide then
            refresh_data = {current = info,skillInfo = info.skillInfo}
        end
        refresh_data.level = info.level
        self:UpdateTip(refresh_data,limit_star)
    end

    local panel_val_af  = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_attr/panel_val_af")
    local img_arrow1    = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_attr/img_arrow1")
    local img_arrow2    = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_attr/img_arrow2")
    local img_arrow3    = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_attr/img_arrow3")
    local rich_name_aft = wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_skill/rich_name_aft")
    if is_hide then
        panel_val_af:Hide()
        img_arrow1:Hide()
        img_arrow2:Hide()
        img_arrow3:Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_skill/img_arrow1"):Hide()
        rich_name_aft:Hide()
    else
        panel_val_af:Show()
        img_arrow1:Show()
        img_arrow2:Show()
        img_arrow3:Show()
        wolf.UnitUIMgr:GetUINode(self.panel_tip, "panel_skill/img_arrow1"):Show()
        rich_name_aft:Show()
    end

    self.panel_tip:Show()
    self.matter:Show()
end

function ChariotDevelopUpStarView:UpdateCost( info )
    if not info.hasItem[1] or not info.cost[1] or ChariotDevelopMgr.view.cur_chariot_info.star == SanChariotStarLimit then
        self.panel_cost:Hide()
        self.label_cost:Show()
        return
    end
    self.cost_info = info
    local lbl_limit = wolf.UnitUIMgr:GetUINode(self.panel_cost, "lbl_limit")
    lbl_limit:Hide()

    local lbl_cost = wolf.UnitUIMgr:GetUINode(self.panel_cost, "lbl_cost")
    lbl_cost:Hide()

    local img_coin = wolf.UnitUIMgr:GetUINode(self.panel_cost, "img_coin")
    img_coin:Hide()

    local btn_upqual = wolf.UnitUIMgr:GetUINode(self.panel_cost, "btn_upqual")
    UIbtn.MakeBtn(btn_upqual, "chariot_develop_upstar_title", function()
        if self.cost_limit_data then
            -- MessageInfo.ShowMsgError("chariot_develop_limit_tip")
            ChariotDevelopMgr.OpenAccessView(self.cost_limit_data)
            -- PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, self.cost_limit_data))
            return
        end
        self.costChariots = self.costChariots or {}
        local _sel_ids = {}
        for i=1,#self.costChariots do
            _sel_ids[#_sel_ids + 1] = self.costChariots[i].chariotVid
        end
        local vids = table.concat(_sel_ids, ",")
        ChariotDevelopMgr.TryToUpStar(ChariotDevelopMgr.view.chariotVid,vids,function ( datas )
            if datas then
                self.costChariots = {}
                self.cost_limit_data = nil
            end
        end)
    end)
    local count = #info.cost + info.needChariotNum
    self.cost_limit_data = nil
    self.cost_box:SetItemNum(count)
    -- self:LayoutCostItem(count)

    self.panel_cost:Show()
    self.label_cost:Hide()
end

function ChariotDevelopUpStarView:ShowCostItem( event )
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local icon_daoju = wolf.UnitUIMgr:GetUINode(ui, "icon_daoju")
    local btn_item   = wolf.UnitUIMgr:GetUINode(ui, "btn_item")
    local data = self.cost_info.cost[index]
    local count = #self.cost_info.cost + self.cost_info.needChariotNum
    if data then
        data.hasNum =  self.cost_info.hasItem[index].num
        data = UIicon.ChariotDevelopImproveItemData(data)
        if data.need > data.num and not self.cost_limit_data then
            self.cost_limit_data = data
        end
        btn_item:Hide()
    else
        data = self.costChariots and self.costChariots[index - #self.cost_info.cost] or nil
        btn_item:Hide()
        if not data then
            data = {}
            data.type    = 0
            data.itemId  = 0
            data.name    = ""
            data.pic     = ""
            data.hasNum  = -1
            data.num     = -1
            data.quality = 1
            data         = UIicon.ChariotDevelopImproveItemData(data)
            data.usename = false
            btn_item:Show()
        else
            local type   = data.picType
            data         = UIicon.ChariotDevelopImproveItemData(data)
            data.need    = -1
            data.num     = -1
            data.type    = type
        end
    end 
    UIicon.SetItem(icon_daoju,data,function ( ... )
        if data.need ~= -1 then
            -- PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, data))
            ChariotDevelopMgr.OpenAccessView(data)
        else
            local function ConfirmSelect( selVids,datas )
                local temp = clone(self.delete_chariot)
                for i=1,#selVids do
                    local vid = selVids[i]
                    for i=1,#datas do
                        if datas[i].chariotVid == vid then
                            temp[#temp + 1] = datas[i]
                            break
                        end
                    end
                end
                self.costChariots = temp
                self:UpdateCost(self.cost_info)
            end
            local function OpenView( data )
                local _sel_ids = {}
                self.costChariots = self.costChariots or {}
                local sel_idx = index - count + #self.cost_info.cost
                self.delete_chariot = {}

                for i=1,#self.costChariots do
                    _sel_ids[#_sel_ids + 1] = self.costChariots[i].chariotVid
                    if i == sel_idx and sel_idx ~= 1 then
                        data = clone(data)
                        for k=1,#data do
                            local _data = data[k]
                            if _data.chariotVid == self.costChariots[i].chariotVid then
                                self.delete_chariot[#self.delete_chariot + 1] = _data
                                table.remove(data,k,_data)
                                break
                            end
                        end
                    end
                end
                PageMgr.OpenView("src.app.chariotDevelop.view.ChairotSelectView",{data,sel_idx,_sel_ids,ConfirmSelect," ",self.cost_info.needChariotNum},{self.panel_select_chariot})
            end
            ChariotDevelopMgr.TryToGetCostChariot(OpenView)
        end
   end)
    if data.need ~= -1 then
        local num = wolf.UnitUIMgr:GetUINode(icon_daoju, "item/common_item/btn/num")
        num:SetLocalScale(cc.p(1.3,1.3))
    end
    icon_daoju:Show()
end


function ChariotDevelopUpStarView:LayoutCostItem( count )
    local panal = self.panel_cost
    local item = wolf.UnitUIMgr:GetUINode(self.panel_cost, "icon_daoju1")
    local btn_item = nil
    local availableWidth = panal:GetSize().x
    local itemSize = item:GetSize()
    local interval = itemSize.x / 2
    local totalWidth = itemSize.x * count + interval * (count - 1)
    local posX = availableWidth / 2 - totalWidth / 2
    local pos = item:GetLocalPos()
    local _pos = nil
    local _size = nil
    for idx=1, 4 do
        item = wolf.UnitUIMgr:GetUINode(self.panel_cost, "icon_daoju"..idx)
        btn_item = wolf.UnitUIMgr:GetUINode(self.panel_cost, "btn_item_"..idx)
        _pos = btn_item:GetLocalPos()
        _size = btn_item:GetSize().x
        if idx <= count then
            posX = posX
            item:SetLocalPos(cc.p(posX,pos.y))
            item:Show()
            btn_item:SetLocalPos(cc.p(posX + itemSize.x / 2 - _size / 2,_pos.y))
            posX = posX + itemSize.x + interval
        else
            item:Hide()
        end
    end
end

function ChariotDevelopUpStarView:SetBtns( panel,left )
    local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
    local panel_btn_1 = wolf.UnitUIMgr:GetUINode(panel,"panel_btn_1")
    local panel_btn_2 = wolf.UnitUIMgr:GetUINode(panel,"panel_btn_2")
    local size = panel:GetSize()
    if vipLevel > 5 and left > 1 then
        panel_btn_1:SetLocalPos(cc.p(0,btn1:GetLocalPos().y))
        panel_btn_2:SetLocalPos(cc.p(size.x - panel_btn_2:GetSize().x, panel_btn_1:GetLocalPos().y))
        panel_btn_2:Show()
    else
        panel_btn_1:SetLocalPos(cc.p(size.x / 2 - panel_btn_1:GetSize().x / 2,panel_btn_1:GetLocalPos().y))
        panel_btn_2:Hide()
    end
    panel:Show()
end

function ChariotDevelopUpStarView:UpdateStarPanel( viewDatas )
    local star = ChariotDevelopMgr.view.cur_chariot_info.star
    local names = viewDatas.starName
    local con = wolf.UnitUIMgr:GetUINode(self.panel_change,"con")
    local panel = nil
    local count = nil
    if SanChariotStarLimit == 6 or ChariotDevelopMgr.view.cur_chariot_info.quality < 6 then
        con:SetIndex(0)
        count = 6
    else
        con:SetIndex(1)
        count = 10
    end
    panel = con:GetCurControl()
    for i=1,count do
        local panel_skill = wolf.UnitUIMgr:GetUINode(panel,"panel_skill"..i)
        panel_skill:Show()
        local img_star    = wolf.UnitUIMgr:GetUINode(panel_skill,"img_star")
        self:SetBlinkAction(img_star)
        local label_name  = wolf.UnitUIMgr:GetUINode(panel_skill,"label_name")
        local btn         = wolf.UnitUIMgr:GetUINode(panel_skill,"btn")
        local name        = nil
        local func        = nil
        local def_info    = {}
        for j=1,#names do
            if names[j].level == i then
                def_info = names[j]
                name = def_info.name
                break
            end
        end
        def_info = clone(def_info)
        if i > SanChariotStarLimit then
            panel_skill:Hide()
        elseif i > star then
            img_star:SetImageInfo("common_xing2")
                
            def_info.level = def_info.level

            if i == star + 1 then
                def_info.level = def_info.level - 1
                func = function ( ... )
                    self:ShowChariotDatailView(def_info,false,i)
                end
                self:SetBlinkAction(img_star,true)
            else
                func = function ( ... )
                    -- local msg = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_star_limit"),i)
                    -- MessageInfo.ShowMsgError(msg)
                    self:ShowChariotDatailView(def_info,true,i)
                end
            end
        else
            if i == star then
                self.name = def_info.name
            end
            img_star:SetImageInfo("common_xing1")

            func = function ( ... )
                print(i)
                print(def_info)
                self:ShowChariotDatailView(def_info,true)
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,func)
        label_name:SetTextStr(name)
        if not def_info.name or def_info.name:len() < 1 then
            panel_skill:Hide()
        end
    end
end

function ChariotDevelopUpStarView:SetBlinkAction( node,is_show )
    if is_show then
        local durtion = 0.6
        local fade_in = wolf.DoFadeOut:Create(durtion)
        local reverse = wolf.DoFadeIn:Create(durtion)
        local seq = wolf.DoSequence:Create(fade_in,reverse)
        local action = wolf.DoRepeatForever:Create(seq)
        node:RunAction(action)
    else
        node:RemoveAllAction()
        node:SetLocalAlpha(255)
    end
end

function ChariotDevelopUpStarView:TransformMaxDef( viewDatas )
    self.max_atts = {att = "0",def = "0",maxHp = "0"}

    local attrs = string.split(viewDatas.maxStarAdd,";") or {}
    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        self.max_atts[attribute_def.attribute_type] = attribute_def:GetValueString()
    end
end

function ChariotDevelopUpStarView:ShowTip( )
    PageMgr.OpenView("src.app.chariotDevelop.view.ChariotInfoAttrView",{self.max_atts,"chariot_develop_upstar_star_intro"},{self.panel_info})
end

function ChariotDevelopUpStarView:ClearDirty( )
    self.costChariots = {}
end

return ChariotDevelopUpStarView