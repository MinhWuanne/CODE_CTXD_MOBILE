local UnchartedView = class("UnchartedView")

function UnchartedView:ctor( )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/uncharted.layout")
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_left = wolf.UnitUIMgr:GetUINode(layout, "panel_left")
    self.box = wolf.UnitUIMgr:GetUINode(panel_left, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:ShowBtnItem(evt) end)

    local panel_right = wolf.UnitUIMgr:GetUINode(layout, "panel_right")
    self.panel_right = panel_right
    self.panel_reward = wolf.UnitUIMgr:GetUINode(panel_right, "panel_reward")

    local btn_help = wolf.UnitUIMgr:GetUINode(panel_right, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowRule()
    end)

    self.target_chest = wolf.UnitUIMgr:GetUINode(panel_right, "img_top/img_chest")
    self.chest = wolf.UnitUIMgr:GetUINode(self.target_chest, "img")
    local size = self.chest:GetSize()
    local pos = self.chest:GetLocalPos()
    self.chest:SetAnchorPoint(cc.p(0.5,0.5))
    self.chest:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
    self.chest:Show()
    self.chest_pos = self.chest:GetLocalPos()

    self.panel_chest = wolf.UnitUIMgr:GetUINode(panel_right, "panel_chest")
    self.move_chest = wolf.UnitUIMgr:GetUINode(self.panel_chest, "move_chest")

    self._chest_pos = cc.p(0,0)
    self.move_chest:AddEventLua(Evt.Evt_Core_UI_Move_Move,function ( evt )
        self._chest_pos = evt:GetData_pos()
        local rect = self.recycle:GetAABBRect()
        rect.width = rect.w
        rect.height= rect.h
        if cc.rectContainsPoint(rect,self._chest_pos) then 
            self:ShowAct()
        else
            self:HideAct()
        end
    end)
    self.move_chest:AddEventLua(Evt.Evt_Core_UI_Move_Release,function ( evt )
        self:CheckPos(evt)
    end)

    local btn_tavern = wolf.UnitUIMgr:GetUINode(panel_right, "btn_tavern")
    btn_tavern:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowTip()
    end)

    local btn_store = wolf.UnitUIMgr:GetUINode(panel_right, "btn_store")
    btn_store:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        UnchartedMgr.EnterStore()
    end)

    self.panel_cost = wolf.UnitUIMgr:GetUINode(panel_right, "panel_cost")

    self.select_idx = 1

    local top = wolf.UnitUIMgr:GetUINode(panel_left, "panel_top/btn_arr")
    local bottom = wolf.UnitUIMgr:GetUINode(panel_left, "panel_bottom/btn_arr")

    top:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()-150, false)
    end)
    bottom:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()+150, false)
    end)

    local function BoxChangeScroll(event)
        local isTail = self.box:IsOnTail()
        local isHead = self.box:IsOnHead()
        if isTail and isHead then
            top:SetUIState(false)
            bottom:SetUIState(false)
        elseif isHead and not isTail then
            bottom:SetUIState(true)
            top:SetUIState(false)
        elseif isTail and not isHead then
            bottom:SetUIState(false)
            top:SetUIState(true)
        elseif not isTail and not isHead then
            bottom:SetUIState(true)
            top:SetUIState(true)
        end
        local num = self.box:GetItemNum()
        if num < 3 then
            bottom:SetUIState(false)
            top:SetUIState(false)
        end
    end
    self.box:GetScroll():SendEvtWhenChange()
    self.box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()

    local img_bg = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_top/img_bg")
    local size = img_bg:GetSize()
    local pos = img_bg:GetLocalPos()
    img_bg:SetAnchorPoint(cc.p(0.5,0.5))
    img_bg:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
    self.recycle = img_bg

    local img_border = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_top/img_border")
    local size = img_border:GetSize()
    local pos = img_border:GetLocalPos()
    img_border:SetAnchorPoint(cc.p(0.5,0.5))
    img_border:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))

    self:PlayRoateAction()
end

function UnchartedView:Over( )
    self.ui:RemoveAllAction()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function UnchartedView:ShowViewByData( data,select_idx )
    data.lotteryList = data.lotteryList or {}
    self.box:SetItemNum(#data.lotteryList)
    self.res_num = data.myResource[1].num
    self.res_max = data.myResource[2].num

    if #data.lotteryList < 1 then
        self.panel_reward:Hide()
        self.panel_chest:Hide()
    else
        self.panel_reward:Show()
        self.panel_chest:Show()
        self:Select(select_idx)
    end
end

function UnchartedView:ShowBtnItem( evt )

    local objectData = evt:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()

    -- local data = nil
    local img_select = wolf.UnitUIMgr:GetUINode(item, "select")
    if index == self.select_idx then
        img_select:Show()
    else
        img_select:Hide()
    end

    local btn = wolf.UnitUIMgr:GetUINode(item, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                self:Select(index)
            end)

    local label_name = wolf.UnitUIMgr:GetUINode(item, "label_name")
    label_name:SetTextStr("uncharted_name_"..index)

end

--[[
    外部调用
]]
function UnchartedView:Select( idx )
    idx = idx or self.select_idx
    local data = nil
    local item = nil
    if self.select_idx then
        item = self.box:GetItemControl(self.select_idx - 1)
        local img_select = wolf.UnitUIMgr:GetUINode(item, "select")
        img_select:Hide()
    end

    self.select_idx = idx

    item = self.box:GetItemControl(self.select_idx - 1)
    local img_select = wolf.UnitUIMgr:GetUINode(item, "select")
    img_select:Show()

    data = UnchartedMgr.GetLotteryListItem(self.select_idx)

    self:UpdateRightView(data)
end

function UnchartedView:UpdateRightView( data )
    self:UpdateReward(data.rewardList)
    self:UpdateCost(data)
    self:ShowMove()
    self:HideAct()
end

function UnchartedView:UpdateReward( rewards )
    for i=1,4 do
        local data = rewards[i]
        local item = wolf.UnitUIMgr:GetUINode(self.panel_reward, "item"..i)
        if data then
            data = UIicon.SacrificeRwdData(data)
            data.usename = false
            data.num = -1
            UIicon.SetItem(item,data)
            item:Show()
        else
            item:Hide()
        end
    end
end

function UnchartedView:UpdateCost( data )
    local cost = data.costList[1].num
    local have = self.res_num
    local label_name = wolf.UnitUIMgr:GetUINode(self.panel_chest, "label_name")
    label_name:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("uncharted_chest_name"),data.intro))
    local label_cost = wolf.UnitUIMgr:GetUINode(self.panel_chest, "label_cost")
    label_cost:SetTextStr(tostring(cost))
    if have >= cost then
        label_cost:SetTextTemplate("new_touxiang_caozuo")
    else
        label_cost:SetTextTemplate("new_ts4")
    end
    local rich_cost = wolf.UnitUIMgr:GetUINode(self.panel_cost, "img_token_coin_bg/rich_cost")
    local temp = "new_ts4"
    local rich_str = Utils.GenerateHtmlStr(
            {have,"new_common_24",24},
            {"/","new_common_24",24},
            {self.res_max,"new_common_24",24}
        )
    rich_cost:SetTextStr(rich_str)
end

function UnchartedView:CheckPos( evt )
    local point = self._chest_pos
    local rect = self.recycle:GetAABBRect()
    rect.width = rect.w
    rect.height= rect.h

    if cc.rectContainsPoint(rect,point) then 
        self:OpenChest()
    else
        MessageInfo.ShowMsgError("uncharted_chest_tip")
    end
end

function UnchartedView:OpenChest( )
    local data = UnchartedMgr.GetLotteryListItem(self.select_idx)
    UnchartedMgr.DoPray(data.id)
end

function UnchartedView:PlayRoateAction(  )
    local img_bg = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_top/img_bg")
    img_bg:RemoveAllAction()

    local rotate = wolf.DoRotateBy:Create(40, 360)
    local action = wolf.DoRepeatForever:Create(rotate)
    img_bg:RunAction(action)

    local img_border = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_top/img_border")
    img_border:RemoveAllAction()

    local rotate = wolf.DoRotateBy:Create(180, -360)
    local action = wolf.DoRepeatForever:Create(rotate)
    img_border:RunAction(action)
end

function UnchartedView:ShowAct(  )
    if self.acting then
        return
    end
    self.ui:RemoveAllAction()
    self.acting = true
    local img_halo = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_top/img_halo")
    img_halo:Show()
    local cb = nil
    local _cb = nil
    cb =  function (  )
        UIHelper.RunImageDB(img_halo,cb)
    end
    UIHelper.RunImageDB(img_halo,cb)

    local panel_halo = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_bottom/panel_halo")
    panel_halo:Show()

    local img_halo_border = wolf.UnitUIMgr:GetUINode(panel_halo, "img_halo_border")
    _cb =  function (  )
    print("_cb")
        UIHelper.RunImageDB(img_halo_border,_cb)
        MainUI.DelayCal(_cb,4.8,self.ui)
    end
    _cb()
    -- UIHelper.RunImageDB(img_halo_border,_cb)
end

function UnchartedView:HideAct( )
    local img_halo = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_top/img_halo")
    img_halo:Hide()

    local panel_halo = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_bottom/panel_halo")
    panel_halo:Hide()
    self.acting = false
end

function UnchartedView:PlayOpenChestAction( )
    self:HideMove()
    self:ShakeScreen()
    self:ShakeChest()
    local img = wolf.UnitUIMgr:GetUINode(self.target_chest, "img")
    img:Show()
end

function UnchartedView:ShakeScreen( ... )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    layout:PlayUser(UIAct.user_0)
end

function UnchartedView:ShakeChest( ... )
    local img_cohesion = wolf.UnitUIMgr:GetUINode(self.panel_chest, "img_cohesion")
    UIHelper.RunImageDB(img_cohesion)
    local duration = 0.5
    local turn = 4
    local offset = 30
    local img = wolf.UnitUIMgr:GetUINode(self.target_chest, "img")
    local pos = img:GetLocalPos()
    local weak = 0.8
    local temp = nil
    local trun_left_bottom = nil
    local trun_right_top = nil
    local trun_left_top = nil
    local trun_right_bottom = nil

    local actions = {}
    for i=1,turn do
        temp = weak
        actions[#actions + 1] = self:GetMoveAct(img,cc.p(pos.x - offset * temp, pos.y - offset * temp ),duration / turn / 7)
        temp = temp * temp

        actions[#actions + 1] = self:GetMoveAct(img,cc.p(pos.x + offset * temp, pos.y + offset * temp ),duration / turn / 7)
        temp = temp * temp

        actions[#actions + 1] = self:GetMoveAct(img,cc.p(pos.x - offset * temp, pos.y - offset * temp ),duration / turn / 7)
        temp = temp * temp

        actions[#actions + 1] = self:GetMoveAct(img,cc.p(pos.x - offset * temp, pos.y + offset * temp ),duration / turn / 7)
        temp = temp * temp

        actions[#actions + 1] = self:GetMoveAct(img,cc.p(pos.x + offset * temp, pos.y + offset * temp ),duration / turn / 7)
        temp = temp * temp

        actions[#actions + 1] = self:GetMoveAct(img,cc.p(pos.x + offset * temp, pos.y - offset * temp ),duration / turn / 7)
        temp = temp * temp

        actions[#actions + 1] = self:GetMoveAct(img,cc.p(pos.x - offset * temp, pos.y + offset * temp ),duration / turn / 7)
    end
    actions[#actions + 1] = self:GetMoveAct(img,pos,duration / turn )
    local action = wolf.DoSequence:Create(unpack(actions))
    action:AddEventLua(Evt.Evt_Core_DoAction_Over, function ( ... )
        img_cohesion:Hide()
        self:OpenChestEffects()
    end)
    img:RunAction(action)
end

function UnchartedView:GetMoveAct(node,targetPos,duration,scale )
    local ui_scale = node:GetLocalScale()
    scale = scale or ui_scale.x
    -- Utils.DebugLog("_MainUI","_MainUI.MoveTo(node,targetPos,duration,callback)")
    local moveAction = wolf.DoMoveTo:Create(duration, targetPos)
    local scaleAction = wolf.DoScaleTo:Create(duration, scale)
    local easeMoveAction = wolf.DoEaseInOut:Create(moveAction, 2)
    local easeScaleAction = wolf.DoEaseInOut:Create(scaleAction, 2)
    local actionRoot = wolf.DoSpawn:Create(easeMoveAction, easeScaleAction)
    return actionRoot
end

function UnchartedView:OpenChestEffects(  )

    local img_chest_effect = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_top/img_chest_effect")
    UIHelper.RunImageDB(img_chest_effect)

    local pos = self.chest:GetLocalPos()
    local scale = self.chest:GetLocalScale().x
    local duration = 0.1
    local reverse_duration = 0.1

    local function Reverse(  )
        self.chest:SetImageInfo("honorChest_2_open")
        self.chest:SetAnchorPoint(cc.p(0.5,0.5))
        self.chest:SetLocalPos(self.chest_pos)
        MainUI.MoveTo(self.chest,pos,reverse_duration,function ( ... )
            self.chest:SetImageInfo("honorChest_2_close")
            self.chest:SetAnchorPoint(cc.p(0.5,0.5))
            self.chest:SetLocalPos(self.chest_pos)
            UnchartedMgr.ShowRewards()
        end,scale)
    end
    MainUI.MoveTo(self.chest,pos,duration,function ( ... )
        MainUI.DelayCal(Reverse,0.05)
    end,scale * 2)
end

function UnchartedView:GetScalePos( node,scale )
    local cur_pos = node:GetLocalPos()
    local _scale = node:GetLocalScale().x
    local size = node:GetSize()
    local pos = cc.p(cur_pos.x + size.x * (_scale / 2) - size.x * scale / 2,cur_pos.y + size.y * (_scale / 2) - size.y * scale / 2)
    return pos
end

function UnchartedView:ShowMove(  )
    local img = wolf.UnitUIMgr:GetUINode(self.target_chest, "img")
    img:Hide()
    self.move_chest:Show()
end

function UnchartedView:HideMove(  )
    local img = wolf.UnitUIMgr:GetUINode(self.target_chest, "img")
    img:Show()
    self.move_chest:Hide()
end

function UnchartedView:ShowRule(  )
    PageMgr.OpenView("src.app.uncharted.view.UnchartedRuleView", nil,{self.ui})
end

function UnchartedView:ShowTip(  )
    PageMgr.OpenView("src.app.uncharted.view.UnchartedTipView", nil,{self.ui})
end

return UnchartedView