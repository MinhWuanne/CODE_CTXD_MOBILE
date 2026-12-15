local VIEWTAG = {ENTER = 1,TASK = 2}
local function fill( target,sign_texts,text_item )
    local texts = ""
    local pos_s,pos_e = string.find(target,sign_texts)
    local pos_f = 0
    while pos_s do
        texts = texts..string.sub(target,pos_f,pos_s - 1)
        texts = texts..text_item
        pos_f = pos_e + 1
        pos_s,pos_e = string.find(target,sign_texts,pos_f)
    end
    texts = texts..string.sub(target,pos_f)
    return texts
end

local changeAnchorPointToCenter = nil
changeAnchorPointToCenter = function ( ui,size,p_size )
    local _size = size
    if not size then
        local pos = ui:GetLocalPos()
        pos.x = pos.x - p_size.x / 2
        pos.y = pos.y - p_size.y / 2
        if ui.GetSize then
           size = ui:GetSize()
        else
           size = ui:GetContentSize()
        end
        ui:SetLocalPos(cc.p(pos))
    end

    local count = ui:GetChildNum()
    local child = nil

    if _size then
        for i=1,count do
            child = ui:GetChildAt(i - 1)
            changeAnchorPointToCenter(child,nil,size)
        end
    end
end

local GeneralsConversionDarkgoldView = class("GeneralsConversionDarkgoldView")

function GeneralsConversionDarkgoldView:ctor(type)
    --print( "GeneralsConversionDarkgoldView:ctor" )
    --pprint( type  )
    self.sign_str       = "red"
    local task_ui_name = "Layout/panel_task"
    if type == GeneralsEnterMgr.EnterType.Gold then
        self.sign_str = "god"
    elseif type == GeneralsEnterMgr.EnterType.Platinum then
        self.sign_str = "platinum"
        task_ui_name = "Layout/panel_task_platinum"
    elseif type == GeneralsEnterMgr.EnterType.Platinum1 then
        self.sign_str = "god"                                       --任务
                            
    end
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/god_generals.layout")
    self.panel_task     = wolf.UnitUIMgr:GetUINode(self.ui, task_ui_name)
    self.panel_rule     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_rule")
    self.panel_enter    = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_enter")
    self.panel_hero     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_hero")
    local panel_exchange_bg = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_exchange_bg")
    panel_exchange_bg:Show()
    self.select_idx     = -1
    self.offset         = require("src.app.generalsConversionDarkgold.data.GeneralsConversionDarkgoldOffsets")   --kzp
    self.clip_hero      = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/clip_hero")
    self.hero           = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/clip_hero/hero")
    self.panel_btn      = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_btn")
    local switch        = wolf.UnitUIMgr:GetUINode(self.panel_enter, "switch")
    UIbtn.MakeBtn(switch, "town_hall_info_8", function ( ... )
        local data = GeneralsConversionDarkgoldMgr.GetDataByIdx( self.select_idx)
        if not data.open then
            MessageInfo.ShowMsgError("newplatinum_generals_exchange_error_tip5") -- 暗金将阁等级不足!
            return
        end
        if data.recruit then
            MessageInfo.ShowMsgError("red_generals_btn_tip")    --该武将已招募
            return
        end
        --print( "------------------------touch GeneralsConversionDarkgoldMgr 兑换" )
        GeneralsConversionDarkgoldMgr.TryToGetTask( data.champ_id,data )
    end)

    local btn = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_info/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local data = GeneralsConversionDarkgoldMgr.GetDataByIdx( self.select_idx)
        PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(data.champ_id))
    end)

    --
    self.box_task = wolf.UnitUIMgr:GetUINode(self.panel_task, "box_task")
    self.box_task:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:SetTaskItem(evt) end)
    local o_pos = {}
    self.box_hero = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_box/box")
    self.init_idx = 1
    local function PanelShow( evt )
        print("PanelShow")
        local objectData = evt:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()
        local data = GeneralsConversionDarkgoldMgr.GetDataByIdx( index  )
        self:ShowHeroCards(item,data,index)
    end
    self.box_hero:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        PanelShow(event)
    end)

    local img_halo = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img/img_halo")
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
        GeneralsConversionDarkgoldMgr.LoadViewInfo()
    end)
    self.Layout_back:Hide()

    --GeneralsConversionMgr.type
    local img_left_line     = wolf.UnitUIMgr:GetUINode(self.panel_task, "img_left_line")
    local img_right_line    = wolf.UnitUIMgr:GetUINode(self.panel_task, "img_right_line")
    local label_task        = wolf.UnitUIMgr:GetUINode(self.panel_task, "label_task")
    local label_task_red    = wolf.UnitUIMgr:GetUINode(self.panel_task, "label_task_red")
    local img_type          = 6

    label_task:SetTextStr( "newgod_generals_task" )            -- 暗金将任务
    label_task_red:SetTextStr( "newgod_generals_task" )

    if GeneralsConversionDarkgoldMgr.type == 1 then
        img_left_line:SetImageInfo("hongjiangge_fengexian_hong")
        img_right_line:SetImageInfo("hongjiangge_fengexian_hong")
        label_task_red:Show()
        label_task:Hide()
        img_type = 2
    end

    local panel_tip1        = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_tip1")
    panel_tip1:SetImageInfo("guojiarenwu_xiangrui_guojia_bg"..img_type)
    local label_tip1        = wolf.UnitUIMgr:GetUINode(panel_tip1, "label_tip")
    label_tip1:SetTextStr( "new" .. self.sign_str.."_generals_task_rule_tip1")
    local panel_tip2        = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_tip2")
    panel_tip2:SetImageInfo("guojiarenwu_xiangrui_guojia_bg"..img_type)
    local label_tip2        = wolf.UnitUIMgr:GetUINode(panel_tip2, "label_tip")
    label_tip2:SetTextStr( "new" .. self.sign_str.."_generals_task_rule_tip2")
    local panel_tip3        = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_tip3")
    panel_tip3:SetImageInfo("guojiarenwu_xiangrui_guojia_bg"..img_type)
    local label_tip3        = wolf.UnitUIMgr:GetUINode(panel_tip3, "label_tip")
    label_tip3:SetTextStr( "new" .. self.sign_str.."_generals_task_rule_tip3")
    local label             = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_bg/img_right_bg/img_bg1/label")
    label:SetTextStr( "new" .. self.sign_str.."_generals_task")

end

function GeneralsConversionDarkgoldView:Over()
    UICreature.Release("GeneralsConversionDarkgoldView")
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function GeneralsConversionDarkgoldView:UpdateEnterView(datas)
    --print( "GeneralsConversionDarkgoldView:UpdateEnterView" )
    --clo()
    self.init_idx = -1
    self.Layout_back:Hide()
    self.panel_task:Hide()
    self.tag = VIEWTAG.ENTER
    self.store_lv = datas.playerGoldenHeroStoreLv
    local lock_info = -1

    for i=1,#datas.goldenHeroStoreInfoList do
        lock_info = datas.goldenHeroStoreInfoList[i]
        if lock_info.goldenHeroStoreLv > datas.playerGoldenHeroStoreLv then
            break
        end
        lock_info = nil
    end
    local label_tip = wolf.UnitUIMgr:GetUINode(self.panel_enter, "label_tip")
    if not lock_info then
        label_tip:Hide()
    else
        label_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText( "new" .. self.sign_str.."_generals_exchange_tips"),lock_info.nextLvGoldenHeroNum,lock_info.goldenHeroStoreLv))
        label_tip:Show()
    end

    -- local label_limit_tip = wolf.UnitUIMgr:GetUINode(self.panel_enter, "label_limit_tip")
    local lv = datas.playerLvLimit.playerLv
    local num = datas.playerLvLimit.canHaveNum
    -- if lv ~= 0 and num ~= 0 then
    --     label_limit_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("red_generals_limit_tip"),lv,num))
    --     label_limit_tip:Show()
    -- else
    --     label_limit_tip:Hide()
    -- end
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
    self.panel_enter:Show()
end

function GeneralsConversionDarkgoldView:SetHeroCreature( hero_def )
    --print("GeneralsConversionDarkgoldView:SetHeroCreature")
    local champId = hero_def.champ_id
    if champId == nil then
        self.hero:Hide()
        return
    end
    self.hero:Show()
    local offset = cc.p(0,0)
    UICreature.Set("GeneralsConversionDarkgoldView", self.hero, false, champId, HeroConfig.TARGET.God, true, offset)

    local panel_skill = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_skill")
    for i=1,3 do
        local skill_def = hero_def.skill_array[i]
        local skill = wolf.UnitUIMgr:GetUINode(panel_skill, "skill"..i)
        local data  = UIicon.SoliderSkillData(skill_def)
        data.usename = true
        data.quality = 5 + GeneralsConversionDarkgoldMgr.type
        data.level = 0
        UIicon.SetItem(skill, data)
    end
end

function GeneralsConversionDarkgoldView:PlaySwitchHerosAnimation(  )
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
    -- img_cohesion:SetLocalPos(self:GetScalePos(img_cohesion,scale * 0.8))
    -- img_cohesion:SetLocalScale(scale * 0.8)
    UIHelper.RunImageDB(img_cohesion)
    self:BoxAction()
end

function GeneralsConversionDarkgoldView:GetScalePos( node,scale )
    local cur_pos = node:GetLocalPos()
    local _scale = node:GetLocalScale().x
    local size = node:GetSize()
    local pos = cc.p(cur_pos.x + size.x * (_scale / 2) - size.x * scale / 2,cur_pos.y + size.y * (_scale / 2) - size.y * scale / 2)
    return pos
end

function GeneralsConversionDarkgoldView:BoxAction( )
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

function GeneralsConversionDarkgoldView:PlayRoateAction(  )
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

function GeneralsConversionDarkgoldView:ShowHeroCards( item,data,idx )
    
    local btn_click = wolf.UnitUIMgr:GetUINode(item, "btn_click")
    btn_click:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if not data  then
            return
        end
        self:SelectHeroTab(idx,true)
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
                label_has:SetTextStr("newgod_generals_recruiting_tip")
                label_has:SetTextTemplate("new_zhanli")
                label_has:Show()
            end
            if not data.open then
                local panel_limit = wolf.UnitUIMgr:GetUINode(control, "panel_limit")
                local label_limit = wolf.UnitUIMgr:GetUINode(panel_limit, "label_limit")
                label_limit:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText( "new" .. self.sign_str.."_generals_exchange_limit"),data.lock_lv))
                label_limit:SetLocalPos(cc.p(label_limit:GetLocalPos().x,36))
                local label_name = wolf.UnitUIMgr:GetUINode(panel_limit, "label_name")
                label_name:SetTextStr(data.name)
                panel_limit:Show()
                label_has:Hide()
            else
                local panel_name = wolf.UnitUIMgr:GetUINode(control, "panel_name")
                local lbl_name = wolf.UnitUIMgr:GetUINode(panel_name, "lbl_name")
                lbl_name:SetTextStr(data.name)
                lbl_name:SetTextTemplate("new_"..Utils.GetQuality(data.quality))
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
    if self.select_idx == idx then
        con_status:SetIndex(1)
    else
        con_status:SetIndex(0)
    end
end

function GeneralsConversionDarkgoldView:SelectHeroTab( idx,animate )
    if GeneralsConversionDarkgoldMgr.exchange then
        self.select_idx = -1
        GeneralsConversionDarkgoldMgr.exchange = false
    end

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

    local data = GeneralsConversionDarkgoldMgr.GetDataByIdx( idx  )
    self:SetHeroCreature(data)

    if self.reset_tab_act then
        self.reset_tab_act()
    end

    if animate then
        self:PlaySwitchHerosAnimation()
    end

end

function GeneralsConversionDarkgoldView:UpdateTaskView( data,target_hero )
    --print( "GeneralsConversionDarkgoldView:UpdateTaskView" )
    self.tag = VIEWTAG.TASK
    self.Layout_back:Show()
    self.panel_enter:Hide()
    self.cur_task_info = data.currentTaskInfo

    self.is_done = false
    local btn_accept =  wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_accept")
    UIbtn.MakeBtn(btn_accept, "red_generals_accept_task", function ( ... )
        --print( "-------------------------------------------1111111111111" )
        --print( data.redHeroSoulNum )
        --print( data.redHeroSoul.num )
        --print( self.sign_str )
        if data.redHeroSoulNum < data.redHeroSoul.num then
            local data = UIicon.SacrificeRwdData( data.redHeroSoul)
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, data))
        else
            if self.sign_str == "platinum" then
                GeneralsConversionDarkgoldMgr.RequestExChangeRedGenerals( self.cost_def.champ_id , target_hero.champ_id)
            else
                GeneralsConversionDarkgoldMgr.StartDoTask( target_hero.champ_id)
            end
        end
    end)
    local img_start = wolf.UnitUIMgr:GetUINode(self.panel_task, "img_start")
    local label_switch_tip = wolf.UnitUIMgr:GetUINode(self.panel_task, "label_switch_tip")
    local panel_btn = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn")
    if data.currentTaskInfo then
        self.taskId = data.currentTaskInfo.currentTask
        if self.taskId == 0 then
            self.taskId = data.taskList[1].taskId
        end
        self.task_infos = data.taskList
        self.box_task:SetItemNum(#self.task_infos)
        panel_btn:Show()
        if self.cur_task_info.taskStatus ~= 0 then
            img_start:Show()
            btn_accept:Hide()
        else
            img_start:Hide()
            btn_accept:Show()
        end
        if self.taskId == self.task_infos[#self.task_infos].taskId and self.cur_task_info.taskStatus == 2 then
            self.is_done = true
            label_switch_tip:Hide()
        else
            if self.cur_task_info.currentTask == 0 then
                label_switch_tip:SetTextStr( "new" .. self.sign_str.."_generals_exchange_error_tip7")
            else
                label_switch_tip:SetTextStr( "new" .. self.sign_str.."_generals_exchange_error_tip8")
            end
            label_switch_tip:Show()
        end
    else
        self.is_done = true
        btn_accept:Hide()
    end

    local btn_select = wolf.UnitUIMgr:GetUINode(panel_btn, "btn_select")
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       GeneralsConversionDarkgoldMgr.LoadSelecltViewInfo()
    end)
    local hero_cost = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_cost/hero_cost")
    self:UpdateHeroCard(hero_cost)
    local btn_card_hero = wolf.UnitUIMgr:GetUINode(hero_cost, "btn_card_hero")
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       GeneralsConversionDarkgoldMgr.LoadSelecltViewInfo()
    end)

    local hero_recv = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_recv/hero_recv")
    self:UpdateHeroCard(hero_recv,target_hero)
    hero_recv:SetUIState(true)

    local btn_card_hero = wolf.UnitUIMgr:GetUINode(hero_recv, "btn_card_hero")
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(target_hero.champ_id))
    end)

    self.cost_def = nil

    local btn_switch = wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_switch")
    UIbtn.MakeBtn(btn_switch, "town_hall_info_8", function ( ... )
        if not self.is_done then
            MessageInfo.ShowMsgError( "new" .. self.sign_str.."_generals_exchange_error_tip1")
            return
        end

        if not self.cost_def then
            MessageInfo.ShowMsgError( "new" .. self.sign_str.."_generals_exchange_error_tip4")
            return
        end

        GeneralsConversionDarkgoldMgr.RequestExChangeRedGenerals( self.cost_def.champ_id , target_hero.champ_id)
    end)
    wolf.UnitUIMgr:GetUINode(btn_switch, "btn"):SetUIState(self.is_done)

    -- wolf.UnitUIMgr:GetUINode(btn_accept, "btn"):SetUIState(data.canDoTask)
    
    local btn_help = wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:OpenRuleView()
    end)
    local task_item = wolf.UnitUIMgr:GetUINode(self.panel_task, "task_item")
    local _data = UIicon.SacrificeRwdData(data.redHeroSoul)
    _data.need = _data.num
    _data.num = data.redHeroSoulNum

    --print( "ddddddddddddddddddddddddddddddddd" )
    --print( _data )
    UIicon.SetItem(task_item, _data)     --kzp 改变道具icon
    self.panel_task:Show()

    local panel_animate = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_animate")
    panel_animate:Hide()
    local label_select_tip  = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn/label_select_tip")
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText( "platinum_conversion_generals_exchange_tip"),target_hero.name)
    label_select_tip:SetTextStr(texts)
end

function GeneralsConversionDarkgoldView:UpdateHeroCard( panel,data )
    local btn_card_hero = wolf.UnitUIMgr:GetUINode(panel, "btn_card_hero")
    local panel_piece = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_piece")
    panel_piece:Hide()
    local panel_battle = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_battle")
    panel_battle:Hide()
    local img_yuanfen = wolf.UnitUIMgr:GetUINode(btn_card_hero, "img_yuanfen")
    img_yuanfen:Hide()
    local panel_card = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_card/panel_hero_card")
    local label_lv = wolf.UnitUIMgr:GetUINode(panel_card, "label_lv")
    local label_name = wolf.UnitUIMgr:GetUINode(panel_card, "label_name")
    local label_name_n = wolf.UnitUIMgr:GetUINode(panel_card, "label_name_n")
    local img_frame = wolf.UnitUIMgr:GetUINode(panel_card, "img_frame")
    local icon = wolf.UnitUIMgr:GetUINode(panel_card, "clip/icon")
    local quality = 6
    local add_str = "_1"
    if GeneralsConversionDarkgoldMgr.type == 7 then  --金色品质框
        quality = 7
        add_str = "_1"
    elseif self.sign_str == "platinum" then
        quality = 7
        add_str = "_1"
    end
    if not data then
        label_lv:Hide()
        label_name:Hide()
        label_name_n:Hide()
        img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(quality)..add_str)
        icon:Hide()
        local panel_btn = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn")
        panel_btn:Show()
    else
        data.lv = 1
        label_lv:Show()
        label_name:Show()
        label_name_n:Show()
        icon:Show()

        --print( "---------------------------" )
        --print( data  )
        UIHeroCard.SetPanelCardUI(panel_card, data)
    end
end

function GeneralsConversionDarkgoldView:OpenSelectView( data )
    if #data == 0 then
        MessageInfo.ShowMsgError( "new" .. self.sign_str.."_generals_exchange_error_tip3")
        return
    end

    PageMgr.OpenView("src.app.generalsConversionDarkgold.view.GeneralsConversionDarkgoldSelectView", Common.Pack(data),{self.panel_hero,function ( data )
        local panel_btn = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn")
        local hero_cost = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_cost/hero_cost")

        if data then
            self:UpdateHeroCard(hero_cost,data)
            self.cost_def = data
            GeneralsConversionDarkgoldMgr.hero_def.quality_lv = 11
            if GeneralsConversionDarkgoldMgr.type == 2 then
                GeneralsConversionDarkgoldMgr.hero_def.quality_lv = 18
            elseif GeneralsConversionDarkgoldMgr.type == GeneralsEnterMgr.EnterType.Platinum then
                GeneralsConversionDarkgoldMgr.hero_def.quality_lv = 21
            elseif GeneralsConversionDarkgoldMgr.type == GeneralsEnterMgr.EnterType.Platinum1 then
                GeneralsConversionDarkgoldMgr.hero_def.quality_lv = 21
            end
            panel_btn:Hide()
        else
            self:UpdateHeroCard(hero_cost,nil)
            GeneralsConversionDarkgoldMgr.hero_def.quality_lv = 1
            panel_btn:Show()
        end
        local hero_recv = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_recv/hero_recv")
        self:UpdateHeroCard(hero_recv,GeneralsConversionDarkgoldMgr.hero_def)
        -- hero_recv:SetUIState(data ~= nil)
    end})
end

function GeneralsConversionDarkgoldView:SetTaskItem(evt)
    --print( "GeneralsConversionDarkgoldView:SetTaskItem =============" )
    
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1
    local data = self.task_infos[idx]

    local bar_left  = wolf.UnitUIMgr:GetUINode(ui, "bar_left")
    local bar_right = wolf.UnitUIMgr:GetUINode(ui, "bar_right")
    local left_num = 0
    --print("SetTaskItem")
    --print(self.taskId)
    if idx % 4 == 1 then
        if self.cur_task_info.taskStatus ~= 0 and data.taskId <= self.taskId then
            left_num = 10
        end
        bar_left:Hide()
    else
        local pro = wolf.UnitUIMgr:GetUINode(bar_left, "pro")
        local cur_num = 0
        local max_num = 10
        if data.taskId <= self.taskId then
            cur_num = max_num
        end
        pro:SetMaxNum(max_num)
        pro:SetCurNum(cur_num,true)
        bar_left:Show()
        left_num = cur_num
    end

    local right_num = 0
    -- print()
    if  idx % 4 == 0 or ( data.taskId == self.taskId and self.cur_task_info.taskStatus ~= 0 and self.cur_task_info.taskStatus ~= 1) then
        if data.taskId < self.taskId then
            left_num = 10
        end
        bar_right:Hide()
    else
        local pro = wolf.UnitUIMgr:GetUINode(bar_right, "pro")
        local cur_num = 0
        local max_num = 10
        if data.taskId < self.taskId then
            cur_num = max_num
        end
        pro:SetMaxNum(max_num)
        pro:SetCurNum(cur_num,true)
        bar_right:Show()
        right_num = cur_num
    end
    local box_1 = wolf.UnitUIMgr:GetUINode(ui, "box_1")
    local label_name = wolf.UnitUIMgr:GetUINode(box_1, "label_name")
    label_name:SetTextStr(data.taskName)
    if data.taskId <= self.taskId then
        label_name:SetTextTemplate("new_ts2")
    else
        label_name:SetTextTemplate("new_common2")
    end
    local label_tip = wolf.UnitUIMgr:GetUINode(box_1, "label_tip")
    local btn = wolf.UnitUIMgr:GetUINode(box_1, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        --print( "----------------------------------11" )
        --print( self.cur_task_info.taskStatus )
        --print( self.cur_task_info.taskCountDown )
        --print( "self.taskId   == " .. self.taskId )
        --print( "data.taskId == " .. data.taskId )

        if self.cur_task_info.taskStatus == 0 then
            if self.cur_task_info.taskCountDown and self.cur_task_info.taskCountDown > 0 then
                MessageInfo.ShowMsgError( "new" .. self.sign_str.."_generals_exchange_error_tip10")
            else
                MessageInfo.ShowMsgError( "new" .. self.sign_str.."_generals_exchange_error_tip2")
            end
            return
        end
        if self.taskId ~= data.taskId then
            if left_num == 10 and right_num == 10 then
                MessageInfo.ShowMsgError( "new" .. self.sign_str.."_generals_exchange_error_tip6")
            else
                MessageInfo.ShowMsgError( "new" .. self.sign_str.."_generals_exchange_error_tip1")
            end
            
            return
        elseif self.taskId == data.taskId and self.cur_task_info.taskStatus == 2 then
            MessageInfo.ShowMsgError("red_generals_task_tip5")
            return
        end
        WorldMgr.JumpToCity(self.cur_task_info.areaId)
    end)

    if data.taskId == self.taskId then
        if self.cur_task_info.taskStatus == 0 then
            if self.cur_task_info.taskCountDown > 0 then
                if self.timer then
                    self.timer:TimerOver()
                    self.timer = nil
                end
                self.timer = Utils.SetTextTimerUI( label_tip,self.cur_task_info.taskCountDown,function ( ... )
                    if self.timer then
                        self.timer:TimerOver()
                        self.timer = nil
                    end
                    GeneralsConversionDarkgoldMgr.RefreshTaskInfo()
                end,{hours = true},"red_generals_task_tip2")
            else
                label_tip:SetTextStr("red_generals_task_tip1")
            end

        elseif self.cur_task_info.taskStatus == 1 then
            label_tip:SetTextStr(self.cur_task_info.taskLocation)
        elseif self.cur_task_info.taskStatus == 2 and self.taskId == self.task_infos[#self.task_infos].taskId then
            label_tip:SetTextStr("red_generals_task_tip6")
        end
        btn:Show()
        label_tip:Show()
    else
        label_tip:Hide()
    end
    local bg = wolf.UnitUIMgr:GetUINode(box_1, "bg")
    local bg_big = wolf.UnitUIMgr:GetUINode(box_1, "bg_big")
    local img_shine = wolf.UnitUIMgr:GetUINode(box_1, "img_shine")
    label_tip:SetTextTemplate("new_ts4")
    img_shine:Hide()
    if left_num == 10 and right_num == 10 then
        bg:Hide()
        self:SetBlinkAction(bg_big,false)
        if idx == #self.task_infos then
            local begain = nil
            local layout = wolf.UnitUIMgr:GetUINode(GeneralsConversionDarkgoldMgr.view.ui, "Layout")
            begain = require("src.app.nationTaskUI.view.NationTaskBegin").new(layout)
            begain:Start(nil, nil, "red_generals_task_tip", function ( ... )
                begain:Over()
            end)
            label_tip:SetTextStr("red_generals_task_tip5")
            label_tip:SetTextTemplate("new_ts2")
        end
    elseif left_num == 10 or right_num == 10 then
        bg:Hide()
        if self.taskId == data.taskId and self.cur_task_info.taskStatus ~= 2 then
            self:SetBlinkAction(bg_big,true)
            img_shine:Show()
        else
            self:SetBlinkAction(bg_big,false)
        end
        
    else
        self:SetBlinkAction(bg_big,false)
        bg:Show()
    end 
end

function GeneralsConversionDarkgoldView:PlayGuide(  )
   local panel_animate = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_animate")
   panel_animate:Show()
end

function GeneralsConversionDarkgoldView:SetBlinkAction( ui,is_show )
    if is_show then
        local durtion = 0.6
        local fade_in = wolf.DoFadeOut:Create(durtion)
        local reverse = wolf.DoFadeIn:Create(durtion)
        local seq = wolf.DoSequence:Create(fade_in,reverse)
        local action = wolf.DoRepeatForever:Create(seq)
        ui:RunAction(action)
    else
        ui:RemoveAllAction()
        ui:SetLocalAlpha(255)
    end
end

function GeneralsConversionDarkgoldView:OpenRuleView( )
    PageMgr.OpenView("src.app.generalsConversionDarkgold.view.GeneralsConversionDarkgoldRule",nil,{self.panel_rule})
end

return GeneralsConversionDarkgoldView