--令牌管理(军令商店)
WOrderMgr = tableEx("WOrderMgr", WOrderMgr)
WOrderMgr.__name = "WOrderMgr"

function WOrderMgr.Init()
	WOrderMgr.timerlist = {}
end

function WOrderMgr.Start()
	WOrderMgr.view = WOrderView.new()
end

function WOrderMgr.FreeTimerList()
	if WOrderMgr.timerlist then
		for k,timer in pairs(WOrderMgr.timerlist) do
			wolf.TimerMgr:GetInstance():RemoveTimer(timer)
		end
	end
	WOrderMgr.timerlist = {}
end

function WOrderMgr.ShowOrderShop(callback)
	if WGroupMgr.IsInCFT() and CFTMgr.GetForce() == 1 then
		MessageInfo.ShowMsgError("cross_nation_confrontation_token_limit_tip")
		return
	end

	WOrderMgr.FreeTimerList()
	local function OverCallback()
		WOrderMgr.FreeTimerList()
		if callback then callback() end
	end

	StoreMgr.OpenDialogStoreView( StoreMgr.GetAllStoreType().tokenStore,OverCallback,function (index,data,ui,view)

	    local itemInfo = data.itemInfo
	    local buyInfo  = data.buyInfo[1]
	    local curtime  = 0

	    --奇袭令特殊处理
	    if WGroupMgr.IsInCFT() and tonumber(itemInfo.itemId) == 4 and tonumber(itemInfo.type) == 18 then
	    	itemInfo.pass = false
	    	itemInfo.limit = "cross_nation_confrontation_token_limit"
	    end

	    local boxImagName,boxBgName,nameBgName = Utils.GetQualityBoxImg(itemInfo.quality)
	    local panel_limit_tip = wolf.UnitUIMgr:GetUINode(ui, "panel_limit_tip")
	    ui 					  = wolf.UnitUIMgr:GetUINode(ui, "store_item")
	    local img_box_bg      = wolf.UnitUIMgr:GetUINode(ui, "img_icon_bg")
	    -- local img_box_hint    = wolf.UnitUIMgr:GetUINode(img_box_bg, "lbhint")
	    -- wolf.UnitUIMgr:GetUINode(img_box_bg, "hintbg"):Show()
	    local img_icon_box_bg = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_icon_box_bg")
	    img_icon_box_bg:SetImageInfo(boxBgName)

	    local img_name_bg = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_name_bg")
	    img_name_bg:SetImageInfo(nameBgName)

	    local label_name = wolf.UnitUIMgr:GetUINode(img_name_bg, "label_name")
	    label_name:SetTextStr(itemInfo.name.."X"..itemInfo.num)
	    Utils.UpdateFontColorByQuality(label_name, itemInfo["quality"], "new_")

	    local item = wolf.UnitUIMgr:GetUINode(img_box_bg, "item")
	    UIicon.SetItem(item,UIicon.StoreItem(itemInfo))

	    wolf.UnitUIMgr:GetUINode(img_box_bg, "img_tip_halo"):Hide()
	    local img_tips_bg = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_tips_bg")
	    local label_tip = wolf.UnitUIMgr:GetUINode(img_tips_bg,"rich_tips")
	    local function ShowBuyHint(item,itemInfo)
	    	local over = (itemInfo.maxTimes - itemInfo.boughtTimes) == 0
	    	local font = over == true and "new_ts4" or "new_ts1"
	    	local time = ""..(itemInfo.maxTimes - itemInfo.boughtTimes).."/"..itemInfo.maxTimes
	    	label_tip:SetTextStr(Utils.GenerateHtmlStr({"store_buy_tips_3", "new_ts1", 20},{time, font, 20}))
	    	item:UseShader(over == true and ShaderType.grey or ShaderType.null, true)
	    end

	    local function ShowCntDown(item,itemInfo,index)
	    	local downtime = itemInfo.countdownTime/1000
			local msgtitle = Utils.GetString("store_tips_4")

			if WOrderMgr.timerlist[index] then
				wolf.TimerMgr:GetInstance():RemoveTimer(WOrderMgr.timerlist[index])
				WOrderMgr.timerlist[index] = nil
			end

			label_tip:SetTextStr(Utils.GenerateHtmlStr({Utils.Time2MS(downtime)..msgtitle, "new_ts4", 20}))
     		WOrderMgr.timerlist[index] = wolf.TimerMgr:GetInstance():CreateTimer(function()
     			downtime = downtime - 1
     			curtime  = downtime
     			
     			if downtime >= 0 then
	 				label_tip:SetTextStr(Utils.GenerateHtmlStr({Utils.Time2MS(downtime)..msgtitle, "new_ts4", 20}))
	 			else
	 				if WOrderMgr.timerlist[index] then
						wolf.TimerMgr:GetInstance():RemoveTimer(WOrderMgr.timerlist[index])
						WOrderMgr.timerlist[index] = nil
					end

					item:UseShader(ShaderType.null,true)
					local font = over == true and "new_ts4" or "new_ts1"
					local time = ""..(itemInfo.maxTimes - itemInfo.boughtTimes).."/"..itemInfo.maxTimes
	    			label_tip:SetTextStr(Utils.GenerateHtmlStr({"store_buy_tips_3", "new_ts1", 20},{time, font, 20})) 
					-- label_tip:SetTextStr(Utils.GenerateHtmlStr({"", "new_ts1", 20}))
					-- img_tips_bg:Hide()
	 			end
     		end, 1, false)
	    end

	    local tips = nil
	    local state = true
	   	img_tips_bg:Show()
	   	local img_split = wolf.UnitUIMgr:GetUINode(panel_limit_tip, "img_split")
	    if itemInfo.pass then
	    	local text = "store_can_buy"
	     	if itemInfo.maxTimes - itemInfo.boughtTimes  > 0 then 
	     		item:UseShader(ShaderType.grey, true)
 				ShowCntDown(item,itemInfo,index+1)
	     	else
	     		text = "store_not_buy"
	     	end
	     	local label = wolf.UnitUIMgr:GetUINode(panel_limit_tip, "img_tips_bg/rich_tips")
	        label:SetTextStr(Utils.GenerateHtmlStr({text, "new_ts3", 20}))
	     	panel_limit_tip:Show()
	     	img_split:Hide()
	    else
	        item:UseShader(ShaderType.grey, true)
	        local label = wolf.UnitUIMgr:GetUINode(panel_limit_tip, "img_tips_bg/rich_tips")
	        label:SetTextStr(Utils.GenerateHtmlStr({itemInfo.limit, "new_ts3", 20}))
	        panel_limit_tip:Show()
	        img_split:Show()
	    end

	    ShowBuyHint(item,itemInfo)

	    local img_buy_tip = wolf.UnitUIMgr:GetUINode(ui, "img_buy_tip")
	    if itemInfo.maxTimes ~= 0 and itemInfo.boughtTimes == itemInfo.maxTimes then
	        state = false
	        if not event then
	            view:ShowBoughtAction(img_buy_tip)
	        end
	        img_buy_tip:Show()
	    else
	        img_buy_tip:Hide()
	    end

	    local img_diamond_bg = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg")
	    local bg_size = img_diamond_bg:GetSize()
	    local totalWidth = 0
	    local img_diamond = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg/img_diamond")

	    if buyInfo.type == 1 and buyInfo.itemId == 0 then
	        img_diamond:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
	        img_diamond:SetImageInfo("icon_yuanbao")
	        img_diamond:SetImageScale(0.6)
	    else
	        UIicon.SetIcon(img_diamond, buyInfo.type)
	    end
	    
	    totalWidth = img_diamond:GetSize().x + 10
	    local label = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg/label")
	    label:SetTextStr(tostring(buyInfo.num))
	    totalWidth = totalWidth + label:GetContentSize().x
	    img_diamond:SetLocalPos(cc.p(bg_size.x / 2 - totalWidth / 2, img_diamond:GetLocalPos().y))
	    label:SetLocalPos(cc.p(img_diamond:GetLocalPos().x + img_diamond:GetSize().x  + 10, label:GetLocalPos().y))

	    local data = clone(itemInfo)
	    data.buyInfo = buyInfo
	    data.GetTime = function() return (curtime - 1)*1000 end

	    local btn = wolf.UnitUIMgr:GetUINode(ui,"btn")
	    btn:Hide()
	    if state then
	        if StoreMgr.curStoreType == StoreMgr.allStoreType.landMineWarStore then
	            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
	                StoreMgr.TryToBuyItemByIndex(idx + 1)
	            end)
	            btn:Show()
	            UIInfoTip.UnRegisterItemInfo(ui)
	        else
	            local ret = UIInfoTip.RegisterItemInfo( ui,200,"click",data,function ( ... )
	                if not itemInfo.pass then
	                    MessageInfo.ShowMsgError(itemInfo.limit)
	                    return
	                else
	                	MessageInfo.ShowMsgNormal(Utils.GetString("emperor_buy_times_success"))
	                end
	                StoreMgr.TryToBuyItemByIndex(index + 1)
	            end )
	        end
	    else
	        UIInfoTip.UnRegisterItemInfo(ui)
	    end

	    --商店文字提示
	    --1.pass": false  limit
	    --2.true ：1.是否冷却 2.判断次数 次数不足  
    end)
	local tips = {
    	[1] = {content = "world_order_1",size = 20,temp = "new_common"},
	}
	StoreMgr.SetTips(tips)
end

function WOrderMgr.Over()
	WOrderMgr.FreeTimerList()
	if WOrderMgr.view then
		WOrderMgr.view:Over()
	end
end

function WOrderMgr.Free()
	WOrderMgr.FreeTimerList()
end



