local FinalGodGeneralsEnterView = class("FinalGodGeneralsEnterView")

function FinalGodGeneralsEnterView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/god_generals.layout")
    self.panel_rule     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_rule")
    self.panel_hero     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_hero")
    self.panel_enter    = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_enter")
    if FinalGodGeneralsMgr.view_type == FinalGodGeneralsMgr.EnterViewType.Exchange then
        self.panel_task = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_exchange_task_final_god")
    else
        self.panel_task = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_task_platinum")

        local panel_inherit_bg = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_exchange_bg")
        panel_inherit_bg:Show()

        local left = wolf.UnitUIMgr:GetUINode(panel_inherit_bg, "img_left_win")
        left:SetImageFileInfo("Data/Art/UI_new/ui_final_god_general.plist")
        left:SetImageInfo("final_shenjiang_fazhen_chibang")

        local right = wolf.UnitUIMgr:GetUINode(panel_inherit_bg, "img_right_win")
        right:SetImageFileInfo("Data/Art/UI_new/ui_final_god_general.plist")
        right:SetImageInfo("final_shenjiang_fazhen_chibang")
    end

    local img = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img")
    img:SetImageFileInfo("Data/Art/UI_new/ui_final_god_general.plist")
    img:SetImageInfo("final_shenjiang_fazhen")
    wolf.UnitUIMgr:GetUINode(img, "img"):SetImageFileInfo("Data/Art/UI_new/ui_final_god_general.plist")
    wolf.UnitUIMgr:GetUINode(img, "img"):SetImageInfo("final_shenjiang_fazhen_bk")

    self.panel_hero     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_hero")
    self.is_voice_to_cancel = false
    self.select_idx     = -1
    self.clip_hero      = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/clip_hero")
    self.hero           = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/clip_hero/hero")
    self.panel_btn      = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_btn")
    local switch        = wolf.UnitUIMgr:GetUINode(self.panel_enter, "switch")
    UIbtn.MakeBtn(switch, "town_hall_info_8", function ( ... )
        FinalGodGeneralsMgr.TryToGetTask( self.select_idx )
    end)

    local btn = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_info/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local data = FinalGodGeneralsMgr.GetDataByIdx( self.select_idx)
        PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(data.champ_id))
    end)

    self.box_hero = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_box/box")
    self.init_idx = 1
    self.box_hero:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:UpdateHeroItems(event)
    end)

    local img_halo = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/img_halo")
    img_halo:SetImageFileInfo("Data/Art/UI_new/ui_final_god_general.plist")
    img_halo:SetImageInfo("final_shenjiang_fazhen")
    local size = img_halo:GetSize()
    local pos = img_halo:GetLocalPos()
    img_halo:SetAnchorPoint(cc.p(0.5,0.5))
    img_halo:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))

    local img_pattern = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/img_pattern")
    local size = img_pattern:GetSize()
    local pos = img_pattern:GetLocalPos()
    img_pattern:SetAnchorPoint(cc.p(0.5,0.5))
    img_pattern:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))

    self.Layout_back = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_back")
    local btn_back = wolf.UnitUIMgr:GetUINode(self.Layout_back, "btn_back")
    btn_back:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        FinalGodGeneralsMgr.LoadViewInfo()
    end)
    self.Layout_back:Hide()
end

function FinalGodGeneralsEnterView:Over()
    UICreature.Release("FinalGodGeneralsEnterView")
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function FinalGodGeneralsEnterView:ShowEnterView(datas)
    self.panel_enter:Show()
    self.init_idx = -1
    self.Layout_back:Hide()
    self.panel_task:Hide()

    self.store_lv = datas.playerGodlikeHeroStoreLv
    local lock_info = -1

    for i=1,#datas.godlikeHeroStoreInfoList do
        lock_info = datas.godlikeHeroStoreInfoList[i]
        if lock_info.godlikeHeroStoreLv > datas.playerGodlikeHeroStoreLv then
            break
        end
        lock_info = nil
    end
    local label_tip = wolf.UnitUIMgr:GetUINode(self.panel_enter, "label_tip")
    if not lock_info then
        label_tip:Hide()
    else
        label_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("final_god_generals_exchange_tips"),lock_info.nextLvGodlikeHeroNum,lock_info.godlikeHeroStoreLv))
        label_tip:Show()
    end

    self.box_hero:SetItemNum(#datas.hero_infos + 4)
    if self.select_idx > 0 then
        self:SelectHeroTab(self.select_idx)
        self.box_hero:SetFirstItem(self.select_idx-1)
    elseif self.init_idx > 0 then
        self:SelectHeroTab(self.init_idx)
        self.box_hero:SetFirstItem(self.init_idx-1)
    else
        self:SelectHeroTab(1)
        self.box_hero:SetFirstItem(self.init_idx-1)
    end
    self:PlayRoateAction()
end

function FinalGodGeneralsEnterView:SetHeroCreature( hero_def )
    local champId = hero_def.champ_id
    if champId == nil then
        self.hero:Hide()
        return
    end
    self.hero:Show()
    UICreature.Set("FinalGodGeneralsEnterView", self.hero, false, champId, HeroConfig.TARGET.FinalGod, true, cc.p(0,0))

    local panel_skill = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_skill")
    for i=1,3 do
        local skill_def = hero_def.skill_array[i]
        local skill = wolf.UnitUIMgr:GetUINode(panel_skill, "skill"..i)
        local data  = UIicon.SoliderSkillData(skill_def)
        data.usename = true
        data.quality = 7
        data.level = 0
        UIicon.SetItem(skill, data)
    end
end

function FinalGodGeneralsEnterView:PlaySwitchHerosAnimation(  )
    local pos = self.clip_hero:GetLocalPos()
    local _scale = self.clip_hero:GetLocalScale().x
    local size = self.clip_hero:GetSize()
    local scale = 3  --英雄放大的比率
    local min_duration = 0.23 --英雄缩小到最小的时间
    local min_sacle = _scale * 0.9  --英雄缩小的比率
    local mid_duration = 0.03 --英雄缩小到放大的时间
    local mid_sacle = _scale * 1.1  --英雄缩小到放大的比率
    local reverse_duration = 0.03 --英雄还原成正常比率的时间

    self.clip_hero:SetLocalPos(self:GetScalePos(self.clip_hero,scale))
    self.clip_hero:SetLocalScale(scale)

    local function Reverse(  )
        MainUI.MoveTo(self.clip_hero,pos,reverse_duration,nil,_scale)
    end
    local function Mid( ... )
        MainUI.MoveTo(self.clip_hero,self:GetScalePos(self.clip_hero,mid_sacle),reverse_duration,Reverse,mid_sacle)
    end

    MainUI.MoveTo(self.clip_hero,self:GetScalePos(self.clip_hero,min_sacle),min_duration,Mid,min_sacle)

    local mask = wolf.UnitUIMgr:GetUINode(self.panel_enter, "mask")
    mask:Show()
    local function HideMask( )
        mask:Hide()
    end

    local function ShowExpansion(  )
        local img_expansion =  wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/img_expansion")
        UIHelper.RunImageDB(img_expansion,HideMask)
    end
    ShowExpansion()

    local img_cohesion =  wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/img_cohesion")
    UIHelper.RunImageDB(img_cohesion)
    self:BoxAction()
end

function FinalGodGeneralsEnterView:GetScalePos( node,scale )
    local cur_pos = node:GetLocalPos()
    local _scale = node:GetLocalScale().x
    local size = node:GetSize()
    local pos = cc.p(cur_pos.x + size.x * (_scale / 2) - size.x * scale / 2,cur_pos.y + size.y * (_scale / 2) - size.y * scale / 2)
    return pos
end

function FinalGodGeneralsEnterView:BoxAction( )
    local item = self.box_hero:GetItemControl(self.select_idx - 1)
    local con_status = wolf.UnitUIMgr:GetUINode(item, "con_status")
    local ui = con_status:GetControlByIndex(1)
    local pos = ui:GetLocalPos()
    local offset = 15
    local weaken = 0.3
    local moveLeft = nil
    local moveRight = nil

    moveLeft = function ( ... )
        offset = offset * weaken
        local cb = moveRight
        if ui:GetLocalPos().x <= pos.x then
            offset = 0
            cb = nil
        end

        MainUI.MoveTo(ui,cc.p(pos.x - offset,pos.y),0.15,cb)
    end

    moveRight = function ( ... )
        offset = offset * weaken
        local cb = moveLeft
        if ui:GetLocalPos().x >= pos.x then
            offset = 0
            cb = nil
        end
        MainUI.MoveTo(ui,cc.p(pos.x + offset,pos.y),0.15,cb)
    end

    self.reset_tab_act = function ( ... )
        ui:RemoveAllAction()
        ui:SetLocalPos(pos)
    end

    MainUI.MoveTo(ui,cc.p(pos.x - offset,pos.y),0.15,moveRight)
end

function FinalGodGeneralsEnterView:PlayRoateAction(  )
    local img_halo = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/img_halo")
    img_halo:RemoveAllAction()

    local rotate = wolf.DoRotateBy:Create(40, 360)
    local action = wolf.DoRepeatForever:Create(rotate)
    img_halo:RunAction(action)

    local img_pattern = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/img_pattern")
    img_pattern:RemoveAllAction()

    local rotate = wolf.DoRotateBy:Create(180, -360)
    local action = wolf.DoRepeatForever:Create(rotate)
    img_pattern:RunAction(action)
end

function FinalGodGeneralsEnterView:UpdateHeroItems(evt)
    local objectData = evt:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()
    local data = FinalGodGeneralsMgr.GetDataByIdx( index  )

    local btn_click = wolf.UnitUIMgr:GetUINode(item, "btn_click")
    btn_click:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if not data  then
            return
        end
        self:SelectHeroTab(index, true)
    end)

    local con_status = wolf.UnitUIMgr:GetUINode(item, "con_status")
    for i=1,2 do
        local control = con_status:GetControlByIndex(i - 1)
        local label_has = wolf.UnitUIMgr:GetUINode(control, "label_has")
        label_has:Hide()
        local panel_limit = wolf.UnitUIMgr:GetUINode(control, "panel_limit")
        panel_limit:Hide()

        local frame = wolf.UnitUIMgr:GetUINode(control, "frame")
        frame:Hide()
        
        local panel_name = wolf.UnitUIMgr:GetUINode(control, "panel_name")
        panel_name:Hide()

        local img_red = wolf.UnitUIMgr:GetUINode(control, "img_red")
        img_red:Hide()

        local pic = wolf.UnitUIMgr:GetUINode(control, "pic")
        pic:Hide()
    end

    if data then
        for i=1,2 do
            local control = con_status:GetControlByIndex(i - 1)
            local label_has = wolf.UnitUIMgr:GetUINode(control, "label_has")
            if data.recruit then
                label_has:SetTextStr("soldier_recruit_also")
                label_has:SetTextTemplate("new_touxiang_tishi")
                label_has:Show()
            elseif data.doSomething then
                label_has:SetTextStr("final_god_generals_recruiting_tip")
                label_has:SetTextTemplate("new_zhanli")
                label_has:Show()
            end
            if not data.open then
                local panel_limit = wolf.UnitUIMgr:GetUINode(control, "panel_limit")
                local label_limit = wolf.UnitUIMgr:GetUINode(panel_limit, "label_limit")
                label_limit:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("final_god_generals_exchange_limit"),data.lock_lv))
                label_limit:SetLocalPos(cc.p(label_limit:GetLocalPos().x,36))
                local label_name = wolf.UnitUIMgr:GetUINode(panel_limit, "label_name")
                label_name:SetTextStr(data.name)
                panel_limit:Show()
                label_has:Hide()
            else
                local panel_name = wolf.UnitUIMgr:GetUINode(control, "panel_name")
                local lbl_name = wolf.UnitUIMgr:GetUINode(panel_name, "lbl_name")
                lbl_name:SetTextStr(data.name)
                panel_name:Show()
                local frame = wolf.UnitUIMgr:GetUINode(control, "frame")
                frame:Show()
                local pic = wolf.UnitUIMgr:GetUINode(control, "pic")
                pic:SetImageInfo(data.pic)
                local scale = cc.p(1,1)
                if i == 1 then
                    scale = cc.p(1,1)
                    pic:SetLocalPos(cc.p(pic:GetLocalPos().x,6))
                end
                pic:SetLocalScale(scale)
                pic:Show()
            end
        end
    else
        for i=1,2 do
            local control = con_status:GetControlByIndex(i - 1)
            local panel_limit = wolf.UnitUIMgr:GetUINode(control, "panel_limit")
            local label_limit = wolf.UnitUIMgr:GetUINode(panel_limit, "label_limit")
            label_limit:SetTextStr("item_access_no_open")
            local label_name = wolf.UnitUIMgr:GetUINode(panel_limit, "label_name")
            label_name:SetTextStr(" ")
            label_limit:SetLocalPos(cc.p(label_limit:GetLocalPos().x,8))
            panel_limit:Show()
        end
    end

    if self.select_idx == index then
        con_status:SetIndex(1)
    else
        con_status:SetIndex(0)
    end
end

function FinalGodGeneralsEnterView:SelectHeroTab( idx,animate )
    if (self.select_idx and self.select_idx == idx) or not idx then
        return
    end

    if self.select_idx and self.select_idx > -1 then
        local item = self.box_hero:GetItemControl(self.select_idx - 1)
        local con_status = wolf.UnitUIMgr:GetUINode(item, "con_status")
        con_status:SetIndex(0)
    end
    self.select_idx = idx
    local item = self.box_hero:GetItemControl(idx - 1)
    local con_status = wolf.UnitUIMgr:GetUINode(item, "con_status")
    con_status:SetIndex(1)

    local data = FinalGodGeneralsMgr.GetDataByIdx( idx  )
    self:SetHeroCreature(data)

    if self.reset_tab_act then
        self.reset_tab_act()
    end

    if animate then
        self:PlaySwitchHerosAnimation()
    end
end

function FinalGodGeneralsEnterView:ShowTaskView()
    self.panel_enter:Hide()
    self.panel_task:Show()
    self.Layout_back:Show()
end

return FinalGodGeneralsEnterView