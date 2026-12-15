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

local RedGeneralsView = class("RedGeneralsView")

function RedGeneralsView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/red_hero.layout")
    self.panel_task     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_task")
    self.panel_rule     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_rule")
    self.panel_enter    = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_enter")
    self.panel_hero     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_hero")
    self.is_voice_to_cancel = false

    self.hero           = wolf.UnitUIMgr:GetUINode(self.panel_enter, "hero")
    self.panel_btn      = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_btn")
    local switch        = wolf.UnitUIMgr:GetUINode(self.panel_btn, "switch")
    UIbtn.MakeBtn(switch, "town_hall_info_8", function ( ... )
        local data = RedGeneralsMgr.GetDataByIdx( self.act_idx + 1 )
        if not data.open then
            MessageInfo.ShowMsgError("red_generals_exchange_error_tip5")
            return
        end
        if data.recruit then
            MessageInfo.ShowMsgError("red_generals_btn_tip")
            return
        end
        RedGeneralsMgr.TryToGetTask( data.champ_id,data )
    end)
    self.box_task = wolf.UnitUIMgr:GetUINode(self.panel_task, "box_task")
    self.box_task:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:SetTaskItem(evt) end)
    local o_pos = {}
    self.rotary_card = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_rc/rotary_card")
    self.init_idx = -1
    local scale = cc.p(0.775,0.961)
    local max_scale = cc.p(1.05,1.3)
    local offset = cc.p(0,-50)
    local function PanelShow( evt )
        print("PanelShow")
        local objectData = evt:GetData_object()
        local index = objectData:GetIndex() + 1
        local key = objectData:GetKey()
        local item = objectData:GetUIControl()
        if not o_pos[index] then
            o_pos[index] = item:GetLocalPos()
        end
        item:SetLocalScale(scale)
        local data = RedGeneralsMgr.GetDataByIdx( index  )
        self:ShowHeroCards(item,data)
        item:SetLocalPos(o_pos[index])
        if not data then
            return
        end 
        if data.doSomething and self.init_idx < 0 then
            self.init_idx = index - 1
        elseif data.open == self.store_lv and self.init_idx < 0 then
            self.init_idx = index - 1
        end
    end
    local panel_rc = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_rc")
    local panel_hor = wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_hor")
    -- 设置透视
    if HighWolfVer("1.0.11") then
        --[[
            x轴的旋转值
            y轴的旋转值
            z轴的旋转值
            SetLocalRotation3D(x,y,z)
    ]]
        panel_rc:SetLocalRotation3D(-1.36, 10, -3.8)
    else
        scale = cc.p(1,1)
        max_scale = cc.p(1.3,1.3)
        offset = cc.p(-40,-50)
        panel_rc:Hide()
        switch:Hide()
        self.rotary_card:Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_enter, "img"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_enter, "panel_btn"):Hide()
        self.rotary_card = wolf.UnitUIMgr:GetUINode(panel_hor, "panel_rc/rotary_card")
        local switch = wolf.UnitUIMgr:GetUINode(panel_hor, "switch")
        UIbtn.MakeBtn(switch, "town_hall_info_8", function ( ... )
            local data = RedGeneralsMgr.GetDataByIdx( self.act_idx + 1 )
            if not data.open then
                MessageInfo.ShowMsgError("red_generals_exchange_error_tip5")
                return
            end
            if data.recruit then
                MessageInfo.ShowMsgError("red_generals_btn_tip")
                return
            end
            RedGeneralsMgr.TryToGetTask( data.champ_id,data )
        end)
        panel_hor:Show()
    end
    self.rotary_card:SetMoveSensitivity(0.1)
    self.rotary_card:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_C, PanelShow)
    self.rotary_card:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_NC, PanelShow)
    self.rotary_card:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Active, function ( event )
        local objectData = event:GetData_object()
        local item = objectData:GetUIControl()
        local index = objectData:GetIndex() + 1
        -- local anc = item:GetAnchorPoint()
        -- if anc.x ~= 0.5 then
        --     local pos = item:GetLocalPos()
        --     item:SetAnchorPoint(cc.p(0.5,0.5))
        --     item:SetLocalPos(cc.p(pos.x + item:GetSize().x / 2,pos.y + item:GetSize().y / 2))
        --     changeAnchorPointToCenter(item,item:GetSize())
        -- end
        item:SetLocalScale(max_scale)
        print("act")
        local objectData = event:GetData_object()
        self.act_idx = objectData:GetIndex()
        local data = RedGeneralsMgr.GetDataByIdx( self.act_idx + 1 )
        print(self.act_idx)
        local img_select = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_select")
        img_select:Show()

        if data then
            local img_bg_effect = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_bg_effect")
            if data.open then
                self:SetHeroCreature(data.champ_id)
                img_bg_effect:Show()
            else
                self:SetHeroCreature()
                img_bg_effect:Hide()
            end
            
            self.panel_btn:Show()
        else
            local img_bg_effect = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_bg_effect")
            img_bg_effect:Hide()
            self.panel_btn:Hide()
            self:SetHeroCreature()
        end
        
        local pos = o_pos[index]
        item:SetLocalPos(cc.p(pos.x + offset.x ,pos.y + offset.y))
    end)

    self.rotary_card:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_UnActive, function ( event )
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()
        item:SetLocalScale(scale)
        local img_bg_effect = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_bg_effect")
        img_bg_effect:Hide()
        local img_select = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_select")
        img_select:Hide()
        self.panel_btn:Hide()
        item:SetLocalPos(o_pos[index])
    end)

    self.Layout_back = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_back")
    local btn_back = wolf.UnitUIMgr:GetUINode(self.Layout_back, "btn_back")
    btn_back:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        RedGeneralsMgr.LoadViewInfo()
    end)
    self.Layout_back:Hide()
end

function RedGeneralsView:Over()
    UICreature.Release("RedGeneralsView")
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function RedGeneralsView:UpdateEnterView(datas)
    self.init_idx = -1
    self.Layout_back:Hide()
    self.panel_task:Hide()
    self.tag = VIEWTAG.ENTER
    local label = wolf.UnitUIMgr:GetUINode(self.panel_enter, "img_name_bg/label")
    label:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("red_generals_level"),datas.playerRedHeroStoreLv))
    self.store_lv = datas.playerRedHeroStoreLv
    local lock_info = -1

    for i=1,#datas.redHeroStoreInfoList do
        lock_info = datas.redHeroStoreInfoList[i]
        if lock_info.redHeroStoreLv > datas.playerRedHeroStoreLv then
            break
        end
        lock_info = nil
    end
    local label_tip = wolf.UnitUIMgr:GetUINode(self.panel_enter, "label_tip")
    if not lock_info then
        label_tip:Hide()
    else
        label_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("red_generals_tip"),lock_info.nextLvRedHeroNum,lock_info.redHeroStoreLv))
        label_tip:Show()
    end

    local label_limit_tip = wolf.UnitUIMgr:GetUINode(self.panel_enter, "label_limit_tip")
    local lv = datas.playerLvLimit.playerLv
    local num = datas.playerLvLimit.canHaveNum
    if lv ~= 0 and num ~= 0 then
        label_limit_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("red_generals_limit_tip"),lv,num))
        label_limit_tip:Show()
    else
        label_limit_tip:Hide()
    end
    print("UpdateEnterView")
    print(#datas.hero_infos)
    self.rotary_card:SetLogicNum(#datas.hero_infos + 4)
    -- for i=1,#datas.hero_infos do
    --     local data = datas.hero_infos[i]

    -- end
    print("setact")
    print(self.act_idx)
    if self.act_idx > 0 then
        self.rotary_card:SetActiveItem(self.act_idx,true)
    elseif self.init_idx > 0 then
        self.rotary_card:SetActiveItem(self.init_idx,true)
    end


    self.panel_enter:Show()
end

function RedGeneralsView:SetHeroCreature( champId )
    print("RedGeneralsView")
    if champId == nil then
        self.hero:Hide()
        return
    end
    self.hero:Show()
    local offset = cc.p(635, 0)
    UICreature.Set("RedGeneralsView", self.hero, false, champId, nil, true, offset, true)
end

function RedGeneralsView:ShowHeroCards( item,data )
    local heroDef = data
    local img_get_tip = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_get_tip")
    local img_bg_effect = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_bg_effect")
    img_bg_effect:Hide()
    if not heroDef then
        local img_lock = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_lock")
        img_lock:Show()
        local label_tip = wolf.UnitUIMgr:GetUINode(img_lock, "label_tip")
        label_tip:SetTextStr("item_access_no_open")
        img_get_tip:Hide()
        return
    end

    local img_lock = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/img_lock")
    img_lock:Hide()
    local label_equip = wolf.UnitUIMgr:GetUINode(item, "card_hero/btn_card_hero/label_equip")
    if data.recruit then
        label_equip:Show()
    else
        label_equip:Hide()
    end

    if not data.open then
        print(data)
        local label_tip = wolf.UnitUIMgr:GetUINode(img_lock, "label_tip")
        local tip = string.format(wolf.TranslateMgr:GetInstance():GetText("red_generals_title_tip"),data.lock_lv,data.name)
        tip = fill(tip,"\\n","\n")
        label_tip:SetTextStr(tip)
        img_lock:Show()
    end
    
    if heroDef.doSomething then
        img_get_tip:Show()
    else
        img_get_tip:Hide()
    end
    local card_hero = wolf.UnitUIMgr:GetUINode(item, "card_hero")
    local panel_piece = wolf.UnitUIMgr:GetUINode(card_hero, "btn_card_hero/panel_piece")
    panel_piece:Hide()
    local panel_battle = wolf.UnitUIMgr:GetUINode(card_hero, "btn_card_hero/panel_battle")
    panel_battle:Hide()
    local img_yuanfen = wolf.UnitUIMgr:GetUINode(card_hero, "btn_card_hero/img_yuanfen")
    img_yuanfen:Hide()
    local panel_card = wolf.UnitUIMgr:GetUINode(card_hero, "btn_card_hero/panel_card/panel_hero_card")
    UIHeroCard.SetPanelCardUI(panel_card, heroDef)
    panel_card:SetUIState(true)
    local btn_card_hero = wolf.UnitUIMgr:GetUINode(card_hero, "btn_card_hero")
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(heroDef.champ_id))
    end)
end

function RedGeneralsView:UpdateTaskView( data,target_hero )
    self.tag = VIEWTAG.TASK
    self.Layout_back:Show()
    self.panel_enter:Hide()
    self.cur_task_info = data.currentTaskInfo
    self.taskId = data.currentTaskInfo.currentTask
    if self.taskId == 0 then
        self.taskId = data.taskList[1].taskId
    end
    self.task_infos = data.taskList
    self.box_task:SetItemNum(#self.task_infos)

    local panel_btn = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn")
    panel_btn:Show()

    local btn_select = wolf.UnitUIMgr:GetUINode(panel_btn, "btn_select")
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       RedGeneralsMgr.LoadSelecltViewInfo()
    end)
    local hero_cost = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_cost/hero_cost")
    self:UpdateHeroCard(hero_cost)
    local btn_card_hero = wolf.UnitUIMgr:GetUINode(hero_cost, "btn_card_hero")
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       RedGeneralsMgr.LoadSelecltViewInfo()
    end)

    local hero_recv = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_recv/hero_recv")
    self:UpdateHeroCard(hero_recv,target_hero)
    hero_recv:SetUIState(true)

    local btn_card_hero = wolf.UnitUIMgr:GetUINode(hero_recv, "btn_card_hero")
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(target_hero.champ_id))
    end)

    self.cost_def = nil
    local label_switch_tip = wolf.UnitUIMgr:GetUINode(self.panel_task, "label_switch_tip")

    self.is_done = false
    if self.taskId == self.task_infos[#self.task_infos].taskId and self.cur_task_info.taskStatus == 2 then
        self.is_done = true
        label_switch_tip:Hide()
    else
        if self.cur_task_info.currentTask == 0 then
            label_switch_tip:SetTextStr("red_generals_exchange_error_tip7")
        else
            label_switch_tip:SetTextStr("red_generals_exchange_error_tip8")
        end
        label_switch_tip:Show()
    end

    local btn_switch = wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_switch")
    UIbtn.MakeBtn(btn_switch, "town_hall_info_8", function ( ... )
        if not self.is_done then
            MessageInfo.ShowMsgError("red_generals_exchange_error_tip1")
            return
        end
        if not self.cost_def then
            MessageInfo.ShowMsgError("red_generals_exchange_error_tip4")
            return
        end
        RedGeneralsMgr.RequestExChangeRedGenerals( self.cost_def.champ_id , target_hero.champ_id)
    end)
    wolf.UnitUIMgr:GetUINode(btn_switch, "btn"):SetUIState(self.is_done)


    local btn_accept =  wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_accept")
    UIbtn.MakeBtn(btn_accept, "red_generals_accept_task", function ( ... )
        if not data.canDoTask and data.redHeroSoulNum < data.redHeroSoul.num then
            local data = UIicon.SacrificeRwdData( data.redHeroSoul)
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, data))
        else
            RedGeneralsMgr.StartDoTask( target_hero.champ_id)
        end
    end)
    -- wolf.UnitUIMgr:GetUINode(btn_accept, "btn"):SetUIState(data.canDoTask)

    local img_start = wolf.UnitUIMgr:GetUINode(self.panel_task, "img_start")

    if self.cur_task_info.taskStatus ~= 0 then
        img_start:Show()
        btn_accept:Hide()
    else
        img_start:Hide()
        btn_accept:Show()
    end 

    local btn_help = wolf.UnitUIMgr:GetUINode(self.panel_task, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:OpenRuleView()
    end)
    local task_item = wolf.UnitUIMgr:GetUINode(self.panel_task, "task_item")
    local _data = UIicon.SacrificeRwdData(data.redHeroSoul)
    _data.need = _data.num
    _data.num = data.redHeroSoulNum
    UIicon.SetItem(task_item, _data)
    self.panel_task:Show()

    local panel_animate = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_animate")
    panel_animate:Hide()
end

function RedGeneralsView:UpdateHeroCard( panel,data )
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
    if not data then
        label_lv:Hide()
        label_name:Hide()
        label_name_n:Hide()
        img_frame:SetImageInfo("card_new_" .. Utils.GetQuality(5))
        icon:Hide()
    else
        label_lv:Show()
        label_name:Show()
        label_name_n:Show()
        icon:Show()
        UIHeroCard.SetPanelCardUI(panel_card, data)
    end
end

function RedGeneralsView:OpenSelectView( data )
    if #data == 0 then
        MessageInfo.ShowMsgError("red_generals_exchange_error_tip3")
        return
    end

    PageMgr.OpenView("src.app.red_generals.view.RedGeneralsSelectView", Common.Pack(data),{self.panel_hero,function ( data )
        local panel_btn = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_btn")
        local hero_cost = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_cost/hero_cost")
        self.cost_def = data
        self:UpdateHeroCard(hero_cost,data)
        if data then
            RedGeneralsMgr.hero_def.quality_lv = 11
            panel_btn:Hide()
        else
            RedGeneralsMgr.hero_def.quality_lv = 1
            panel_btn:Show()
        end
        local hero_recv = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_hero_recv/hero_recv")
        self:UpdateHeroCard(hero_recv,RedGeneralsMgr.hero_def)
        hero_recv:SetUIState(data ~= nil)
    end})
end


function RedGeneralsView:SetTaskItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1
    local data = self.task_infos[idx]

    local bar_left  = wolf.UnitUIMgr:GetUINode(ui, "bar_left")
    local bar_right = wolf.UnitUIMgr:GetUINode(ui, "bar_right")
    local left_num = 0
    print("SetTaskItem")
    print(self.taskId)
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

    if  idx % 4 == 0 or ( data.taskId == self.taskId and self.cur_task_info.taskStatus ~= 0) then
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
        if self.cur_task_info.taskStatus == 0 then
            if self.cur_task_info.taskCountDown and self.cur_task_info.taskCountDown > 0 then
                MessageInfo.ShowMsgError("red_generals_exchange_error_tip10")
            else
                MessageInfo.ShowMsgError("red_generals_exchange_error_tip2")
            end
            return
        end
        if self.taskId ~= data.taskId then
            if left_num == 10 and right_num == 10 then
                MessageInfo.ShowMsgError("red_generals_exchange_error_tip6")
            else
                MessageInfo.ShowMsgError("red_generals_exchange_error_tip1")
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
                    RedGeneralsMgr.RefreshTaskInfo()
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
            local layout = wolf.UnitUIMgr:GetUINode(RedGeneralsMgr.view.ui, "Layout")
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

function RedGeneralsView:PlayGuide(  )
   local panel_animate = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_animate")
   panel_animate:Show()
end

function RedGeneralsView:SetBlinkAction( ui,is_show )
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

function RedGeneralsView:OpenRuleView( )
    PageMgr.OpenView("src.app.red_generals.view.RedGeneralsRule",nil,{self.panel_rule})
end

return RedGeneralsView