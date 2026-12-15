local ChargeView = class("ChargeView")

function ChargeView:ctor(  )
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/charge.layout")
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    self.layout_tip = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_tip")
    self.layout_tip:Hide()
    local Layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    Layout:Hide()

    local btn_switch = wolf.UnitUIMgr:GetUINode(Layout, "btn_switch")


    local panel_vip = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip")
    panel_vip:Hide()

    local panel_charge = wolf.UnitUIMgr:GetUINode(Layout, "panel_charge")
    self.panel_charge_pos = panel_charge:GetLocalPos()

    local panel_vip = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip")
    self.panel_vip_pos = panel_vip:GetLocalPos()

    self.img_hero = wolf.UnitUIMgr:GetUINode(Layout, "img_hero")
    local offset = cc.p(300, -460)
    local scale = 80
    if ProductLine.UseSexGirl then
        offset = cc.p(277, -460)
        scale = 170
    end
    self.img_hero:SetImageFileInfo("Data/Art/Creature/hero/diaochan.CreaExport/diaochan_character_data.creature_pack")
    self.img_hero:SetImageInfo("default")
    self.img_hero:SetImageScale(scale)
    self.img_hero:SetLocalPos(offset)
    self.img_hero:SetLocalScale(cc.p(-1, 1))

    local box = wolf.UnitUIMgr:GetUINode(panel_charge, "box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowChargeItem(event)
    end)
    self.last_vip_idx = math.max(ValueModify.GetValue(ValueModify.type.player_vip) + 1,1) 
end

function ChargeView:DestoryUI(  )
    self.img_hero:SetImageInfo("")
    wolf.CreatureMgr:GetInstance():RemoveFileImage("Data/Art/Creature/hero/diaochan.CreaExport/diaochan_character_data.creature_pack")
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function ChargeView:RefrshView( type,data )
	Utils.DebugLog("Charge","RefrshView",data)
	local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
	local needDiamond = data.needDiamond or data.currDiamond
	local nextNum = needDiamond - data.currDiamond
	local itemDates = data.pay
	local itemCount = #itemDates
	local exp = data.currDiamond
	local maxExp = needDiamond
	local Layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	local panel_vip = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip")

	local label_level_b = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip_big/label_level")
	label_level_b:SetTextStr(tostring(vipLevel))

	local rich_charge_tip = wolf.UnitUIMgr:GetUINode(Layout,"rich_charge_tip")
	local richStr = Utils.GenerateHtmlStr({"charge_next_need_tip", "new_common_24", 22})

	local icon = string.format(
        '<FRAME "file"=%s "scale"=%f>%s</FRAME>',
        "Data/Art/UI_new/icon_item.plist",0.55,"icon_yuanbao")
        --UIicon.GetFile(1), UIicon.GetScale(1, 40), UIicon.GetIcon(1))
    richStr = richStr..icon
    richStr = richStr..Utils.GenerateHtmlStr(
        {" "..tostring(nextNum), "new_ts2", 24}
    )
	rich_charge_tip:SetTextStr(richStr)

	local label_level_s = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip_small/label_level")
	if nextNum == 0 then
        label_level_s:SetTextStr(tostring(vipLevel))
    else
        label_level_s:SetTextStr(tostring(vipLevel + 1))
    end

	local pro_vip_exp = wolf.UnitUIMgr:GetUINode(Layout, "img_pro_box/pro_vip_exp")
	pro_vip_exp:SetMaxNum(maxExp)
	pro_vip_exp:SetCurNum(exp,true)

    self.raio = data.returnRate or 1.5

	local rich_charge_reward_tip = wolf.UnitUIMgr:GetUINode(Layout, "rich_charge_reward_tip")
	local texts = Utils.CombinationRichText("charge_reward_delete_tip",{temp = "new_ts1",size = 24},
                Utils.CombinationRichText(data.currDiamond,{temp = "new_zhanli",size = 24}),
                Utils.CombinationRichText(data.currDiamond * self.raio,{temp = "new_zhanli",size = 24})
                )
	rich_charge_reward_tip:SetTextStr(texts)

    -- if cc.PLATFORM_OS_ANDROID ~= TargetPlatform then
    --     rich_charge_reward_tip:Hide()
    -- end
    if data.isObTest then
        rich_charge_reward_tip:Show()
    else
        rich_charge_reward_tip:Hide()
    end

	local btn_reward = wolf.UnitUIMgr:GetUINode(Layout, "btn_reward")
    btn_reward:Hide()
    local img_recive = wolf.UnitUIMgr:GetUINode(Layout, "img_recive")
    img_recive:Hide()

	local label_exp = wolf.UnitUIMgr:GetUINode(Layout, "img_pro_box/label_exp")
	label_exp:SetTextStr(exp.."/"..maxExp)

	local panel_charge = wolf.UnitUIMgr:GetUINode(Layout, "panel_charge")
	local box = wolf.UnitUIMgr:GetUINode(panel_charge, "box")
	panel_charge:Hide()
	panel_vip:Hide()

	local btnStr = nil
	if type == ChargeMgr.types.Charge then
		panel_charge:Show()
		box:SetItemNum(itemCount)
		btnStr = "charge_vip_title" 
	elseif type == ChargeMgr.types.Vip then 
		panel_vip:Show()
		self:UpdateVipTipPanel()
		btnStr = "item_access_PayMgr"
	end
	local btn_switch = wolf.UnitUIMgr:GetUINode(Layout, "btn_switch")
	UIbtn.MakeBtn(btn_switch, btnStr, function ( event )
        ChargeMgr.SwitchView()
    end)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
	Layout:Show()
end

function ChargeView:SetProValue( cur, max )
	local Layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	local panel_vip = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip")

	local pro_vip_exp = wolf.UnitUIMgr:GetUINode(Layout, "img_pro_box/pro_vip_exp")
	pro_vip_exp:SetMaxNum(max)
	pro_vip_exp:SetCurNum(cur,true)
	local label_exp = wolf.UnitUIMgr:GetUINode(Layout, "img_pro_box/label_exp")
	label_exp:SetTextStr(cur.."/"..max)
end

function ChargeView:UpdateVipTipPanel( idx )
	idx = idx or self.last_vip_idx
	local datas = ChargeMgr.GetVipInfo()
	local tipData = datas[idx]
	self:UpdateVipTipItem(tipData,idx)
	local Layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	local panel_vip = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip")
	local left_btn = wolf.UnitUIMgr:GetUINode(panel_vip, "panel_left_btn/btn")
	left_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    	self:UpdateVipTipPanel(idx - 1)
    end)
    left_btn:Show()
	local right_btn = wolf.UnitUIMgr:GetUINode(panel_vip, "panel_right_btn/btn")
	right_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    	self:UpdateVipTipPanel(idx + 1)
    end)
    right_btn:Show()

	if idx - 1 < 1 then
		left_btn:Hide()
	end

	if idx + 1 > #datas then
		right_btn:Hide()
	end
	self.last_vip_idx = idx

end

function ChargeView:UpdateVipTipItem( tipData ,level)
	local vipLevel = tipData.vipLevel
	local tips = tipData.privileges
	local price = tipData.currentPrice
	local last = tipData.originalPrice
	local rewards = tipData.rewardList
	local label_value = costNumber
	local Layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	local panel_vip = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip")
	local label_vip = wolf.UnitUIMgr:GetUINode(panel_vip, "panel_vip_title/label_vip")
	label_vip:SetTextStr(vipLevel)
	local label = wolf.UnitUIMgr:GetUINode(panel_vip, "panel_vip_title/label")
	label:SetLocalPos(cc.p(label_vip:GetLocalPos().x + label_vip:GetContentSize().x ,label:GetLocalPos().y))
	local label_reward_tip = wolf.UnitUIMgr:GetUINode(panel_vip, "label_reward_tip")
	local reward_tip = string.format(wolf.TranslateMgr:GetInstance():GetText("charge_vip_reward_tip"),vipLevel)
	label_reward_tip:SetTextStr(reward_tip)
	local panel_list = wolf.UnitUIMgr:GetUINode(panel_vip, "panel_list")
	local label_value = wolf.UnitUIMgr:GetUINode(panel_list, "label_value")
	label_value:SetTextStr(tostring(last))
	local panel_price = wolf.UnitUIMgr:GetUINode(panel_vip, "panel_price")
	label_value = wolf.UnitUIMgr:GetUINode(panel_price, "label_value")
	label_value:SetTextStr(tostring(price))
	self:SetVipPageTips(tips)
	local box_reward_items = wolf.UnitUIMgr:GetUINode(panel_vip, "box_reward_items")
	self:ShowVipRewards(rewards,box_reward_items)

	local btn_buy = wolf.UnitUIMgr:GetUINode(panel_vip, "btn_buy")
	btn_buy:Show()
    local state = true
    local btn_text = "capital_building_upgrade_buy_res"

    local lv = ValueModify.GetValue(ValueModify.type.player_vip)
    local img_purchase =  wolf.UnitUIMgr:GetUINode(panel_vip, "img_purchase")
    img_purchase:Hide()
    if vipLevel > lv then
    	state = false
    elseif tipData.isPurchase then
    	-- btn_text = "mission_reward_bt_info_1"
    	btn_buy:Hide()
    	img_purchase:Show()
    end

    UIbtn.MakeBtn(btn_buy, btn_text,function ( )
    	if tipData.isPurchase then
    		return
    	end

        CostLimitMgr.CostDiamond(CostLimitMgr.Type.BuyVipGift, price, function ( ... )
            self:SetRewards(rewards)
            ChargeMgr.TryToBuyGift( vipLevel )
        end)
    end)
    wolf.UnitUIMgr:GetUINode(btn_buy, "btn"):SetUIState(state)
    local img_red = wolf.UnitUIMgr:GetUINode(panel_vip, "img_red")
    if state and not tipData.isPurchase then
    	img_red:Show()
    else
    	img_red:Hide()
    end

    local label_vip_des = wolf.UnitUIMgr:GetUINode(panel_vip, "label_vip_des")
    label_vip_des:SetTextStr(tipData.giftIntro or " ")
end

function ChargeView:SetVipPageTips( tips )
	local Layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	local panel_vip = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip")
	local page_tip = wolf.UnitUIMgr:GetUINode(panel_vip, "page_tip")
	local page_content = wolf.UnitUIMgr:GetUINode(page_tip, "page_content")
	page_content = page_tip
	page_content:ClearPage()
	tips = tips or {1,2,3}
	local textWidth = 690
	for i = 1, #tips do
        local content = tips[i]
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common2_24", 28})
        local str = content
        str = index .. str
        local richText = UIHelper.CreateRichText(str, textWidth)
        richText:SetHorAligment(HorAligment.left)
        richText:SetVerAligment(VerAligment.top)
        page_content:AddPage(richText)
    end
end

function ChargeView:ShowVipRewards( data ,box )
	local count = #data
	local function itemShow( evt )
		local idx = nil
		local ui = nil

		if evt then
	        local item = evt:GetData_object()
	        idx = item:GetIndex()
	        ui = item:GetUIControl()
	    end

	    if data[idx + 1].heroInfo then
            data[idx + 1].pic = data[idx + 1].heroInfo.pic
            data[idx + 1].quality = tonumber(Utils.GetHeroInfo(data[idx + 1].heroInfo.champId, "aptitude"))
        end

	    UIicon.SetItem(ui, UIicon.VipItem(data[idx + 1]))
	end
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        itemShow(event)
    end)
	box:SetItemNum(count)

end

function ChargeView:ShowChargeItem( evt,index )
	local idx = nil
    local ui = nil

    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
    end

    local data = ChargeMgr.GetChargeItemInfoByIdx( idx + 1 )
    local texts = nil
    local extra_texts = nil

    local recommend = data.extra and type(data.isPurchased) == "nil"
    local presentationNum = 0
    if data.extra then
    	presentationNum = data.extra.num
    end
    local price = data.cost
    local num = data.reward.num
    local img_buy_tip = wolf.UnitUIMgr:GetUINode(ui, "img_buy_tip")
    local label_buy_tip = wolf.UnitUIMgr:GetUINode(img_buy_tip, "panel_label/label")
    local bg_name = "chongzhi_huode_icon_bg"
    local icon_names = {[1] = "diamond1",[2] = "diamond2", [4] = "diamond3", [5] = "diamond4", [6] = "diamond5", [7] = "diamond6",[12] = "diamond7",[11] = "diamond8", [10] = "diamond9"}
    local icon_name = icon_names[data.pid]
    icon_name = icon_name or "diamond1"
    if type(data.isPurchased) ~= "nil" then
    	bg_name = "chongzhi_yueka"..(data.payLevel + 1).."_icon_bg"
    	icon_name = "icon_yueka_"..(25 * (data.payLevel + 1))
    	texts = string.format(wolf.TranslateMgr:GetInstance():GetText("charge_daily_reward"),num)
    	extra_texts = string.format(wolf.TranslateMgr:GetInstance():GetText("charge_daily_tip"),presentationNum)
    	-- label_buy_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("charge_month_card_tip"),25 * (idx + 1)))
        label_buy_tip:SetTextStr(data.name)
    else
    	texts = num..wolf.TranslateMgr:GetInstance():GetText("san_slg_common_diamond")
    	extra_texts = string.format(wolf.TranslateMgr:GetInstance():GetText("charge_extra_tip"),presentationNum)
    	label_buy_tip:SetTextStr("charge_double_tip")
    end
    local img_icon = wolf.UnitUIMgr:GetUINode(ui, "clip/img_icon")
    img_icon:SetImageInfo(icon_name)

    local pos = cc.p(wolf.UnitUIMgr:GetUINode(ui, "clip"):GetSize().x / 2 - img_icon:GetSize().x / 2 * img_icon:GetLocalScale().x,wolf.UnitUIMgr:GetUINode(ui, "clip"):GetSize().y / 2 - img_icon:GetSize().y / 2 * img_icon:GetLocalScale().y)
    img_icon:SetLocalPos(pos)

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    	-- body
    	ChargeMgr.TryToBuyGoods( data )
    end)
    local img_num_bg = wolf.UnitUIMgr:GetUINode(ui, "img_num_bg")

    local label = wolf.UnitUIMgr:GetUINode(img_num_bg, "label_value")
    label:SetTextStr(tostring(num))

    local img_ext_num_bg = wolf.UnitUIMgr:GetUINode(ui, "img_ext_num_bg")
    label = wolf.UnitUIMgr:GetUINode(img_ext_num_bg, "label")
    if not presentationNum or presentationNum < 1 then
    	label:SetTextStr(" ")
    	-- img_num_bg:SetLocalPos(cc.p(img_num_bg:GetLocalPos().x,37))
    else
    	label:SetTextStr(extra_texts)
    	-- img_num_bg:SetLocalPos(cc.p(img_num_bg:GetLocalPos().x,27))
    end

    if ProductLine.useMobo then
        label:Hide()
    end

    local label_price = wolf.UnitUIMgr:GetUINode(ui, "label_price")
    local xuPrice = tonumber(price) or 0
    if xuPrice <= 0 then
        if type(data.isPurchased) ~= "nil" then
            if (data.payLevel or 0) == 0 then
                xuPrice = 50
            else
                xuPrice = 100
            end
        elseif num and num > 0 then
            xuPrice = math.max(1, math.floor(num / 10))
        else
            xuPrice = 20
        end
    elseif xuPrice >= 1000 then
        xuPrice = math.floor(xuPrice / 1000)
    end
    data._xuPrice = xuPrice
    label_price:SetTextStr(tostring(xuPrice) .. " Xu")
   	-- label_price:Hide()
    
    if recommend or type(data.isPurchased) ~= "nil" then
    	img_buy_tip:Show()
    else
    	img_buy_tip:Hide()
    end
end

function ChargeView:SetRewards( rewards )
	self.rewards = rewards
end

function ChargeView:ShowRewards(  )
	if self.rewards then
		Utils.ShowRewards(self.rewards)
	end
end

function ChargeView:CheckRedPoint( )
	local img_red = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_red")
	img_red:Hide()
	if ChargeMgr.types.Charge == ChargeMgr.type and RedPointMgr.GetFuncState(RedPointType.VipLiBao) then
		img_red:Show()
	end
end


-- function ChargeView:ShowItemDetailView( data )
-- 	-- body
-- end

function ChargeView:UpdateChargeTip( data )
    local Layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    if not data.diamond then
        local panel_vip = wolf.UnitUIMgr:GetUINode(Layout, "panel_vip")
        panel_vip:SetLocalPos(cc.p(self.panel_vip_pos.x,self.panel_vip_pos.y + 20))
        local panel_charge = wolf.UnitUIMgr:GetUINode(Layout, "panel_charge")
        panel_charge:SetLocalPos(cc.p(self.panel_charge_pos.x,self.panel_charge_pos.y + 20))
        local panel_split = wolf.UnitUIMgr:GetUINode(Layout, "panel_bg/panel_split")
        panel_split:SetLocalPos(cc.p(47,483))
        return
    end
    self.raio = self.raio or 1.5
    local rich_charge_reward_tip = wolf.UnitUIMgr:GetUINode(Layout, "rich_charge_reward_tip")
    local texts = Utils.CombinationRichText("charge_reward_tip",{temp = "new_ts1",size = 24},
                Utils.CombinationRichText(data.diamond,{temp = "new_zhanli",size = 24}),
                Utils.CombinationRichText(data.diamond * self.raio,{temp = "new_zhanli",size = 24})
                )
    rich_charge_reward_tip:SetTextStr(texts)

    rich_charge_reward_tip:Show()

    local btn_reward = wolf.UnitUIMgr:GetUINode(Layout, "btn_reward")
    local img_recive = wolf.UnitUIMgr:GetUINode(Layout, "img_recive")
    if not data.isReceived then
        btn_reward:Show()
        img_recive:Hide()
    else
        btn_reward:Hide()
        img_recive:Show()
    end

    UIbtn.MakeBtn(btn_reward, "san_slg_ui_btn_lingqu", function (  )
        ChargeMgr.RequestReturnRewards()
    end)

end

--国内三方支付界面
function ChargeView:ShowOtherPayView( productInfo )
    local  btn_wx = wolf.UnitUIMgr:GetUINode(self.layout_tip, "panel_charge/btn_wx")
    btn_wx:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        SdkMgr.OtherPay("weixin_pay",productInfo)
        self:HideOtherPayView()
    end)

    local  btn_alipay = wolf.UnitUIMgr:GetUINode(self.layout_tip, "panel_charge/btn_alipay")
    btn_alipay:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        SdkMgr.OtherPay("alipay_pay",productInfo)
        self:HideOtherPayView()
    end)
    self.layout_tip:Show()
end

function ChargeView:HideOtherPayView(  )
    self.layout_tip:Hide()
end

return ChargeView
