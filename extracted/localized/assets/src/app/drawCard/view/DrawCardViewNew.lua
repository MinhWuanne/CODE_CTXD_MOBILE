local DrawCardViewNew = class("DrawCardViewNew",function ( )
    local table = {}
    return table
end)
local types = {"normal","supper", "coin"}
function DrawCardViewNew:ctor(layout)
    self.ui = wolf.UnitUIMgr:GetUINode(layout, "Layout_draw_card")
    self.ui:Hide()

    local lable_limit_tips = wolf.UnitUIMgr:GetUINode( self.ui, "panel_supper/label_limit_tips" )
    local lable_limit_tips3 = wolf.UnitUIMgr:GetUINode( self.ui, "panel_supper/label_limit_tips3" ) 
    local labee_limit_tips30 = wolf.UnitUIMgr:GetUINode( self.ui, "panel_supper/label_limit_tips30" )
    if lable_limit_tips then lable_limit_tips:SetTextStr("draw_card_draw_continuous_supper_limit_tip") end
    lable_limit_tips3:SetTextStr("")
    labee_limit_tips30:SetTextStr("")

    local btn_tavern = wolf.UnitUIMgr:GetUINode(self.ui, "btn_tavern")
    btn_tavern:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        DrawCardMgr.drawCardCtrl:TurnToTavernView()
    end)
    local btnLog = wolf.UnitUIMgr:GetUINode(self.ui, "btn_log")
    btnLog:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                PageMgr.OpenView("src.app.drawCard.view.DrawCardHistoryView", Common.Pack(recv_data.data))
            end
        end
        Network.Send_A("getServerDrawInfo", {}, Recv)
    end)
    local btnBuyCoin = wolf.UnitUIMgr:GetUINode(self.ui, "panel_free_token/img_token_coin_bg/buy")
    btnBuyCoin:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local function OnBuySuccess( ... )
            DrawCardMgr.drawCardCtrl:_ResponseGetInfo()
        end
        local data   = UIicon.CreateItemData()
        data.mode    = 0
        data.type    = ResourceSign.recruitCoin
        data.name    = UIicon.GetName(ResourceSign.recruitCoin)
        data.btn     = false
        PageMgr.OpenView("src.app.common.view.UIItemBuyView", Common.Pack(data, 2, 1, OnBuySuccess))
    end)
    
    self.mask = wolf.UnitUIMgr:GetUINode(self.ui, "mask")
    self.mask:Hide()
    local label_tip = wolf.UnitUIMgr:GetUINode(self.ui, "label_tip")
    if not ProductLine.UseMainland then
        label_tip:Hide()

        lable_limit_tips3:Hide()
        labee_limit_tips30:Hide()
        wolf.UnitUIMgr:GetUINode( self.ui, "panel_supper/label_limit_tips"):Hide()
    end
end

function DrawCardViewNew:Start( )
    -- DrawCardMgr.drawCardCtrl:_ResponseGetInfo()
end

function DrawCardViewNew:Over( )
    self:ClearTimers()
end

function DrawCardViewNew:ClearTimers( )
    if self.timers then
        for i=1,#self.timers do
            local timer = self.timers[i]
            timer:TimerOver()
        end
        self.timers = nil
    end
end

function DrawCardViewNew:UpdataUI(datas , recruitCoin)
    --print("DrawCardViewNew:UpdataUI")
    local data = nil
    local tokens = {}
    self:ClearTimers()
    self.reds = {}
    for i=1,2 do
        data = datas[i]
        local panel = wolf.UnitUIMgr:GetUINode(self.ui, "panel_"..types[i])
        self:_UpdataPanel(data,panel,i)

        if i == 1 then
            -- local label_gifts_tips = wolf.UnitUIMgr:GetUINode(panel, "label_gifts_tips")
            -- label_gifts_tips:Hide()
            local label_open_tips = wolf.UnitUIMgr:GetUINode(panel, "label_open_tips")
            label_open_tips:Hide()

            if (data.free_draw_time_remain > 0 or data.free_time_count <= 0 ) and data.token <= 0 then
                local img_icon = wolf.UnitUIMgr:GetUINode(panel, "panel_button_1/img_icon")
                --shenjiangling,type101,itemId4
                --mingjiangling,type101,itemId3
                -- img_icon:SetImageInfo("icon_mingjiang")
                UIicon.SetIcon(img_icon, 101, "mingjiangling")
            end

            if (data.token < 10) then
                local img_icon = wolf.UnitUIMgr:GetUINode(panel, "panel_button_2/img_icon")
                UIicon.SetIcon(img_icon, 101, "mingjiangling")
            end

        end

        local panel_rotary_table = wolf.UnitUIMgr:GetUINode(panel, "panel_rotary_table")
        self:RotaryTableAction(panel_rotary_table,{20,27})
        local img_effects = wolf.UnitUIMgr:GetUINode(panel_rotary_table, "img_center/img_effects")
        img_effects:Hide()
        tokens[i] = data.token
    end
    tokens[3] = recruitCoin

    self:RefrshToken(tokens)
    self:HideRedPoint()
    self.ui:Show()
end

function DrawCardViewNew:_UpdataPanel( data,panel,type )
    local leftTime = data.free_draw_time_remain
    local bingoTimes = data.bingo_times
    local freeTimes = data.free_time_count
    local token = data.token
    if freeTimes == 0 then
        leftTime = 0
    end
    local label_free_tips = wolf.UnitUIMgr:GetUINode(panel, "label_free_tips")
    self:SetTextTimerUI(label_free_tips,leftTime,function ( ... )
        DrawCardMgr.drawCardCtrl:_ResponseGetInfo()
    end)
    Utils.DebugLog("DrawCard","DrawCardViewNew:_UpdataPanel(")
    Utils.DebugLog("DrawCard",freeTimes)

    if freeTimes > 0 and leftTime <= 0 then
        label_free_tips:Hide()
    else
        label_free_tips:Show()
    end



    -- local gifts_tips = string.format(wolf.TranslateMgr:GetInstance():GetText("draw_card_"..types[data.type].."_gifts_tips"),bingoTimes)
    -- if bingoTimes == 0 then
    --     gifts_tips = "draw_card_"..types[data.type].."_zero_gifts_tips"
    -- end
    local gifts_tips = data.singleNotice or " "

    if type == DrawCardConstants.DrawType.NORMAL then
        gifts_tips = "draw_card_normal_gifts_tips_0"
    end

    local label_gifts_tips = wolf.UnitUIMgr:GetUINode(panel, "label_gifts_tips")
    label_gifts_tips:SetTextStr(gifts_tips)

    local open_tips = data.tenNotice or " "
    local label_open_tips = wolf.UnitUIMgr:GetUINode(panel, "label_open_tips")
    label_open_tips:SetTextStr(open_tips)

    local icon_names = {"mingjiangling","shenjiangling"}
    local cost = data.x1_cost
    local panel_button_1 = wolf.UnitUIMgr:GetUINode(panel, "panel_button_1")

    if type == DrawCardConstants.DrawType.SUPER and data.limit_info.drawCurLimit3 then
        local lable_limit_tips = wolf.UnitUIMgr:GetUINode( panel, "label_limit_tips" ) --显示提示
        if lable_limit_tips then
            lable_limit_tips:SetTextStr( "draw_card_draw_continuous_supper_limit_tip" )
        end
        local lable_limit_tips3 = wolf.UnitUIMgr:GetUINode( panel, "label_limit_tips3" ) 
        if lable_limit_tips3 then
            local cur3 = data.limit_info.drawCurLimit3
            local max3 = data.limit_info.drawMaxLimit3
            lable_limit_tips3:SetTextStr(  "(" .. cur3 .. "/" .. max3 .. ")"  )
        end
        local labee_limit_tips30 = wolf.UnitUIMgr:GetUINode( panel, "label_limit_tips30" )
        if labee_limit_tips30 then
            local cur30 = data.limit_info.drawCurLimit30
            local max30 = data.limit_info.drawMaxLimit30
            labee_limit_tips30:SetTextStr(  "(" .. cur30 .. "/" .. max30 .. ")"  )
        end
    end
    --log()

    local rich_label_token = wolf.UnitUIMgr:GetUINode(panel_button_1, "rich_label_token")
    rich_label_token:SetTextStr("")
    if type ~= DrawCardConstants.DrawType.NORMAL and (leftTime > 0 or freeTimes <= 0 ) and token <= 0 then
        local label_has = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_has")
        label_has:SetTextStr("")
        local label_have_value = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_have_value")
        label_have_value:SetTextStr("")
        local img_icon = wolf.UnitUIMgr:GetUINode(panel_button_1, "img_icon")
        self:SetIcon(img_icon, type)
        local label_cost = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_cost")
        label_cost:SetTextStr(cost.num)
    elseif freeTimes > 0 and leftTime <= 0 then
        local label_cost = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_cost")
        label_cost:SetTextStr("")
        local label_has = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_has")
        label_has:SetTextStr("draw_card_free_times_1")
        local pos = label_has:GetLocalPos()
        label_has:SetLocalPos(cc.p(10,pos.y))
        local label_have_value = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_have_value")
        label_have_value:SetTextStr(tostring(freeTimes))
        local pos = label_have_value:GetLocalPos()
        label_have_value:SetLocalPos(cc.p(137,pos.y))
        local img_icon = wolf.UnitUIMgr:GetUINode(panel_button_1, "img_icon")
        img_icon:Hide()

    else
        local label_cost = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_cost")
        label_cost:SetTextStr("")

        local html_str = nil
        local rich_label_template = ""
        if token < 1 then
            rich_label_template = "new_ts4"
        else
            rich_label_template = "new_ts2"
        end

        if type == DrawCardConstants.DrawType.NORMAL then
            -- label_cost:SetTextStr(token.."/"..cost.num)

            html_str = Utils.GenerateHtmlStr({token, rich_label_template, 24}, {"/"..cost.num, "new_common", 24})
        else
            -- label_cost:SetTextStr(token.."/"..1)
            html_str = Utils.GenerateHtmlStr({token, rich_label_template, 24}, {"/1", "new_common", 24})
        end
        rich_label_token:SetTextStr(html_str)
        
        local label_has = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_has")
        label_has:SetTextStr("")
        local label_have_value = wolf.UnitUIMgr:GetUINode(panel_button_1, "label_have_value")
        label_have_value:SetTextStr("")
        -- if token < 1 then
        --     label_cost:SetTextTemplate("new_ts4")
        -- else
        --     label_cost:SetTextTemplate("new_common")
        -- end
        local img_icon = wolf.UnitUIMgr:GetUINode(panel_button_1, "img_icon")
        UIicon.SetIcon(img_icon, 101, icon_names[data.type])
        -- local pos = label_has:GetLocalPos()
        -- label_has:SetLocalPos(cc.p(-9,pos.y))
        -- local pos = label_have_value:GetLocalPos()
        -- label_have_value:SetLocalPos(cc.p(118,pos.y))
    end

    local btn_draw = wolf.UnitUIMgr:GetUINode(panel_button_1, "btn_draw")
    UIbtn.MakeBtn(btn_draw, "draw_card_free_draw_x1", function ( ... )

        DrawCardMgr.drawCardCtrl:_ResponseDraw(data.type,1,nil,cost)
    end)

    local img_red = wolf.UnitUIMgr:GetUINode(panel_button_1, "img_red")
    self.reds[#self.reds + 1] = img_red

    local panel_button_2 = wolf.UnitUIMgr:GetUINode(panel, "panel_button_2")
    rich_label_token = wolf.UnitUIMgr:GetUINode(panel_button_2, "rich_label_token")
    rich_label_token:SetTextStr("")
    cost = data.x10_cost
    if type == DrawCardConstants.DrawType.NORMAL or token >= 10 then
        local label_cost = wolf.UnitUIMgr:GetUINode(panel_button_2, "label_cost")
        label_cost:SetTextStr("")

        local html_str = nil
        local rich_label_template = ""
        if token < 10 then
            rich_label_template = "new_ts4"
        else
            rich_label_template = "new_ts2"
        end

        if type == DrawCardConstants.DrawType.NORMAL then
            -- label_cost:SetTextStr(tostring(token).."/"..tostring(cost.num))
            html_str = Utils.GenerateHtmlStr({token, rich_label_template, 24}, {"/"..cost.num, "new_common", 24})
        else
            -- label_cost:SetTextStr(tostring(token).."/"..10)
            html_str = Utils.GenerateHtmlStr({token, rich_label_template, 24}, {"/1", "new_common", 24})
        end
        rich_label_token:SetTextStr(html_str)

        local label_has = wolf.UnitUIMgr:GetUINode(panel_button_2, "label_has")
        label_has:SetTextStr("")
        local label_have_value = wolf.UnitUIMgr:GetUINode(panel_button_2, "label_have_value")
        label_have_value:SetTextStr("")
        -- if token < 10 then
        --     label_cost:SetTextTemplate("new_ts4")
        -- else
        --     label_cost:SetTextTemplate("new_common")
        -- end
        local img_icon = wolf.UnitUIMgr:GetUINode(panel_button_2, "img_icon")
        UIicon.SetIcon(img_icon, 101, icon_names[data.type])
    else
        local label_has = wolf.UnitUIMgr:GetUINode(panel_button_2, "label_has")
        label_has:SetTextStr("")
        local label_have_value = wolf.UnitUIMgr:GetUINode(panel_button_2, "label_have_value")
        label_have_value:SetTextStr("")
        local img_icon = wolf.UnitUIMgr:GetUINode(panel_button_2, "img_icon")
        self:SetIcon(img_icon, type)
        local label_cost = wolf.UnitUIMgr:GetUINode(panel_button_2, "label_cost")
        label_cost:SetTextStr(cost.num)
    end

    local btn_draw = wolf.UnitUIMgr:GetUINode(panel_button_2, "btn_draw")
    UIbtn.MakeBtn(btn_draw, "draw_card_free_draw_x10", function ( ... )
        if self.isAnm then
            return
        end 

        DrawCardMgr.drawCardCtrl:_ResponseDraw(data.type,10,nil,cost)
    end)

    local img_red = wolf.UnitUIMgr:GetUINode(panel_button_2, "img_red")
    self.reds[#self.reds + 1] = img_red
end

function DrawCardViewNew:RefrshToken( tokens )
    Utils.DebugLog("DrawCard","DrawCardViewNew:RefrshToken")
    Utils.DebugLog("DrawCard",tokens)
    local panel = wolf.UnitUIMgr:GetUINode(self.ui, "panel_free_token")
    local token = nil
    local img_token_bg = nil
    local label = nil
    for i=1,#tokens do
        token = tokens[i]
        token = math.max(0,token)
        img_token_bg = wolf.UnitUIMgr:GetUINode(panel, "img_token_"..types[i].."_bg")
        label = wolf.UnitUIMgr:GetUINode(img_token_bg, "label")
        label:SetTextStr(tostring(token))
    end
end

function DrawCardViewNew:RotaryTableAction( table,durtions )
    local durtion = durtions[1]
    local anchor_point = nil
    local img_chassis = wolf.UnitUIMgr:GetUINode(table, "img_chassis")
    img_chassis:RemoveAllAction()
    
    anchor_point = img_chassis:GetAnchorPoint()
    if anchor_point.x ~= 0.5 then
        local pos = img_chassis:GetLocalPos()
        local size = img_chassis:GetSize()
        local scale = img_chassis:GetLocalScale()
        pos.x = pos.x + size.x * scale.x / 2
        pos.y = pos.y + size.y * scale.y / 2
        img_chassis:SetLocalPos(pos)
        img_chassis:SetAnchorPoint(cc.p(0.5,0.5))
    end 

    local img_ball = wolf.UnitUIMgr:GetUINode(table, "img_center/img_ball")
    img_ball:RemoveAllAction()

    anchor_point = img_ball:GetAnchorPoint()
    if anchor_point.x ~= 0.5 then
        local pos = img_ball:GetLocalPos()
        local size = img_ball:GetSize()
        local scale = img_ball:GetLocalScale()
        pos.x = pos.x + size.x * scale.x / 2
        pos.y = pos.y + size.y * scale.y / 2
        img_ball:SetLocalPos(pos)
        img_ball:SetAnchorPoint(cc.p(0.5,0.5))
    end 

    if durtion > 0 then
        local rotate = wolf.DoRotateBy:Create(durtion, 360)
        local action = wolf.DoRepeatForever:Create(rotate)
        img_chassis:RunAction(action)
    end

    durtion = durtions[2]
    if durtion > 0 then
        local rotate = wolf.DoRotateBy:Create(durtion, -360)
        local action = wolf.DoRepeatForever:Create(rotate)
        img_ball:RunAction(action)
    end    
end

local MoveDirctions = {Expansion = 1, Cohesion = -1}
function DrawCardViewNew:SetMidNodeMove( panel,move_dirction,isAnm )
    local panel_mid = wolf.UnitUIMgr:GetUINode(panel, "panel_mid")
    local offset = cc.p(10,10)
    local node = nil
    local pos = nil
    local durtion = 0.1
    local spring_durtion = 0.01
    local decay = 0.2
    node = wolf.UnitUIMgr:GetUINode(panel_mid, "img_left")
    node:RemoveAllAction()
    pos = node:GetLocalPos()
    if isAnm then
        local move_1 = wolf.DoMoveBy:Create(durtion, cc.p(-offset.x * move_dirction,offset.y * move_dirction))
        local reverse = wolf.DoMoveBy:Create(durtion, cc.p(offset.x * move_dirction * decay,-offset.y * move_dirction * decay))
        local move_2 = wolf.DoMoveBy:Create(durtion, cc.p(-offset.x * move_dirction * decay,offset.y * move_dirction * decay))
        local action = wolf.DoSequence:Create(move_1, reverse, move_2)
        node:RunAction(action)
    else
        node:SetLocalPos(cc.p(pos.x - offset.x * move_dirction,pos.y + offset.y * move_dirction))
    end

    node = wolf.UnitUIMgr:GetUINode(panel_mid, "img_right")
    node:RemoveAllAction()
    pos = node:GetLocalPos()
    if isAnm then
        local move_1 = wolf.DoMoveBy:Create(durtion, cc.p(offset.x * move_dirction,offset.y * move_dirction))
        local reverse = wolf.DoMoveBy:Create(durtion, cc.p(-offset.x * move_dirction * decay,-offset.y * move_dirction * decay))
        local move_2 = wolf.DoMoveBy:Create(durtion, cc.p(offset.x * move_dirction * decay,offset.y * move_dirction * decay))
        local action = wolf.DoSequence:Create(move_1, reverse, move_2)
        node:RunAction(action)
    else
        node:SetLocalPos(cc.p(pos.x + offset.x * move_dirction,pos.y + offset.y * move_dirction))
    end

    node = wolf.UnitUIMgr:GetUINode(panel_mid, "img_bottom")
    node:RemoveAllAction()
    pos = node:GetLocalPos()
    if isAnm then
        local move_1 = wolf.DoMoveBy:Create(durtion, cc.p(0,-offset.y * move_dirction))
        local reverse = wolf.DoMoveBy:Create(durtion, cc.p(0,offset.y * move_dirction * decay))
        local move_2 = wolf.DoMoveBy:Create(durtion, cc.p(0,-offset.y * move_dirction * decay))
        local action = wolf.DoSequence:Create(move_1, reverse, move_2)
        node:RunAction(action)
    else
        node:SetLocalPos(cc.p(pos.x,pos.y - offset.y * move_dirction))
    end

end

function DrawCardViewNew:BegainDrawAction( type,callback )
    AudioMgr.PlaySound("draw_card")
    self.mask:Show()
    type = types[type]
    local panel = wolf.UnitUIMgr:GetUINode(self.ui, "panel_"..type)
    self:_StartDrawAction(panel,callback)
end

function DrawCardViewNew:_StartDrawAction( panel,callback )
    local panel_rotary_table = wolf.UnitUIMgr:GetUINode(panel, "panel_rotary_table")
    local img_effects = wolf.UnitUIMgr:GetUINode(panel_rotary_table, "img_center/img_effects")
    UIHelper.RunImageDB(img_effects)
    self:RotaryTableAction(panel_rotary_table,{0.05,27})
    self:SetMidNodeMove(panel_rotary_table,MoveDirctions.Expansion)
    --抽卡时间控制
    local delay = wolf.DoDelayTime:Create(1.17)
    local cal = wolf.DoCallFunc:Create(function ( ... )
        self:RotaryTableAction(panel_rotary_table,{20,27})
        self:SetMidNodeMove(panel_rotary_table,MoveDirctions.Cohesion,true)
        img_effects:Hide()
        --
        local delay = wolf.DoDelayTime:Create(0)
        local cal = wolf.DoCallFunc:Create(function ( ... )
            DrawCardMgr.layout:PlayUser(UIAct.user_0)
            self:_OverAction(panel,callback)
        end)
        local action = wolf.DoSequence:Create(delay, cal)
        self.ui:RunAction(action)
    end)
    local action = wolf.DoSequence:Create(delay, cal)
    self.ui:RunAction(action)
end

function DrawCardViewNew:_OverAction( panel,callback )
    callback()
    local timer = wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
        self.mask:Hide()
    end, 0.5, true)
end

function DrawCardViewNew:SetIcon( icon,type )
    local img_name = nil
    if     type == DrawCardConstants.DrawType.NORMAL then
        img_name = "icon_" .. UIicon.GetIcon(ResourceSign.gold)
    elseif type == DrawCardConstants.DrawType.SUPER then
        img_name = "icon_" .. UIicon.GetIcon(ResourceSign.recruitCoin)
    end
    icon:SetImageScale(1)
    icon:SetImageInfo(img_name)
end

function DrawCardViewNew:SetTextTimerUI( label,leftTime,callback )

    if not leftTime or leftTime <= 0  then
        label:SetTextStr("draw_card_reset_tip")
        return
    end
    if not self.timers then
        self.timers = {}
    end

    leftTime = leftTime / 1000
    local timer = nil
    local idx = #self.timers + 1
    local function UpdateTime(  )

        if leftTime <= 0 then
            timer:TimerOver()
            table.remove(self.timers,idx)
            if callback then
                callback()
            end
            return
        end
        local temp = leftTime
        local day = math.floor(temp / (3600 * 24 ))
        temp = temp - (day *  3600 * 24)
        local hours = math.floor(temp / 3600)
        temp = temp - (hours *  3600)
        local minute = math.floor(temp / 60)
        temp = temp - (minute *  60)
        local seconds =  temp % 60

        local timeText = ""

        if hours > 0  then
            timeText = timeText..string.format("%02d",hours)
            timeText = timeText..":"
        end

        if minute > 0  then
            timeText = timeText..string.format("%02d",minute)
            timeText = timeText..":"
        end

        timeText = timeText..string.format("%02d",seconds)
        timeText = string.format(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_tips"),timeText)
        
        label:SetTextStr(timeText)

        leftTime = leftTime - 1
    end
    
    timer = wolf.TimerMgr:GetInstance():CreateTimer(UpdateTime, 1, false)
    UpdateTime()
    self.timers[idx] = timer
end

--红点
function DrawCardViewNew:ShowRedPoint( idx )
    local red = self.reds[idx]
    red:Show()
end

function DrawCardViewNew:HideRedPoint( idx )
    if not self.reds or (idx and idx > #self.reds) then
        return
    end

    if idx then
        local red = self.reds[idx]
        red:Hide()
    else
        for i=1,#self.reds do
            local red = self.reds[i]
            red:Hide()
        end
    end
end

return DrawCardViewNew