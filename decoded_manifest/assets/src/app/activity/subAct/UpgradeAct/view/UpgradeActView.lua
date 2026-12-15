local UpgradeActView = class("UpgradeActView")

function UpgradeActView:ctor( owner )
	self.owner = owner

	self.ui = wolf.UnitUIMgr:GetUINode(ActivityMgr.view.root, "panel_activty/panel_upgrade")
	self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box_item")
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowItem(event,nil)
    end)

	self.panel_card = wolf.UnitUIMgr:GetUINode(self.ui, "panel_card")
    local icon = wolf.UnitUIMgr:GetUINode(self.panel_card, "panel_hero_card/clip/icon")
    icon:SetImageFileInfo("Data/Art/Frame/pic/miniCard.module")
    icon:SetLocalScale(cc.p(1.2,1.2))
	self.label_tip = wolf.UnitUIMgr:GetUINode(self.ui, "label_tip")
    self.ui:Show()
end

function UpgradeActView:Over(  )
    self.ui:Hide()
end

function UpgradeActView:Refresh( datas )
	local time = datas.leftTime
	local rewards = datas.rewardList
	self.box:SetItemNum(#rewards - 1)
    self:ShowHeroCard(rewards[#rewards],#rewards)
	ActivityMgr.SetTime(time)
end

function UpgradeActView:ShowItem( evt )
	local item = evt:GetData_object()
    local idx = item:GetIndex()
    local data = self.owner:GetDataByIdx(idx + 1)
    local opened = data.opened
    local isReceived = data.isReceived
    local notOpenedReason = data.notOpenedReason
    local item_info = data.itemInfo

    local ui = item:GetUIControl()
    local panel_select = wolf.UnitUIMgr:GetUINode(ui, "panel_select")
    panel_select:Hide()

    if opened and not isReceived then
        self:ShowTipEffect(ui)
    else
        self:HideTipEffect(ui)
    end

    local panel = wolf.UnitUIMgr:GetUINode(ui, "panel")
    panel:SetUIState(not isReceived)

    local img_split = wolf.UnitUIMgr:GetUINode(panel, "img_split")
    --img_split:Hide()
    img_split:SetUIState(not isReceived)

    local img_have = wolf.UnitUIMgr:GetUINode(ui, "img_have")
    img_have:Hide()

    if isReceived then
        img_have:Show()
    end

    local label_limit_tip = wolf.UnitUIMgr:GetUINode(ui, "panel/label_limit_tip")
    label_limit_tip:SetTextStr(notOpenedReason)
    label_limit_tip:Show()
    local item = wolf.UnitUIMgr:GetUINode(ui, "panel/item")
    UIicon.SetItem(item,UIicon.RwdData3ItemData(item_info))

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:Show()

    self:AddButtonEvent(btn,UIicon.RwdData3ItemData(item_info),function ( ... )
        if not opened then
            MessageInfo.ShowMsgError(notOpenedReason) 
            return
        end
        self.owner:TryToGetRewards(idx + 1)
    end)

    -- btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    --     if not opened then
    --         MessageInfo.ShowMsgError(notOpenedReason) 
    --         return
    --     end
    --     self.owner:TryToGetRewards(idx + 1)
    -- end)

    if isReceived then
      btn:Hide()
    end
end

function UpgradeActView:ShowHeroCard( data,idx )
	 local opened = data.opened
    local isReceived = data.isReceived
    local notOpenedReason = data.notOpenedReason
    local item_info = data.itemInfo
    local hero_info = item_info.heroInfo
    local quality = math.max(hero_info.aptitude,1)
    local static_data = Config.GetData("hero")

    local img_have = wolf.UnitUIMgr:GetUINode(self.panel_card, "img_have")
    img_have:Hide()

    if isReceived then
        img_have:Show()
    end

    local panel_select = wolf.UnitUIMgr:GetUINode(self.panel_card, "panel_select")
    panel_select:Hide()
    if opened and not isReceived then
        self:ShowTipEffect(self.panel_card)
    else
        self:HideTipEffect(self.panel_card)
    end

    local panel = wolf.UnitUIMgr:GetUINode(self.panel_card, "panel_hero_card")
    panel:SetUIState(not isReceived)

    local label_lv = wolf.UnitUIMgr:GetUINode(panel, "label_lv")
    label_lv:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), hero_info.lv))
    label_lv:Hide()

    local icon = wolf.UnitUIMgr:GetUINode(panel, "clip/icon")
    icon:SetImageInfo(hero_info.pic)

    local img_bz = wolf.UnitUIMgr:GetUINode(panel, "img_bz")
    for _, hero_data in pairs(static_data) do
        if tonumber(hero_data.id) == hero_info.heroId then
            img_bz:SetImageInfo(Utils.GetHeroArms(tonumber(hero_data.role)))
            quality = tonumber(hero_data.aptitude)
            break
        end
    end

    local label_name = wolf.UnitUIMgr:GetUINode(panel, "label_name")
    label_name:SetTextStr(tostring(hero_info.name))
    label_name:SetTextTemplate("new_" .. Utils.GetQuality(quality))

    local img_frame = wolf.UnitUIMgr:GetUINode(panel, "img_frame")
    img_frame:SetImage("Data/Art/UI_new/Image/func/card/card_new_" .. Utils.GetQuality(quality) .. ".png")

    local panel_star = wolf.UnitUIMgr:GetUINode(panel, "star")
    Utils.ShowStar(panel_star, hero_info.star, false)
    panel_star:Hide()
    local label_tip = wolf.UnitUIMgr:GetUINode(self.ui, "label_tip")
    label_tip:SetTextStr(notOpenedReason)
    label_tip:Show()
    item_info.pic = hero_info.pic
    item_info.quality = quality

    local btn = wolf.UnitUIMgr:GetUINode(self.panel_card, "btn")
    btn:Show()
    self:AddButtonEvent(btn,nil,function ( ... )
        Utils.DebugLog("Activity","card_btn_click")
        if not opened then
            MessageInfo.ShowMsgError(notOpenedReason)
            return
        end
        self.owner:TryToGetRewards(idx)
    end,
    function ( ... )
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(hero_info.champId))
    end
    )

    if isReceived then
      btn:Hide()
    end
end

function UpgradeActView:ShowTipEffect(item)
    local size = item:GetSize()
    local particle = wolf.UnitUIMgr:GetUINode(item, "panel/particle")
    particle:RemoveAllAction()
    particle:SetLocalPos(cc.p(-32,-32))
    particle:Show()
    local xTime = MissionBarConstant.BarWidth / MissionBarConstant.ParticleSpeed
    local yTime = size.y / MissionBarConstant.ParticleSpeed
    local moveAction1 = wolf.DoMoveBy:Create(xTime, cc.p(size.x, 0))
    local mvoeActoin2 = wolf.DoMoveBy:Create(yTime, cc.p(0, size.y ))
    local moveAction3 = wolf.DoMoveBy:Create(xTime, cc.p(-size.x, 0))
    local mvoeActoin4 = wolf.DoMoveBy:Create(yTime, cc.p(0, -size.y ))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    particle:RunAction(repeatForver)
end

function UpgradeActView:HideTipEffect( item )
    local particle = wolf.UnitUIMgr:GetUINode(item, "panel/particle")
    particle:Hide()
end

function UpgradeActView:AddButtonEvent( button,data,click_func,tip_fuc )
   --UIInfoTip.ShowItemTip(UIInfoTip.ItemData2TipData(data, button))
   local time_start = nil
   local jump_time = 0.4
   local is_need_check = true
   local is_release = false
   -- local function StartTime(  )
   --      Utils.DebugLog("Activity","StartTime")
   --      time_start = os.clock()
   --      is_release = false
   -- end
   local count = 2

   if tip_fuc then
    count = 1
   end

   local function CheckTime( )
    Utils.DebugLog("Activity","CheckTime")
        if not is_need_check then
            return
        end
        if tip_fuc then
            tip_fuc()
        else
            UIInfoTip.ShowItemTip(UIInfoTip.ItemData2TipData(data, button))
        end
        is_need_check = false
   end
   
   local function ReleaseTouch(  )
        Utils.DebugLog("Activity","ReleaseTouch")
        count = count - 1
        if count > 0 then
            return
        end
        Utils.DebugLog("Activity","do")
        if not is_need_check then
            Utils.DebugLog("Activity","1")
            UIInfoTip.HideItemTip()
            is_need_check = true
        else
            Utils.DebugLog("Activity","2")
            click_func()
        end
        is_release = true
        count = 2
        if tip_fuc then
            count = 1
        end
   end

    -- button:AddEventLua(Evt.Evt_Core_UI_PushButton_Press,StartTime)
    button:AddEventLua(Evt.Evt_Core_UI_PushButton_Hold,CheckTime)
    button:AddEventLua(Evt.Evt_Core_UI_PushButton_Release,ReleaseTouch)
end

return UpgradeActView