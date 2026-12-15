local EquipmentReplicaView = class("EquipmentReplicaView")

function EquipmentReplicaView:ctor()
	Utils.DebugLog("EquipmentReplica","EquipmentReplicaView:ctor()")
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/equipmentReplica.layout",true)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    local img_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica/img_bg")
    img_bg:Show()

	local box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica/img_bg/box")


    local function PanelShow( evt )
    	local objectData = evt:GetData_object()
        local index = objectData:GetIndex()
        local item = objectData:GetUIControl()
        -- local item = objectData:GetUIControl()
        -- item:Show()
     	self:ShowItemByIdx(index,key)
    end

    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, PanelShow)
    box:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function ( event )
    	self:ActivateItemByIdx(event)
    end)
    box:AddEventLua(Evt.Evt_Core_UI_Box_Page_UnActive, function ( event )
        local idx = event:GetData_int()
        local item = box:GetItemControl(idx)
    	item:RemoveAllAction()
    end)
    box:Hide()

    local left = wolf.UnitUIMgr:GetUINode(img_bg, "panel_left_btn/btn")
    local right = wolf.UnitUIMgr:GetUINode(img_bg, "panel_right_btn/btn")

    UIHelper.SetBoxLRBtnActive(left, right, box, 257)
    self.ui:Hide()
end

function  EquipmentReplicaView:Destory( )
	-- wolf.UnitUIMgr:GetInstance():RemoveUI(self.tip_ui)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function EquipmentReplicaView:ShowViewByDatas( datas,targetIndex )
	local leftNum = datas.tumulusNum
	self:SetLeftChallengeNum(leftNum)
	self:ResetItems(#datas.tumulusList,targetIndex - 1)
    self.ui:Show()
end

function EquipmentReplicaView:ResetItems(itemNum,targetIndex)
	local box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica/img_bg/box")
	box:SetItemNum(itemNum)
	for idx=1,3 do
		self:ShowItemByIdx(idx - 1)
	end

	box:Show()
	if targetIndex > 0 then
		box:SetFirstItem(targetIndex - 1)
        targetIndex = targetIndex + 1
	end

    EquipmentReplicaMgr.SetActiveIndex(math.max(targetIndex , 1))
    self:ActivateItemByIdx()
end

function EquipmentReplicaView:ShowItemByIdx( idx,key )
	local data = EquipmentReplicaMgr.GetDataByIdx(idx + 1)

	if not data then
		return 
	end

	local last_data = EquipmentReplicaMgr.GetDataByIdx(idx)

	key = key or idx

	local level = idx + 1

	local box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica/img_bg/box")
	local item = box:GetItemControl(idx)

	--上
	local img_title_bg = wolf.UnitUIMgr:GetUINode(item, "img_title")
	local label_level = wolf.UnitUIMgr:GetUINode(img_title_bg, "label_level")
	local levelStr = Utils.GetNumTexts( level )
	levelStr = levelStr..wolf.TranslateMgr:GetInstance():GetText("equipment_replica_item_title_tip_level")
	label_level:SetTextStr(levelStr)

    local size = label_level:GetSize()
    local c_size = label_level:GetContentSize()
    if (c_size.x > size.x) or (c_size.x > 124 and c_size.x < size.x) then
        size.x = c_size.x + 20
    else
        size.x = 124
    end
    UIHelper.SetUISize(label_level,size.x)
	local rich_force = wolf.UnitUIMgr:GetUINode(img_title_bg, "rich_force")
	local tipStr = Utils.GenerateHtmlStr(
                {"equipment_replica_item_force_tip", "new_zhanli", 24},
                {tostring(data.fightPower), "new_common_24", 23}
                )
	rich_force:SetTextStr(tipStr)
    rich_force:Hide()

	--中
	local img_equip = wolf.UnitUIMgr:GetUINode(item, "img_equip")
	img_equip:SetImageInfo(data.pic)

	local label_name = wolf.UnitUIMgr:GetUINode(item, "img_name/label")
	label_name:SetTextStr(data.itemName)
    label_name:SetTextTemplate("new_"..Utils.GetQuality(data["quality"]))
	-- Utils.UpdateFontColorByQuality(label_name,data["quality"])

	local isLock = data.isLock
	local img_limit_tip_bg = wolf.UnitUIMgr:GetUINode(item, "img_limit_tip_bg")

	if isLock then
		
		local limit_level = data.playerLv
        local rich_limit_tip = wolf.UnitUIMgr:GetUINode(img_limit_tip_bg, "rich_limit_tip")
        rich_limit_tip:Show()
        wolf.UnitUIMgr:GetUINode(img_limit_tip_bg, "rich_limit_tip_1"):Hide()
        wolf.UnitUIMgr:GetUINode(img_limit_tip_bg, "rich_limit_tip_2"):Hide()
        tipStr = ""

		if last_data.mopUp then
			
		else
            tipStr = string.format(wolf.TranslateMgr:GetInstance():GetText("equipment_replica_item_limit_tip_1"), Utils.GetNumTexts(level - 1))
		end

		local playerLv = ValueModify.GetValue(ValueModify.type.player_lv)

		if playerLv >= limit_level then

		else
            if not last_data.mopUp then
                rich_limit_tip:Hide()
                tipStr = Utils.GenerateHtmlStr( { tipStr , "new_ts4", 30} )
                rich_limit_tip = wolf.UnitUIMgr:GetUINode(img_limit_tip_bg, "rich_limit_tip_1")
                rich_limit_tip:Show()
                rich_limit_tip:SetTextStr(tipStr)
                rich_limit_tip = wolf.UnitUIMgr:GetUINode(img_limit_tip_bg, "rich_limit_tip_2")
                rich_limit_tip:Show()
            end
			tipStr = wolf.TranslateMgr:GetInstance():GetText("equipment_replica_item_limit_tip_2")..tostring(limit_level)
            tipStr = tipStr .. wolf.TranslateMgr:GetInstance():GetText("equipment_replica_item_limit_tip_3") 
		end
        tipStr = Utils.GenerateHtmlStr( { tipStr , "new_ts4", 30} )
        rich_limit_tip:SetTextStr(tipStr)

		img_equip:SetUIState(false)
		img_limit_tip_bg:Show()
	else
		img_equip:SetUIState(true)
		img_limit_tip_bg:Hide()
	end

	local img_lock_action = wolf.UnitUIMgr:GetUINode(item, "img_lock_action")
    local img_lock_effects = wolf.UnitUIMgr:GetUINode(item, "img_lock_effects")
	local fristShow = data.firstShow

	if fristShow then
        -- print("ENTERFRIST")
		img_equip:RemoveAllAction()
		img_equip:SetUIState(false)
        data.firstShow = false
        UIHelper.RunImageDB(img_lock_action,function ( ... )
            img_equip:SetUIState(true)
        end)
		local delay = wolf.DoDelayTime:Create(0.5)
		local cal = wolf.DoCallFunc:Create(function (  )
			UIHelper.RunImageDB(img_lock_effects,function ( ... )
                img_lock_effects:Hide()
            end)
			self:ShowFlyEffects(item)
		end)
		local action = wolf.DoSequence:Create(delay, cal)
	 	img_lock_action:RunAction(action)

	else
        self:HideFlyEffects(item)
        img_lock_effects:Hide()
		img_lock_action:Hide()
	end

	--下
    self:SetFristRewardsItem(data.firstRewards,item,data.mopUp)
	self:SetRewardsItem(data.rewards,item)
end

function EquipmentReplicaView:SetRewardsItem( rewards,root )
	local count = #rewards
	count =  math.min(3,count)
	local img_reward_bg = wolf.UnitUIMgr:GetUINode(root, "img_reward_bg")
    local panel_item_drop = wolf.UnitUIMgr:GetUINode(img_reward_bg, "panel_item_drop")
	-- local reward_item = wolf.UnitUIMgr:GetUINode(panel_item_drop, "item_1")
    -- local itemSize = reward_item:GetSize().x
    -- local interval = 20
    -- local totalWidth = itemSize * count + interval * (count - 1)
    -- local maxAvailableWidth = itemSize * 3 + interval * (3 - 1)
    -- local availableWidth = totalWidth + interval * 4
    -- availableWidth = math.min(maxAvailableWidth,availableWidth)
    -- -- UIHelper.SetUISize(img_reward_bg,availableWidth,img_reward_bg:GetSize().y)
    -- local label_drop_tip = wolf.UnitUIMgr:GetUINode(root, "label_drop_tip")
    -- local label_pos = label_drop_tip:GetLocalPos()
    -- --Bg的位置偏移
    -- local offset = interval + 30
    -- local pos_img = img_reward_bg:GetLocalPos()
    -- Utils.DebugLog("EquipmentReplica","LayoutRewardItems")
    -- Utils.DebugLog("EquipmentReplica",count)
    -- Utils.DebugLog("EquipmentReplica",rewards)
    if count > 2 then
    	Utils.DebugLog("EquipmentReplica","offset = 0")
    	--offset = 0
    end
    -- img_reward_bg:SetLocalPos(cc.p(41 - offset,pos_img.y))

    -- local posX = availableWidth / 2 - totalWidth / 2 + 5
    -- local pos = reward_item:GetLocalPos()
    -- local itemInfo = nil

    for idx=1,3 do
        local reward_item = wolf.UnitUIMgr:GetUINode(panel_item_drop, "item_"..idx)

        if idx <= count then
        	local itemInfo = rewards[idx]
		    UIicon.SetItem(reward_item, UIicon.EquipmentReplicaData(itemInfo))
            -- reward_item:SetLocalPos(cc.p(posX,pos.y))
            reward_item:Show()
            -- posX = posX + itemSize + interval
        else
            reward_item:Hide()
        end
    end
end

function EquipmentReplicaView:SetFristRewardsItem( rewards,root,show_tip )
    local count = #rewards
    count =  math.min(3,count)
    local img_reward_bg = wolf.UnitUIMgr:GetUINode(root, "img_reward_bg")
    local panel_item_first = wolf.UnitUIMgr:GetUINode(img_reward_bg, "panel_item_first")
    local img_tip = wolf.UnitUIMgr:GetUINode(panel_item_first, "img_tip")
    if show_tip then
        img_tip:Show()
    else
        img_tip:Hide()
    end
    -- local reward_item = wolf.UnitUIMgr:GetUINode(panel_item_drop, "item_1")
    -- local itemSize = reward_item:GetSize().x
    -- local interval = 20
    -- local totalWidth = itemSize * count + interval * (count - 1)
    -- local maxAvailableWidth = itemSize * 3 + interval * (3 - 1)
    -- local availableWidth = totalWidth + interval * 4
    -- availableWidth = math.min(maxAvailableWidth,availableWidth)
    -- -- UIHelper.SetUISize(img_reward_bg,availableWidth,img_reward_bg:GetSize().y)
    -- local label_drop_tip = wolf.UnitUIMgr:GetUINode(root, "label_drop_tip")
    -- local label_pos = label_drop_tip:GetLocalPos()
    -- --Bg的位置偏移
    -- local offset = interval + 30
    -- local pos_img = img_reward_bg:GetLocalPos()
    -- Utils.DebugLog("EquipmentReplica","LayoutRewardItems")
    -- Utils.DebugLog("EquipmentReplica",count)
    -- Utils.DebugLog("EquipmentReplica",rewards)
    if count > 2 then
        Utils.DebugLog("EquipmentReplica","offset = 0")
        offset = 0
    end
    -- img_reward_bg:SetLocalPos(cc.p(41 - offset,pos_img.y))

    -- local posX = availableWidth / 2 - totalWidth / 2 + 5
    -- local pos = reward_item:GetLocalPos()
    -- local itemInfo = nil

    for idx=1,3 do
        local reward_item = wolf.UnitUIMgr:GetUINode(panel_item_first, "item_"..idx)

        if idx <= count then
            local itemInfo = rewards[idx]
            UIicon.SetItem(reward_item, UIicon.EquipmentReplicaData(itemInfo))
            -- reward_item:SetLocalPos(cc.p(posX,pos.y))
            reward_item:Show()
            -- posX = posX + itemSize + interval
        else
            reward_item:Hide()
        end
    end
end


function EquipmentReplicaView:ShowUnLockActionByIdx( idx )
	self:ShowItemByIdx(idx)
end

function EquipmentReplicaView:ActivateItemByIdx( event )
	local box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica/img_bg/box")
	local index = nil
    if event then
        index = event:GetData_int() + 1
    else
        index = EquipmentReplicaMgr.GetActiveIndex()
    end

    Utils.DebugLog("EquipmentReplica","ActivateItemByIdx@@@@@@")
    Utils.DebugLog("EquipmentReplica",index - 1)
    if index < 1 then
        return
    end
   	
    local data = EquipmentReplicaMgr.GetDataByIdx(index)

    if not data then
    	return
    end

    local item = box:GetItemControl(index - 1)
    if not data.isLock or data.firstShow then
    	self:ShowFlyEffects(item)
    elseif index then
        self:HideFlyEffects(item)
    end

    EquipmentReplicaMgr.SetActiveIndex(index)

    local func = nil
    local btnStr = nil
    local btn_confirm = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica/img_bg/ui_btn_hy")
    local label = wolf.UnitUIMgr:GetUINode(btn_confirm, "label")
    
    if data.mopUp then
    	func = EquipmentReplicaMgr.TryToMop
    	btnStr = wolf.TranslateMgr:GetInstance():GetText("chapter_saodan")
    else
    	func = EquipmentReplicaMgr.TryToChallenge
    	btnStr = wolf.TranslateMgr:GetInstance():GetText("emperor_bat_challenge")
    end

    if data.isLock then
    	UIbtn.ForbidBtnLarge(btn_confirm)
    else
    	UIbtn.ActiveBtnLarge(btn_confirm)
    end

    UIbtn.MakeBtn(btn_confirm, btnStr, func)

    local left = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica/img_bg/panel_left_btn")
    local right = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica/img_bg/panel_right_btn")

    local num = box:GetItemNum()

    --检查是否隐藏箭头
    if index - 1 < 1 then
    	-- left:Hide()
        left:SetUIState(false)
    else
    	-- left:Show()
        left:SetUIState(true)
    end

    if index - 1 > num - 2 then
    	-- right:Hide()
        right:SetUIState(false)
 	else
 		-- right:Show()
        right:SetUIState(true)
    end
end

function EquipmentReplicaView:SetLeftChallengeNum( num )
	
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_equipmentReplica")
	local root = wolf.UnitUIMgr:GetUINode(layout, "img_bg")
	local rich = wolf.UnitUIMgr:GetUINode(root, "rich_tip")
	local textFontStr = "new_common_24"

	if num < 1 then
		textFontStr = "new_ts4"
	end

	local tipStr = Utils.GenerateHtmlStr(
                {"equipment_replica_limit_tip", "new_ts1", 24},
                {tostring(num), textFontStr, 24}
                )
	rich:SetTextStr(tipStr)

end

function EquipmentReplicaView:ShowTips()
	MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("equipment_replica_item_limit_tip"))
end

function EquipmentReplicaView:HideTips()
	-- body
end

function EquipmentReplicaView:ShowMopRewards( datas )
	Utils.ShowRewards(datas)
end


function EquipmentReplicaView:ShowFlyEffects( target )
	-- target:RemoveAllAction()
	local pos = cc.p(78,242)	
    local img_equip = wolf.UnitUIMgr:GetUINode(target, "img_equip")
    img_equip:RemoveAllAction()
    img_equip:SetLocalPos(pos)

    local up = wolf.DoMoveTo:Create(0.6,cc.p(pos.x ,pos.y + 10))
    local center_1 = wolf.DoMoveTo:Create(0.6,pos)
    local down = wolf.DoMoveTo:Create(0.6,cc.p(pos.x ,pos.y - 10))
    local center_2 = wolf.DoMoveTo:Create(0.6,pos)
    local sq = wolf.DoSequence:Create(up,center_1,down,center_2)
    local action = wolf.DoRepeatForever:Create(sq)
    img_equip:RunAction(action)
end

function EquipmentReplicaView:HideFlyEffects( target )
    local pos = cc.p(78,242)
    local img_equip = wolf.UnitUIMgr:GetUINode(target, "img_equip")
    img_equip:RemoveAllAction()
    img_equip:SetLocalPos(pos)
end

return EquipmentReplicaView
