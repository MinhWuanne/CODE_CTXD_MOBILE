local UIDialogSelectRewards = class("UIDialogSelectRewards",require "src.app.common.view.UIDialogNew")

-- local function RequestRewards( selects,rewards,vid,_num )
--     local recv = function ( evt_data )
--         local recv_data = Network.RecvEvt(evt_data)
--         if UserDefine.MsgRecvOK == recv_data.state then
--             Utils.ShowRewards(rewards)
--         else

--         end

--     end
--     local ret = nil
--     local params = {bagVid = vid , indexes = table.concat(selects,","),num = _num}

--     ret = Network.Send_A_2("bag@useOptionalChest",params,recv)
-- end

function UIDialogSelectRewards:ctor()
    self.super.ctor(self, DialogType.tishi)
    self.selects = {}
end

function UIDialogSelectRewards:Start(rewards, rewardNum, footIcon, closeCallback,title,tip,un_select_tip,box_num)
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/ui_dialog_select_rewards.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_root")
    self.bg = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_root/img_bg")
    title = title or "town_hall_info_11"
    self.bagVid = rewards.bagVid
    rewards.bagVid = nil
    if rewardNum == 0 then
        rewardNum = #rewards
    end
    Utils.DebugLog("Seven",rewards)
    self.rewardNum = rewardNum
    un_select_tip = un_select_tip or "seven_select_reward_tip"

    --检查pic 以防里面混杂了buff
    for i=1,#rewards do
        local reward = rewards[i]
        if not reward.pic or #reward.pic < 3 then
            reward.pic = UIicon.GetPic( reward.name )
        end
    end

    local function confirm( )
    	AudioMgr.PlaySound(AudioMgr.UISound.Award)
    	if #self.selects ~= rewardNum then
			MessageInfo.ShowMsgError(un_select_tip)
    		return
    	end
        self.isConfirm = true
    	PageMgr.CloseView()
        GuideMgr.CheckShow()
    end

    for _, itemData in pairs(rewards) do
        itemData.point = false
        itemData.usename = true
        itemData.tip = true
        itemData.btn = false
    end

    local boxRewards = wolf.UnitUIMgr:GetUINode(self.root, "panel/box")
    local function SetRewardItem(event)
        local item = event:GetData_object()
        local index = item:GetIndex()
        local ui = item:GetUIControl()
        item = wolf.UnitUIMgr:GetUINode(ui, "item")

        local panel_tip = wolf.UnitUIMgr:GetUINode(ui, "panel_tip")
        if rewards[index + 1].notOpenedReason then
            print(rewards[index + 1].notOpenedReason)
            local rich = wolf.UnitUIMgr:GetUINode(panel_tip, "rich")
            rich:SetTextStr(Utils.GenerateHtmlStr(
                {rewards[index + 1].notOpenedReason,"new_ts4",24}
            ))
            panel_tip:Show()
        else
            panel_tip:Hide()
        end

        local data = UIicon.SacrificeRwdData(rewards[index + 1])
        if rewards[index + 1].heroInfo then
            data.pic = rewards[index + 1].heroInfo.pic
            local hero_datas = Config.GetDataWithId("hero", "champ_id")
            data.quality = tonumber(hero_datas[tostring(rewards[index + 1].heroInfo.champId)].aptitude)
        end

        data.itemId = data.itemId or data.id
        local itemData = UIicon.SacrificeRwdData(data)
        if rewards[index + 1].needNum then
            itemData.need = rewards[index + 1].needNum
        end
        UIicon.SetItem(item, itemData)

        local btn_select_box = wolf.UnitUIMgr:GetUINode(ui, "btn_select_box")
        btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
            if rewards[index + 1].notOpenedReason then
                MessageInfo.ShowMsgError(rewards[index + 1].notOpenedReason)
                return
            end
        	self:ClickSelect(index)
        end)
        local img_select = wolf.UnitUIMgr:GetUINode(btn_select_box, "img_select")
        img_select:Hide()
    end

    boxRewards:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, SetRewardItem)
    boxRewards:SetItemNum(#rewards)

    self.super.Start(self, self.root, false, true, nil, false, false, self.bg)
    self:SetTitle(title)
    self.num = 1
    self.box_num = box_num or 1
    self:_StartAnim(#rewards)
    GuideMgr.CheckShow()

    local reward_tip = tip or string.format(wolf.TranslateMgr:GetInstance():GetText("seven_seven_select_reward_tip"),
                                wolf.TranslateMgr:GetInstance():GetText("battle_begin_fog_level_"..#rewards),
                                wolf.TranslateMgr:GetInstance():GetText("battle_begin_fog_level_"..rewardNum))

    local label_tip = wolf.UnitUIMgr:GetUINode(self.root, "label_tip")
    label_tip:SetTextStr(reward_tip)

    local panel_num = wolf.UnitUIMgr:GetUINode(self.root, "panel_num")
    panel_num:Hide()
    self.editbox_num = wolf.UnitUIMgr:GetUINode(panel_num, "panel_edit/EditBox_num")
    self.btn_add = wolf.UnitUIMgr:GetUINode(panel_num, "panel_edit/Btn_add")
    self.btn_remove = wolf.UnitUIMgr:GetUINode(panel_num, "panel_edit/Btn_remove")
    self.btn_add_10 = wolf.UnitUIMgr:GetUINode(panel_num, "Btn_add_10")
    self.btn_remove_10 = wolf.UnitUIMgr:GetUINode(panel_num, "Btn_remove_10")

    self.editbox_num:AddEventLua(Evt.Evt_Core_UI_EditBox_Text_Changed, function() self:OnEditBoxNumChanged_() end)
    self.btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:Add1_() end)
    self.btn_remove:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:Remove1_() end)
    self.btn_add_10:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:Add10_() end)
    self.btn_remove_10:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:Remove10_() end)

    self:SetBtn("san_slg_btn_common_ok", confirm)
    self._closeCallback = closeCallback

    if self.bagVid then
        self._closeCallback = function ( selects )
            local results = {}
            if rewardNum > #selects then
                return
            end
            for i=1,#selects do
                selects[i] = selects[i] + 1
                local idx = selects[i]
                local reward = rewards[idx]
                results[#results + 1] = reward
            end
            Utils.RequestChestRewards(selects,results,self.bagVid,closeCallback, self.num)
        end
        self:SetNum_(1)
        panel_num:Show()
    end
end

function UIDialogSelectRewards:Over()
    if self.isPlaying then
        self:_StopAnim()
    end
    self.super.Over(self)
end

function UIDialogSelectRewards:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)

    if not self.isConfirm then
        self.selects = {}
    end

    if self._closeCallback then
    	return self._closeCallback(self.selects)
    end

end

function UIDialogSelectRewards:_StartAnim(rewardNum)
    local function PlayBeforeBox(callback)
        if callback then callback() end
    end

    local function PlayBox(callback)
        self.timerPlayRewardItem = wolf.TimerMgr:GetInstance():CreateTimer(function()
            self._PlayOneRewards()
        end, 0.3, false)
    end

    local function PlayAfterBox(callback)
    end

    PlayBeforeBox(PlayBox(PlayAfterBox(function()
        self.isPlaying = false
    end)))

    self.isPlaying = true
end

function UIDialogSelectRewards:_StopAnim()
    if self.timerPlayRewardItem then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timerPlayRewardItem)
        self.timerPlayRewardItem = nil
    end

    self.isPlaying = false
end

function UIDialogSelectRewards:_PlayOneRewards()
end

function UIDialogSelectRewards:ClickSelect( idx )
	
	for i=1,#self.selects do
		if idx == self.selects[i] then
			self:_UnSelectReward(idx)
			return
		end
	end

	-- if #self.selects >= self.rewardNum then
	-- 	Utils.DebugLog("Seven",#self.selects)
	-- 	Utils.DebugLog("Seven",self.rewardNum)
	-- 	MessageInfo.ShowMsgError("seven_select_limit_reward_tip")
	-- 	return
	-- end

	self:_SelectReward(idx)
end

function UIDialogSelectRewards:_SelectReward( idx )
	local box = wolf.UnitUIMgr:GetUINode(self.root, "panel/box")
	local item = box:GetItemControl(idx)
	local img_select = wolf.UnitUIMgr:GetUINode(item, "btn_select_box/img_select")
	img_select:Show()

    if #self.selects == self.rewardNum then
        table.insert(self.selects,1,idx)
        idx = self.selects[#self.selects]
        self:_UnSelectReward( idx )
    else
        self.selects[#self.selects + 1] = idx
    end 

end

function UIDialogSelectRewards:_UnSelectReward( idx )
	local box = wolf.UnitUIMgr:GetUINode(self.root, "panel/box")
	local item = box:GetItemControl(idx)
	local img_select = wolf.UnitUIMgr:GetUINode(item, "btn_select_box/img_select")
	img_select:Hide()

	for i=1,#self.selects do
		if idx == self.selects[i] then
			table.remove(self.selects,i)
			return
		end
	end
end

--获取确认以电脑的按钮
function UIDialogSelectRewards:GetConfirmBtn()
    return wolf.UnitUIMgr:GetUINode(self.root, "Btn_ok/btn")
end

function UIDialogSelectRewards:Add1_()
    self:SetNum_(self.num + 1)
end

function UIDialogSelectRewards:Remove1_()
    self:SetNum_(self.num - 1)
end

function UIDialogSelectRewards:Add10_()
    self:SetNum_(self.num + 10)
end

function UIDialogSelectRewards:Remove10_()
    self:SetNum_(self.num - 10)
end

function UIDialogSelectRewards:OnEditBoxNumChanged_()
    self:SetNum_(tonumber(self.editbox_num:GetText()))
end

function UIDialogSelectRewards:SetNum_(num)
    print("SetNum_")
    print(num)
    if not num then num = 1 end
    if num < 1 then num = 1 end

    if num > self.box_num then num = self.box_num end
    self.num = num

    self.editbox_num:RemoveEventLua(Evt.Evt_Core_UI_EditBox_Text_Changed)
    self.editbox_num:SetText(self.num.."/"..self.box_num)
    self.editbox_num:AddEventLua(Evt.Evt_Core_UI_EditBox_Text_Changed, function() self:OnEditBoxNumChanged_() end)
end


return UIDialogSelectRewards