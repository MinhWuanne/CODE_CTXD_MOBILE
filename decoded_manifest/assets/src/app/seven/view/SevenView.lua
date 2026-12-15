local SevenView = class("SevenView")

function SevenView:ctor( dynamic,is_new )
	local states = {}
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/seven.layout",true)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)

	-- local img_hero = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_hero")
	-- img_hero:SetLocalScale(cc.p(-1, 1))


	-- local tab = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/tab")
 --    tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
 --            local idx = event:GetData_int()
 --            self:SwitchActiveView(idx)
 --    end)
 	self.box_tab = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/box_tab")
 		
 	self.panel_left_btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/panel_left_btn")
    self.left = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/panel_left_btn/btn")
    local img_red = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/panel_left_btn/img_red")
    img_red:Hide()
    self.panel_right_btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/panel_right_btn")
    self.right = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/panel_right_btn/btn")
    img_red = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/panel_right_btn/img_red")
    img_red:Hide()
    self.left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.box_tab:SetCurScroll(self.box_tab:GetCurScroll()-295, false)
    end)
    self.right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.box_tab:SetCurScroll(self.box_tab:GetCurScroll()+295, false)
    end)

    self.select = nil
    local tab = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/tab")
    -- tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
    --         local idx = event:GetData_int()
    --         self:SwitchView(idx + 1)
    --         self.select = idx + 1
    -- end)
    self.is_new = is_new
    local btn_help = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    	SevenMgr.TryToShowHelpView()
    end)

    if not dynamic then
    	self:InitBtns()
    end
	
	self.isInit = true
	-- tab:InitTab(0)
	local panel_time = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_time")
	if self.is_new then
		panel_time:Hide()
		local panel_act = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_act")
		panel_act:Show()
	end
	
    self.img_hero = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_hero")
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

	local box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/box")
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowSevenItem(...)
    end)
end

function SevenView:Destory( )
	if self.timers then
		for i=1,#self.timers do
			self.timers[i]:TimerOver()
		end
        self.timers = {}
	end
    self.img_hero:SetImageInfo("")
    wolf.CreatureMgr:GetInstance():RemoveFileImage("Data/Art/Creature/hero/diaochan.CreaExport/diaochan_character_data.creature_pack")
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end


function SevenView:InitBtns(  )
	self.btns = {}
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	local panel_btns = wolf.UnitUIMgr:GetUINode(layout, "panel_btns")
	local btn = nil
	local label = nil
	local text = nil
	local btn_other = nil
	local select_panel = nil
	for i=1,7 do
		btn = wolf.UnitUIMgr:GetUINode(panel_btns, "tab/btn_"..i)
		btn_other = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_"..i)
		btn_other:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
	        SevenMgr.TryToShowSummaryView(i)
	    end)
		self.btns[#self.btns + 1] = btn
		select_panel = wolf.UnitUIMgr:GetUINode(btn, "panel_select")
		select_panel:Hide()
		label = wolf.UnitUIMgr:GetUINode(btn, "label")
		local file_text = Utils.GenerateHtmlStr({tostring(i),"new_common",30})
		if i ~= 7 then
			text = Common.DialogBox_Str("seven_day_tip", file_text)
		else
			text =  Common.DialogBox_Str("seven_day_tip", file_text)
			text = text..Utils.GenerateHtmlStr(
	                {"(", "new_common_24", 22},
	                {"seven_lucky_day_tip_1", "new_common_24", 22},
	                {"seven_lucky_day_tip_2", "new_ts3", 24},
	                {")", "new_common_24", 22}
	                )
			local label = wolf.UnitUIMgr:GetUINode(btn_other, "label")
			label:SetTextStr(text)
		end
	    label:SetTextStr(text)
	end
end

function SevenView:InitBtnsByInfos( ui_infos,activeValue,infos )
	self.btns = {}
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	local panel_btns = wolf.UnitUIMgr:GetUINode(layout, "panel_btns")
	local btn_help = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_help")
	btn_help:Hide()
	local btn = nil
	local label = nil
	local text = nil
	local btn_other = nil
	local select_panel = nil
	local data = nil
	for i=1,7 do
		data = ui_infos[i]
		btn = wolf.UnitUIMgr:GetUINode(panel_btns, "tab/btn_"..i)
		btn_other = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_"..i)
		btn_other:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
	        SevenMgr.TryToShowSummaryView(i)
	    end)
		self.btns[#self.btns + 1] = btn
		select_panel = wolf.UnitUIMgr:GetUINode(btn, "panel_select")
		select_panel:Hide()
		if data then
			text = data.name
			if not string.find(data.name,"<FONT") then
				text = Utils.GenerateHtmlStr({data.name, "new_common_24", 22})
			end
			if i == 7 then
				local label = wolf.UnitUIMgr:GetUINode(btn_other, "label")
				label:SetTextStr(text)
			end
			label = wolf.UnitUIMgr:GetUINode(btn, "label")
			label:SetTextStr(text)
			-- print(text)
			btn:Show()
			btn_other:Show()
		else
			btn:Hide()
			btn_other:Hide()
		end
	end
	local panel_act = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_act")
	local label_tip = wolf.UnitUIMgr:GetUINode(panel_act, "label_tip")
	if self.is_new then
		label_tip:SetTextStr(activeValue)
	end

	if infos.backIcon then
		local img_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_bg")
		img_bg:SetImageFileInfo("Data/Art/UI_new/activity_bg/"..infos.backIcon..".module")
		img_bg:SetImageInfo(infos.backIcon)
		local size = img_bg:GetSize()
		img_bg:SetLocalPos(cc.p(-size.x / 2,-size.y / 2))
		self.img_hero:Hide()
	end
end

function SevenView:SetBtnStatue( currentDay )
	currentDay = 7
	local panel_btns = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns")
	for i=1,#self.btns do
		local state = true
		local btn_other = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_"..i)
		local img_red 	= wolf.UnitUIMgr:GetUINode(self.btns[i], "img_red")
		local img_finish = wolf.UnitUIMgr:GetUINode(self.btns[i], "img_finish")
		local is_show_red = SevenMgr.CheckIsShowRed(i)
		local is_show_finish = SevenMgr.CheckIsShowFinish(i)
		btn_other:Hide()
		if i > currentDay then
			state = false
			btn_other:Show()
			img_red:Hide()
			img_finish:Hide()
		else
			if is_show_red then
				img_red:Show()
			else
				img_red:Hide()
			end
			if is_show_finish then
				img_finish:Show()
			else
				img_finish:Hide()
			end
		end


		self.btns[i]:SetUIState(state)
		if i == 7 then
			local label = wolf.UnitUIMgr:GetUINode(self.btns[i], "label")
			if state == false then
				label:Hide()
			else
				label:Show()
			end
		end
	end
end

function SevenView:RefreshView( data )
	local names = {}

	local list = data.list
	local name = nil
	for i=1,#list do
		name = list[i].name
		names[#names + 1] = name
	end

	local day = data.currentDay
	day = math.min(7,day)
	local tab = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/tab")
	if self.isInit and day > (tab:GetTab() + 1) then
		self.isInit = false
		local tab = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/tab")
		tab:InitTab(day - 1)
		local panel_select = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/tab/btn_"..(day).."/panel_select")
		panel_select:Show()
		self.select = day
		tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
            local idx = event:GetData_int()
            self:SwitchView(idx + 1)
            self.select = idx + 1
    	end)
	end

	self:SetBtnStatue(day)

	local tab_idx = self.tab_idx

	if tab_idx	then
		tab_idx = tab_idx - 1
	end

	self:SetTab(names,tab_idx)

	if self.timers then
		for i=1,#self.timers do
			self.timers[i]:TimerOver()
		end
	end
	self.timers = {}

	local label_time = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/label_over_time/label_time")
	local timer = Utils.SetTextTimerUI( label_time,data.lastDayEndCd,function (  )
		tab = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/tab")
		SevenMgr.LoadViewInfo(tab:GetTab())
	end )

	if timer then
		self.timers[#self.timers + 1] = timer
	end

	label_time = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/label_reward_over_time/label_time")
	timer = Utils.SetTextTimerUI( label_time,data.rewardTimeCd,function (  )
		PageMgr.CloseMgr()
	end )

	if timer then
		self.timers[#self.timers + 1] = timer
	end

	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)

	local panel_time = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_time")
	local label_title = wolf.UnitUIMgr:GetUINode(panel_time, "label_title")
	local label_tip = wolf.UnitUIMgr:GetUINode(panel_time, "label_tip")
	if data.lastDayEndCd > 0 and data.lastDayEndCd <= 24 * 3600 * 1000 then
		label_title:SetTextStr("seven_time_title")
		timer = Utils.SetTextTimerUI( label_tip,data.lastDayEndCd,function (  )
			tab = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/tab")
			SevenMgr.LoadViewInfo(tab:GetTab())
		end ,{hours = true},"seven_time_tip",true)

		if timer then
			self.timers[#self.timers + 1] = timer
		end
	elseif data.lastDayEndCd <= 0 then
		local text = nil
		if SevenMgr.dynamic then
			text = wolf.TranslateMgr:GetInstance():GetText("seven_sp_title")
		else
			text = wolf.TranslateMgr:GetInstance():GetText("seven_name_text")
		end
		text = string.format(wolf.TranslateMgr:GetInstance():GetText("seven_over_time_title"),text)
		label_title:SetTextStr(text)
		label_tip:SetTextStr("seven_over_time_tip")
	else
		panel_time:Hide()
	end

	local panel_act = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_act")
	local label_tip = wolf.UnitUIMgr:GetUINode(panel_act, "label_tip")
	if self.is_new then
		label_tip:SetTextStr(data.activeValue)
	end
end

function SevenView:RefreshBox( )
	local list = SevenMgr.GetDayList( self.tab_idx ).tasks
	local count = #list
	local box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel/box")
	box:SetItemNum(count)
end

function SevenView:ShowSevenItem( evt, index)
		
	local idx = nil
    local ui = nil

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")

    local box = wolf.UnitUIMgr:GetUINode(layout,"panel/box")

    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
    end

	local data = SevenMgr.GetDayListInfoByIdx(self.tab_idx,idx + 1)
	local state = data.state
	local ratio = 1--ChargeMgr
	if string.find(data.access,"ChargeMgr") then
		ratio = SanMoneyRatio
	end
	local label = wolf.UnitUIMgr:GetUINode(ui,"img_title_bg/label")
	local tips = nil
	if SevenMgr.dynamic then
		tips = data.requestList[1].requestName
	else
		tips = data.intro
		if self.tab_idx == 2 then
			tips = data.requestList[1].requestName
		end
	end

	local pos = tips:find("<FONT")
	if not pos then
		tips = Utils.GenerateHtmlStr(
            {tips, "new_common_24", 24}
        )
	end
	--单独对登录福利做特殊处理
	if data.intro ~= wolf.TranslateMgr:GetInstance():GetText("seven_limit_text") then
		tips = tips..Utils.GenerateHtmlStr(
            {" ("..math.floor(data.requestList[1].currVal / ratio).."/"..math.floor(data.requestList[1].needVal/ratio)..")", "new_common_24", 25}
        )
	end

	if data.rewardNum > 0 then
		local text  = string.format(wolf.TranslateMgr:GetInstance():GetText("seven_seven_day_reward_tip_3"),
	                                #data.rewardList,data.rewardNum)
	   	tips = tips..Utils.GenerateHtmlStr(
	            {text, "new_common_24", 25}
	        )	
	end

	label:SetTextStr(tips)

	-- local label_value = wolf.UnitUIMgr:GetUINode(ui,"label_value")
	-- label_value:SetTextStr(Utils.GenerateHtmlStr(
 --            {math.floor(data.requestList[1].currVal / ratio).."/"..math.floor(data.requestList[1].needVal/ratio), "new_common", 21}
 --        ))
	-- label_value:Show()
	--"state":2, //进行中 , 3表示领奖完成 4表示失败

	local index = 0
	local text = "tech_tech_num_goto"
	
	local func = function (  )
		JumpMgr.Jump(data.access)
	end

	local btn_state = true
	local img_suc_tip = wolf.UnitUIMgr:GetUINode(ui,"img_suc_tip")
	img_suc_tip:Hide()
	local img_fail_tip = wolf.UnitUIMgr:GetUINode(ui,"img_fail_tip")
	img_fail_tip:Hide()
	wolf.UnitUIMgr:GetUINode(ui,"container_btn"):Show()
	--完成，已领取，未完成，失败
	if state == 2 and data.requestList[1].completed then
		index = 1
		text = "mission_panel_bt_get"
		func = function ( ... )
			if data.rewardNum < 1 then
				SevenMgr.TryToGetRewards ( data.taskId,{},data.rewardList )
				return
			end

		    PageMgr.OpenView("src.app.seven.view.UIDialogSelectRewards", Common.Pack(data.rewardList, data.rewardNum, nil,function ( selects )
		    	local rewards = {}
		    	if data.rewardNum > #selects then
		    		return
		    	end
		    	for i=1,#selects do
		    		local idx = selects[i] + 1
		    		local reward = data.rewardList[idx]
		    		rewards[#rewards + 1] = reward
		    	end
		    	SevenMgr.TryToGetRewards ( data.taskId,selects,rewards )
		    end))
		end
	elseif state == 3 then
		wolf.UnitUIMgr:GetUINode(ui,"container_btn"):Hide()
		-- label_value:Hide()
		img_suc_tip:Show()

	elseif state == 4 or not data.access or string.len(data.access) < 1 then 
		wolf.UnitUIMgr:GetUINode(ui,"container_btn"):Hide()
		-- label_value:Hide()
		img_fail_tip:Show()
	end

	local container_btn = wolf.UnitUIMgr:GetUINode(ui,"container_btn")
	container_btn:SetIndex(index)

	local btn = container_btn:GetCurControl()
	UIbtn.MakeBtn(btn, text, func)
	wolf.UnitUIMgr:GetUINode(btn,"btn"):SetUIState(btn_state)

	local rewards = data.rewardList or {}
	local panel_rewards = wolf.UnitUIMgr:GetUINode(ui,"panel_rewards")
	for i=1,5 do
		local item = wolf.UnitUIMgr:GetUINode(panel_rewards,"item_"..i)
		if i > #rewards then
			item:Hide()
		else
			local data = rewards[i]
			if data.heroInfo then
				data.pic = data.heroInfo.pic
				local hero_datas = Config.GetDataWithId("hero", "champ_id")				
				data.quality = tonumber(hero_datas[tostring(data.heroInfo.champId)].aptitude)
			end
			UIicon.SetItem(item, UIicon.SevenRewardItem(data))
			item:Show()
		end
	end
end

function SevenView:SetTab( names ,idx )
	idx = idx or 0
	print("SetTab  "..idx)
	local range = {min = -1 , max = -1}
	local function ShowTabItem( evt )
        local item = evt:GetData_object()
        local idx = item:GetIndex()
        local ui = item:GetUIControl()
        local img_select = wolf.UnitUIMgr:GetUINode(ui, "img_select")
        img_select:Hide()
        local label = wolf.UnitUIMgr:GetUINode(ui, "img_label/label")
        label:SetTextStr(names[idx + 1])
        local img_red = wolf.UnitUIMgr:GetUINode(ui, "img_red")
        local red = SevenMgr.CheckIsShowSubRed( i )
        img_red:SetVisible(red)

        local img_finish = wolf.UnitUIMgr:GetUINode(ui, "img_finish")
        local finish = SevenMgr.CheckIsShowSubFinish( i )
        img_finish:SetVisible(finish)

        local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        	self:SwitchActiveView(idx)
        end)
        if range.min < 0 then
        	range.min = idx
        	if range.max < 0 then
        		range.max = idx
        	end
        elseif range.min > idx then
        	range.min = idx
        elseif range.max < idx then
        	range.max = idx - 1
        end

        local icon = wolf.UnitUIMgr:GetUINode(ui, "icon")
        local icon_1 = wolf.UnitUIMgr:GetUINode(ui, "icon_1")
        if idx == 0 then
        	icon:Hide()
        	icon_1:Show()
        else
        	icon:Show()
        	icon_1:Hide()
        end

	end
	self.box_tab:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,ShowTabItem)

	local function HideTabItem( evt )
		local idx = evt:GetData_int()
       	if idx == range.min then
       		range.min = range.min + 1
       	elseif idx == range.max then
       		range.max = idx - 1
       	end
	end
	self.box_tab:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide,HideTabItem)

	self.box_tab:SetItemNum(#names)
	self:SwitchActiveView(idx)

	local function BoxChangeScroll(event)
        local isTail = range.min + 3 >= #names
        local isHead = range.min == 0
        if isTail and isHead then
            self.panel_right_btn:Hide()
            self.panel_left_btn:Hide()
        elseif isHead and not isTail then
            self.panel_right_btn:Show()
            self.panel_left_btn:Hide()
        elseif isTail and not isHead then
            self.panel_right_btn:Hide()
            self.panel_left_btn:Show()
        elseif not isTail and not isHead then
            self.panel_right_btn:Show()
            self.panel_left_btn:Show()
        end
    end
    self.box_tab:GetScroll():SendEvtWhenChange()
    self.box_tab:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()
	-- local layout = wolf.UnitUIMgr:=GetUINode(self.ui, "Layout")
 --    local tab = wolf.UnitUIMgr:GetUINode(layout, "panel/tab")
 --    local Label_text = nil
 --    local Label_text_light = nil
 --    local img_red = nil
 --    local img_finish = nil
 --    local name = nil
 --    local red = false
 --    local finish = false

	-- for i=1,5 do
	-- 	if i <= #names then
			-- name = names[i]
			-- Label_text = wolf.UnitUIMgr:GetUINode(tab, "toggle_"..i.."/Label_text")
			-- Label_text:SetTextStr(name)
			-- Label_text_light = wolf.UnitUIMgr:GetUINode(tab, "toggle_"..i.."/Label_text_light")
			-- Label_text_light:SetTextStr(name)
			-- wolf.UnitUIMgr:GetUINode(tab, "toggle_"..i):Show()
			-- img_red = wolf.UnitUIMgr:GetUINode(tab, "toggle_"..i.."/img_red")
			-- red = SevenMgr.CheckIsShowSubRed( i )
			-- img_red:SetVisible(red)

			-- img_finish = wolf.UnitUIMgr:GetUINode(tab, "toggle_"..i.."/img_finish")
			-- finish = SevenMgr.CheckIsShowSubFinish( i )
			-- img_finish:SetVisible(finish)
	-- 	else
	-- 		wolf.UnitUIMgr:GetUINode(tab, "toggle_"..i):Hide()
	-- 	end

	-- end
end


function SevenView:ShowSummary( infos )
	local datas = infos.list
	Utils.DebugLog("Seven","SevenView:ShowHelp")
    PageMgr.OpenView("src.app.seven.view.UIDialogRewardInfo", Common.Pack(datas, false, "seven_day_reward_title"))
end

function SevenView:ShowHelp( infos )
	local datas = infos.list
	Utils.DebugLog("Seven","SevenView:ShowHelp")
    PageMgr.OpenView("src.app.seven.view.UIDialogRewardInfo", Common.Pack(datas, true, "san_slg_btn_common_help"))
end

function SevenView:ShowRewards( data )
	if not data then
		return
	end
	Utils.ShowSimpleRewards(data)
end


function SevenView:SwitchView( idx )
	local panel_select = nil
	if self.select then
		Utils.DebugLog("Seven","SevenView:SwitchView")
		Utils.DebugLog("Seven",self.select)
		panel_select = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/tab/btn_"..self.select.."/panel_select")
		panel_select:Hide()
	end
	idx = idx or 0
	Utils.DebugLog("Seven","SwitchView",idx)
	SevenMgr.LoadViewInfo(idx)
	panel_select = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns/tab/btn_"..(idx).."/panel_select")
	panel_select:Show()
end

function SevenView:SwitchActiveView( index )
	if self.tab_idx then
		local item = self.box_tab:GetItemControl(self.tab_idx - 1)
		local img_select = wolf.UnitUIMgr:GetUINode(item, "img_select")
		img_select:Hide()
	end
	Utils.DebugLog("Seven","SevenView:SwitchActiveView")
	Utils.DebugLog("Seven",index)
    
    local tabItem = self.box_tab:GetItemControl(index)
    local img_select = wolf.UnitUIMgr:GetUINode(tabItem, "img_select")
	img_select:Show()
    -- for i=0,2 do
    --     tabItem = tab:GetTabControl(i)
    --     local Label_text = wolf.UnitUIMgr:GetUINode(tabItem, "Label_text")
    --     local Label_text_light = wolf.UnitUIMgr:GetUINode(tabItem, "Label_text_light")
        
    --     if i == index then
    --         Label_text:Hide()
    --         Label_text_light:Show()
    --         -- x = 27
    --     else
    --         Label_text:Show()
    --         Label_text_light:Hide()
    --     end
    -- end

    self.tab_idx = index + 1
    self:RefreshBox()
end

return SevenView