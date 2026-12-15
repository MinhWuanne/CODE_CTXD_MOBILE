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

local DynastyView = class("DynastyView")

function DynastyView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/stargazing.layout")
    self.panel_main     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_main")
    local box           = wolf.UnitUIMgr:GetUINode(self.panel_main, "panel_box/box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:ShowTelentItem(evt) end)

    local btn_left = wolf.UnitUIMgr:GetUINode(self.panel_main, "panel_left_btn/btn")
    local btn_right = wolf.UnitUIMgr:GetUINode(self.panel_main, "panel_right_btn/btn")
    UIHelper.SetBoxLRBtnActive(btn_left, btn_right, box, 257)

    local btn_reward    = wolf.UnitUIMgr:GetUINode(self.panel_main, "btn_reward")
    btn_reward:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        DynastyMgr.TryToLoadRewardList()
    end)

    self.panel_reward   = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_reward")
    self.panel_des      = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_des")
    self.panel_list     = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_list")
end

function DynastyView:Over()
    UICreature.Release("DynastyView")
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end
--[[
    +state [1]
+data+canReward [false]
     +star [2]
     +expCeil [240]
     +exp [113]
     +dynastySections+1+section [1]
     |               | +talentTag [2]
     |               +2+section [2]
     |               | +talentTag [0]
     |               +3+section [3]
     |               | +talentTag [0]
     |               +4+section [4]
     |                 +talentTag [0]
     +section [1]  
     "talentId" 天赋的id
"name" 天赋名称
"pic" 天赋pic
"type" 天赋类型（目前没啥用）
"intro" 天赋简介

]]
function DynastyView:UpdateMainView(datas)
    self.datas = datas
    local box  = wolf.UnitUIMgr:GetUINode(self.panel_main, "panel_box/box")
    box:SetItemNum(#self.datas.dynastySections)

    local label_level = wolf.UnitUIMgr:GetUINode(self.panel_main, "label_level")
    label_level:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_dynasty_level_tip"),Utils.GetNumTexts( datas.section ),tostring(datas.star)))
    self.panel_main:Show()

    local cur = datas.exp
    local max = datas.expCeil
    local force = ValueModify.GetValue(ValueModify.type.nation)
    local progressBarLayer = wolf.UnitUIMgr:GetUINode(self.panel_main, "img_pro_bg/progressBarLayer")
    progressBarLayer:SetIndex(force - 1)

    local progressBar_self_exp = progressBarLayer:GetCurControl()
    progressBar_self_exp:SetMaxNum(max)
    progressBar_self_exp:SetCurNum(cur , true)
    self.exp = cur
    self.expCeil = max
    local label = wolf.UnitUIMgr:GetUINode(progressBar_self_exp, "label")
    label:SetTextStr(cur.."/"..max) 

end

function DynastyView:ShowTelentItem( evt )
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1
    local data = self.datas.dynastySections[idx]
    local name = data.name or ""
    local intro = data.intro or ""
    local tag = data.talentTag

    local title = string.format(wolf.TranslateMgr:GetInstance():GetText("nation_dynasty_stargazing_level_title1"),data.section)

    local label = wolf.UnitUIMgr:GetUINode(ui, "panel_title/label")
    label:SetTextStr(title)

    local label = wolf.UnitUIMgr:GetUINode(ui, "panel_title/label")
    label:SetTextStr(title)

    local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
    label_name:SetTextStr(name)

    local label = wolf.UnitUIMgr:GetUINode(ui, "label")
    label:SetTextStr(name)

    local label_des = wolf.UnitUIMgr:GetUINode(ui, "label_des")
    label_des:SetTextStr(intro)

    local function SelcetTenlent(  )
        if tag == 0 then
            MessageInfo.ShowMsgError("nation_dynasty_stargazing_select_error_tip")
            return
        end
        DynastyMgr.TryToGetTalentInfo(data.section)
    end
    local btn_border_center = wolf.UnitUIMgr:GetUINode(ui, "btn_border_center")
    btn_border_center:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,SelcetTenlent)
    local img_center = wolf.UnitUIMgr:GetUINode(ui, "btn_border_center/img_center")
    local img_lock = wolf.UnitUIMgr:GetUINode(ui, "btn_border_center/img_lock")
    local img_add = wolf.UnitUIMgr:GetUINode(ui, "btn_border_center/img_add")
    local img_border = wolf.UnitUIMgr:GetUINode(ui, "img_border")

    -- 0天赋未激活1天赋已激活 2天赋可激活
    if tag == 0 then
        img_center:Hide()
        img_add:Hide()
        img_border:Hide()
        img_lock:Show()

    elseif tag == 1 then
        img_add:Hide()
        img_lock:Hide()
        img_center:SetImageInfo(data.pic)
        img_center:Show()
        img_border:Show()
    elseif tag == 2 then
        img_lock:Hide()
        img_border:Hide()
        img_center:Hide()
        img_add:Show()
    end


end

function DynastyView:ShowHeroCards( item,data,idx )
    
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
                label_has:SetTextStr("god_generals_recruiting_tip")
                label_has:SetTextTemplate("new_zhanli")
                label_has:Show()
            end
            if not data.open then
                local panel_limit = wolf.UnitUIMgr:GetUINode(control, "panel_limit")
                local label_limit = wolf.UnitUIMgr:GetUINode(panel_limit, "label_limit")
                label_limit:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("god_generals_exchange_limit"),data.lock_lv))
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
end

function DynastyView:SelectHeroTab( idx,animate )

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

    local data = GodGeneralsMgr.GetDataByIdx( idx  )
    self:SetHeroCreature(data)

    if self.reset_tab_act then
        self.reset_tab_act()
    end

    if animate then
        self:PlaySwitchHerosAnimation()
    end

end

function DynastyView:UpdateHeroCard( panel,data )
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
        img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(6).."_1")
        icon:Hide()
    else
        label_lv:Show()
        label_name:Show()
        label_name_n:Show()
        icon:Show()
        UIHeroCard.SetPanelCardUI(panel_card, data)
    end
end



function DynastyView:SetTaskItem(evt)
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
        if self.cur_task_info.taskStatus == 0 then
            if self.cur_task_info.taskCountDown and self.cur_task_info.taskCountDown > 0 then
                MessageInfo.ShowMsgError("god_generals_exchange_error_tip10")
            else
                MessageInfo.ShowMsgError("god_generals_exchange_error_tip2")
            end
            return
        end
        if self.taskId ~= data.taskId then
            if left_num == 10 and right_num == 10 then
                MessageInfo.ShowMsgError("god_generals_exchange_error_tip6")
            else
                MessageInfo.ShowMsgError("god_generals_exchange_error_tip1")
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
                    GodGeneralsMgr.RefreshTaskInfo()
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
            local layout = wolf.UnitUIMgr:GetUINode(GodGeneralsMgr.view.ui, "Layout")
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

function DynastyView:PlayGuide(  )
   local panel_animate = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_animate")
   panel_animate:Show()
end

function DynastyView:SetBlinkAction( ui,is_show )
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

function DynastyView:OpenSelectView( data )
    PageMgr.OpenView("src.app.dynasty.view.DynastySelectView",{data},{self.panel_list})
end

function DynastyView:ShowRewardView( list )
    PageMgr.OpenView("src.app.dynasty.view.DynastyRewardView",{list},{self.panel_reward,DynastyMgr})
end

function DynastyView:ShowTipView( list )
    PageMgr.OpenView("src.app.dynasty.view.DynastyRule",nil,{self.panel_rule})
end

function DynastyView:PlaySwitchHerosAnimation(  )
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

function DynastyView:GetScalePos( node,scale )
    local cur_pos = node:GetLocalPos()
    local _scale = node:GetLocalScale().x
    local size = node:GetSize()
    local pos = cc.p(cur_pos.x + size.x * (_scale / 2) - size.x * scale / 2,cur_pos.y + size.y * (_scale / 2) - size.y * scale / 2)
    return pos
end

function DynastyView:BoxAction( )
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

function DynastyView:PlayRoateAction(  )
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

return DynastyView