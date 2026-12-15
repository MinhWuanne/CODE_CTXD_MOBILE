local SignInView = class("SignInView")

local SignInMgr = nil

function SignInView:ctor( mgr )
	SignInMgr = mgr
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/sign_in.layout",true)
	wolf.UnitUIMgr:GetInstance():HideUI(self.ui)
	local layout = wolf.UnitUIMgr:GetUINode(self.ui,"Layout")
	local box = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_left/box_reward")
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowLeftItem(...)
    end)

	box = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_right/box")
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowRightItem(...)
    end)

	local btn_reward = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_left/btn_reward")
	UIbtn.MakeBtn(btn_reward, "mission_reward_bt_info_2", function ( ... )
		SignInMgr:TryToGetRewards("Total",self.totalRewards)
	end)

	local btn_close = wolf.UnitUIMgr:GetUINode(layout,"panel/img_top_right/btn_close")
	btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		PageMgr.CloseView()
	end)
end

function SignInView:Over( )
	SignInMgr = nil
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function SignInView:Refresh( datas )
	local dailyReward = datas.dailyReward
	local numReward = datas.numReward
	self.totalRewards = numReward.rewardList
	local max = numReward.curMonthSignNum
    local count = numReward.TotalSignNum
	local layout = wolf.UnitUIMgr:GetUINode(self.ui,"Layout")
    local box = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_left/box_reward")
    box:SetItemNum(#numReward.rewardList)
    local label_title = wolf.UnitUIMgr:GetUINode(layout,"panel/label_title")
    label_title:SetTextStr(tostring(datas.month))
    local img_titile = wolf.UnitUIMgr:GetUINode(layout,"panel/img_titile")
    img_titile:SetLocalPos(cc.p(label_title:GetLocalPos().x + label_title:GetContentSize().x + 5,img_titile:GetLocalPos().y))
    local btn_reward = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_left/btn_reward/btn") 
    local state = false
    if count >= numReward.nextNum then
    	state = true
    end
    btn_reward:SetUIState(state)

    local label = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_left/img_pro_bg/label")
    label:SetTextStr(count.."/"..numReward.nextNum)

    box = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_right/box")
    box:SetItemNum(#dailyReward)
    self:SetCountTip(max)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
end

function SignInView:SetCountTip( count ) 
	local tip = Utils.GenerateHtmlStr({tostring(count),"new_ts2",24})
	tip = Common.DialogBox_Str("sign_in_count_tip", tip)

	local layout = wolf.UnitUIMgr:GetUINode(self.ui,"Layout")
	local rich_count_tip = wolf.UnitUIMgr:GetUINode(layout,"panel/rich_count_tip")
	rich_count_tip:SetTextStr(tip)
end

function SignInView:ShowLeftItem( evt )
	local idx = nil
    local ui = nil

    local layout = wolf.UnitUIMgr:GetUINode(self.ui,"Layout")

    local box = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_left/box_reward")

    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = box:GetItemControl(idx)
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
    end
    local data = SignInMgr:GetCountData( idx + 1 )
   	UIicon.SetItem(ui,UIicon.RwdData3ItemData(data))
end

function SignInView:ShowRightItem( evt )
	local idx = nil
    local ui = nil

    local layout = wolf.UnitUIMgr:GetUINode(self.ui,"Layout")
    local box = wolf.UnitUIMgr:GetUINode(layout,"panel/panel_right/box")

    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = box:GetItemControl(idx)
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
    end

    local data = SignInMgr:GetDailyData(idx + 1)
    local reward = data.reward
    local isReceived = data.isReceived
    local vipIsReceived = data.vipIsReceived
    local needVipLv = data.needVipLv
    local todayReward = data.todayReward
    local visible = false
    local mask = wolf.UnitUIMgr:GetUINode(ui,"mask")
    local label_reward = wolf.UnitUIMgr:GetUINode(ui,"label_reward")
    local texts = "sign_in_reward_tip"
    local vip = ValueModify.GetValue(ValueModify.type.player_vip)
    if isReceived then
    	if todayReward and not vipIsReceived then
    		texts = "sign_in_reward_next_tip"
    		visible = true
    	end
    	mask:Show()
    else
    	if todayReward then
    		visible = true
    	end
    	mask:Hide()
    end

    local btn = wolf.UnitUIMgr:GetUINode(ui,"btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local rewards = clone(reward)
    	if isReceived and needVipLv > vip then

            local title = "kindom_battle_dialogbox_info_19"

            local tips = Utils.GenerateHtmlStr(
                {"sign_in_vip_tip","new_common",25}
            )
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack(title, tips, nil, "san_slg_common_ok", function ( ... )
                SignInMgr:EnterVip()
            end ))
    	else
            --双倍奖励
            if not isReceived and needVipLv > 0 and vip >= needVipLv then
                rewards[1].num = rewards[1].num * 2
            end
    		SignInMgr:TryToGetRewards("Daily",rewards)
    	end
    end)
    label_reward:SetTextStr(texts)
    if visible then
    	btn:Show()
    	label_reward:Show()
        self:ShowFinishEffects(ui)
    else
    	label_reward:Hide()
        self:HideFinishEffects(ui)
    	btn:Hide()
    end

    
   	local panel_left_top = wolf.UnitUIMgr:GetUINode(ui,"panel_left_top")
   	panel_left_top:Show()
    if needVipLv < 1 then
    	panel_left_top:Hide()
    else
    	local label_vip_level = wolf.UnitUIMgr:GetUINode(panel_left_top,"panel_tip/label_vip_level")
    	label_vip_level:SetTextStr(tostring(needVipLv))
    end

    local item = wolf.UnitUIMgr:GetUINode(ui,"item")
    UIicon.SetItem(item,UIicon.RwdData3ItemData(reward[1]))
end

function SignInView:ShowFinishEffects( item )
    local speed = 100
    print("SignInView:ShowFinishEffects")
    local img_effect = wolf.UnitUIMgr:GetUINode(item,"img_effect")
    img_effect:SetLocalPos(cc.p(-4,0))
    local ui = wolf.UnitUIMgr:GetUINode(item,"item")
    local function CompleteEffect()
        local xTime = img_effect:GetSize().x / speed
        local yTime = img_effect:GetSize().y / speed
        local moveAction1 = wolf.DoMoveBy:Create(xTime, cc.p(ui:GetSize().x, 0))
        local mvoeActoin2 = wolf.DoMoveBy:Create(yTime, cc.p(0, ui:GetSize().y))
        local moveAction3 = wolf.DoMoveBy:Create(xTime, cc.p(-ui:GetSize().x, 0))
        local mvoeActoin4 = wolf.DoMoveBy:Create(yTime, cc.p(0, -ui:GetSize().y ))
        local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
        local repeatForver = wolf.DoRepeatForever:Create(sequence)
        return repeatForver
    end

    local action = CompleteEffect()
    img_effect:RunAction(action)
    img_effect:Show()
end

function SignInView:HideFinishEffects( item )
    print("SignInView:HideFinishEffects")
    local img_effect = wolf.UnitUIMgr:GetUINode(item,"img_effect")
    img_effect:RemoveAllAction()
    img_effect:Hide()
end

return SignInView