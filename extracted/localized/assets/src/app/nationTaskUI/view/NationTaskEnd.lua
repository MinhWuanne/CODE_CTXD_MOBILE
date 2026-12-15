local NationTaskEnd = class("NationTaskEnd")
local TYPES = {GLORY = 2, NATION = 0, FORCE = 1}

function NationTaskEnd:ctor(isAnim)
	self.isAnim = isAnim
	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/national_task.layout", true)
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/root_nation")
	self.ui:Hide()
	--
	self.lbl_title = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/lbl_title")
	self.lbl_title:SetVisible(self.isAnim)
	local panel_renwukaishi = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/panel_renwukaishi")
	panel_renwukaishi:SetVisible(self.isAnim)
	
	local img_bg = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/img_bg")
	local btn_close = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/btn_close")
	btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		PageMgr.CloseView()
	end)
	btn_close:Hide()
	self.btn_close = btn_close
	if isAnim then
		self.modal, self.btn = Utils.AddModal(wolf.UnitUIMgr:GetUINode(self.layout, "layout_over"), 200)
		self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
			if self.tab_idx == TYPES.NATION then
				self.tab:InitTab(TYPES.FORCE)
			elseif self.tab_idx == TYPES.FORCE then
				self.tab:InitTab(TYPES.GLORY)
			end
			-- btn_close:Show()
		end)
		img_bg:Hide()
		
	else
		img_bg:Show()
	end

	local panel_btn = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/panel_btn")
	self.tab = wolf.UnitUIMgr:GetUINode(panel_btn, "tab")
	self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
		local idx = event:GetData_int()
		self:Switch(idx)
	end)
	self.tab_idx = -1
	self.ui = nil
	self.is_auto = isAnim

	if not self.is_auto then
		TYPES = {GLORY = 1, NATION = 0, FORCE = 2}
		local btn3 = wolf.UnitUIMgr:GetUINode(panel_btn, "tab/btn3")
		local name = wolf.UnitUIMgr:GetUINode(panel_btn, "tab/btn3/name")
		name:SetTextStr("nation_task_end_title_force")
		-- btn3:Hide()
		local name = wolf.UnitUIMgr:GetUINode(panel_btn, "tab/btn2/name")
		name:SetTextStr("nation_task_end_title_glory")
	else
		TYPES = {GLORY = 2, NATION = 0, FORCE = 1}
	end

	local panel_edit = wolf.UnitUIMgr:GetUINode(panel_btn, "panel_edit")
	local edit_input = wolf.UnitUIMgr:GetUINode(panel_edit, "edit_input")
	local btn_send = wolf.UnitUIMgr:GetUINode(panel_edit, "btn_send")
	UIbtn.MakeBtn(btn_send, "nation_task_repeat_send", function (  )

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips1")
            return
        end

		local text = edit_input:GetText()
        self:SendShot(text)
    end)

	self.top_layout = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_top")
	self.top_layout:SetVisible(not self.is_auto)

	self.Layout_mask_anim = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_mask_anim")
	self.Layout_mask_anim:SetVisible(false)

	if self:IsCross() then
		panel_btn:Hide()
		self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
			PageMgr.CloseView()
		end)
	end
end

function NationTaskEnd:Start(nation_info,idx)
	print("NationTaskEnd:Start@!#!@@")
	idx = idx or TYPES.NATION
	if nation_info then
		self.taskListE 	 = {nation_info}
		self.taskId   	 = nation_info.taskId or 0
		self.taskData 	 = nation_info["taskData" .. self.taskId] or {}
		self.taskName    = self.taskData.taskName
		self.taskResults = self.taskData.result.forceList or {}
		self.taskUid	 = nation_info.taskUniqueId
		
		if not self:IsCross() then
			self:RequestEnterShotGruop(self.taskUid)
		end
	end
	
	UITitle.SetTitle("NationTaskEnd", "national_task.layout", 3, "essay_question_title_name", nil, nil, TitleType.sp)

	if self:IsCross() then
		self.tab_idx = TYPES.NATION
		self.isAnim = false
		self:SwitchUI()
	else
		ChatMgr.SetDelegate(self)
		self.tab:InitTab(idx)
	end
end

function NationTaskEnd:Over()
	ChatMgr.SetDelegate(nil)

	if self.chat_id then
		self:RequestLeaveShotGruop(self.chat_id)
	end

	if self.modal then
		self.ui:Hide()
		Utils.RemoveModal(self.modal, true)
		self.modal = nil
		self.ui = nil
	end
	if self.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
		self.layout = nil
	end
	if self.shots then
		self.shots:StopShot()
	end
	DownloadMgr.DeleteAllDownload("NationTaskEnd")
	--告知服务器，已经看过战报
	Network.Send_C("nationReportHasShow",nil)
end

function NationTaskEnd:Switch( idx )
	if self.tab_idx == idx then
		return
	end
	local last = self.tab_idx
	self.tab_idx = idx

	if idx == TYPES.GLORY then
		self:RequestNationGlory()
	elseif idx == TYPES.NATION then
		self:RequestNationEndInfoList()
	elseif idx == TYPES.FORCE then
		-- if self.is_auto then
		-- 	self:RequestNationForce()
		-- else
		-- 	MessageInfo.ShowMsgError("nation_task_repeat_tip")
		-- 	self.tab_idx = last
		-- end
		self:RequestNationForce()
	end

end

function NationTaskEnd:SwitchUI(  )
	local idx = self.tab_idx

	if self.is_auto then
		UITitle.HideTitle("NationTaskEnd")
	else
		UITitle.ShowTitle("NationTaskEnd",TitleType.sp)
	end
	self.last_ui = self.ui
	
	if idx == TYPES.GLORY then
		self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/root_glory")
		self:UpdateGloryUI()
	elseif idx == TYPES.NATION then
		self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/root_nation")
		self:UpdateNationUI()
	elseif idx == TYPES.FORCE then
		self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/root_force")
		self:UpdateForceUI()
	end
	if not self.isAnim or self.last_ui == nil then
		if self.last_ui then
			self.last_ui:Hide()
		elseif self.isAnim then
			self:CheckNext()
		end
		self.ui:Show()
	else
		self:PlaySwitchAnmition()
	end
	
end

function NationTaskEnd:UpdateNationUI()
	self.lbl_title:SetTextStr(string.format(Utils.GetString("nation_task_finish"), self.taskName))
	--
	local con_result = wolf.UnitUIMgr:GetUINode(self.ui, "con_result")
	local bg_title = wolf.UnitUIMgr:GetUINode(self.ui, "bg_title")
	if self.taskId == WTag.TASK_CROSS_YZ then
		con_result:SetIndex(1)
		local ui_result = con_result:GetControlByIndex(1)
		for i = 1, 2 do
			local lbl_server = wolf.UnitUIMgr:GetUINode(ui_result, string.format("%d/lbl_server", i))
			local lbl_name = wolf.UnitUIMgr:GetUINode(ui_result, string.format("%d/lbl_name", i))
			local rich_result = wolf.UnitUIMgr:GetUINode(ui_result, string.format("%d/rich_result", i))
			local lbl_fp = wolf.UnitUIMgr:GetUINode(ui_result, string.format("%d/lbl_fp", i))
			if 1 == i then
				local lbl_result = wolf.UnitUIMgr:GetUINode(ui_result, "1/lbl_result")
				local result, template = WNTaskMgr.nationTaskData:GetResultByForceId(7)
				lbl_result:SetTextStr(result)
				lbl_result:SetTextTemplate(template)
				lbl_fp:SetTextStr(string.format(Utils.GetString("kfyz_result_info_25"), WNTaskMgr.nationTaskData:GetNationFpDelta("att")))
			else
				local panel_result = wolf.UnitUIMgr:GetUINode(ui_result, "2/panel_result")
				for i = 1, 3 do
					local lbl_result = wolf.UnitUIMgr:GetUINode(panel_result, "lbl_result_"..i)
					local result, template = WNTaskMgr.nationTaskData:GetResultByForceId(i)
					lbl_result:SetTextStr(result)
					lbl_result:SetTextTemplate(template)
				end
				lbl_fp:SetTextStr(string.format(Utils.GetString("kfyz_result_info_26"), WNTaskMgr.nationTaskData:GetNationFpDelta("def")))
			end
			local str, template = WNTaskMgr.nationTaskData:GetResultName(1==i and "att" or "def")
			rich_result:SetTextStr(Utils.GenerateHtmlStr({str, template, 43, 2}, {"", template, 43}))
			lbl_server:SetTextStr(WNTaskMgr.nationTaskData:GetServerName(1==i and "att" or "def") or "")
		end
	else
		con_result:SetIndex(0)
		local ui_result = con_result:GetControlByIndex(0)
		for _, result in ipairs(self.taskResults) do
			local nation = Utils.GetAreaType(result.forceId)
			local panel_nation = wolf.UnitUIMgr:GetUINode(ui_result, "panel_" .. nation)
			local icon_nation  = wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/nation_bg/icon_nation")
			local img_nation   = wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/img_nation")
			local con_results  = wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/con_results")
			local lbl_exp_add  = wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/panel_exp/lbl_exp")
			local lbl_lv       = wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/panel_exp/bg_lv/lbl_lv")
			local lbl_exp      = wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/panel_exp/bar_bg/lbl_exp")
			local bar          = wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/panel_exp/bar_bg/bar")
			--
			local panel_result = con_results:GetControlByIndex(self.taskId-1)
			con_results:SetIndex(self.taskId-1)
			if self.taskId == WTag.TASK_CROSS_TJXR or self.taskId == WTag.TASK_CROSS_QMX then
				panel_result = con_results:GetControlByIndex(WTag.TASK_TJXR-1)
				con_results:SetIndex(WTag.TASK_TJXR-1)
			end
			Utils.GetNationAlias(icon_nation, result.forceId)
			img_nation:SetImageInfo("img_force_" .. result.forceId)
			Utils.GetNationAlias(icon_nation, result.forceId)
			--
			local total_score = 0
			if self.taskId == WTag.TASK_GSCC then
				for i, turn_result in ipairs(result.turnList[1].requestList) do
					local turn 	   	 = wolf.UnitUIMgr:GetUINode(panel_result, tostring(i))
					local img_resule = wolf.UnitUIMgr:GetUINode(turn, "img_resule")
					local lbl_task   = wolf.UnitUIMgr:GetUINode(turn, "lbl_task")
					lbl_task:SetTextStr(turn_result.requestName)
					local label 	 = wolf.UnitUIMgr:GetUINode(img_resule, "label")
					if turn_result.isSucc then
						img_resule:SetImageInfo("common_tuzhang_bg2")
						label:SetTextStr("emperor_rule_info_3")
						label:SetTextTemplate("new_tuzhang2")
					else
						img_resule:SetImageInfo("common_tuzhang_bg3")
						label:SetTextStr("emperor_rule_info_4")
						label:SetTextTemplate("new_tuzhang3")
					end
				end
			elseif self.taskId == WTag.TASK_KJKT then
				for i, turn_result in ipairs(result.turnList) do
					local turn 	   	 = wolf.UnitUIMgr:GetUINode(panel_result, tostring(turn_result.turnId))
					local img_resule = wolf.UnitUIMgr:GetUINode(turn, "img_resule")
					local label 	 = wolf.UnitUIMgr:GetUINode(img_resule, "label")
					if turn_result.isSucc then
						img_resule:SetImageInfo("common_tuzhang_bg2")
						label:SetTextStr("emperor_rule_info_3")
						label:SetTextTemplate("new_tuzhang2")
					else
						img_resule:SetImageInfo("common_tuzhang_bg3")
						label:SetTextStr("emperor_rule_info_4")
						label:SetTextTemplate("new_tuzhang3")
					end
				end
			elseif self.taskId == WTag.TASK_MZRQ then
				local lbl_cnt = wolf.UnitUIMgr:GetUINode(panel_result, "lbl_cnt")
				lbl_cnt:SetTextStr(result.finishTurn)
			elseif self.taskId == WTag.TASK_TJXR then
				for i, turn_result in ipairs(result.turnList) do
					local turn 	 = wolf.UnitUIMgr:GetUINode(panel_result, tostring(turn_result.turn))
					local lbl_pt = wolf.UnitUIMgr:GetUINode(turn, "lbl_pt")
					lbl_pt:SetTextStr(turn_result.point)
				end
			elseif self.taskId == WTag.TASK_CROSS_TJXR or self.taskId == WTag.TASK_CROSS_QMX then
				for i = 1, 3 do
					local turn 	 = wolf.UnitUIMgr:GetUINode(panel_result, tostring(i))
					local turn_result = result.turnList[i]
					turn:SetVisible(turn_result~=nil)
					if turn_result then
						local lbl_pt = wolf.UnitUIMgr:GetUINode(turn, "lbl_pt")
						lbl_pt:SetTextStr(turn_result.point)
						total_score = total_score + turn_result.point
					end
				end
			elseif self.taskId == WTag.TASK_SDGS then
				local target_list = result.turnList
				if #target_list > 0 and not target_list[1].requestName then
					target_list = target_list[1].requestList
				end

				for i, turn_result in ipairs(target_list) do
					local turn 	   	 = wolf.UnitUIMgr:GetUINode(panel_result, tostring(i))
					local img_resule = wolf.UnitUIMgr:GetUINode(turn, "img_resule")
					local lbl_task   = wolf.UnitUIMgr:GetUINode(turn, "lbl_task")
					lbl_task:SetTextStr(turn_result.requestName)
					local label 	 = wolf.UnitUIMgr:GetUINode(img_resule, "label")
					if turn_result.isSucc then
						img_resule:SetImageInfo("common_tuzhang_bg2")
						label:SetTextStr("emperor_rule_info_3")
						label:SetTextTemplate("new_tuzhang2")
					else
						img_resule:SetImageInfo("common_tuzhang_bg3")
						label:SetTextStr("emperor_rule_info_4")
						label:SetTextTemplate("new_tuzhang3")
					end
				end
			end
			--
			local show_bar = true
			if self.taskId == WTag.TASK_CROSS_TJXR or self.taskId == WTag.TASK_CROSS_QMX then
				show_bar = false
				if self.taskId == WTag.TASK_CROSS_TJXR then
					lbl_exp_add:SetTextStr(string.format(Utils.GetString("cross_nation_task_exp"), result.rankScore+result.point))
				else
					lbl_exp_add:SetTextStr(string.format(Utils.GetString("all_star_game_task_end_exp"), total_score))
				end
			else
				lbl_lv:SetTextStr(result.nationLv)
				lbl_exp_add:SetTextStr(string.format(Utils.GetString("nation_task_exp"), result.expGet))
				lbl_exp:SetTextStr(result.nationExp .. "/" .. result.nationExpCeil)
				bar:SetPercentage(result.nationExp/result.nationExpCeil)
			end
			wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/panel_exp/bar_bg"):SetVisible(show_bar)
			wolf.UnitUIMgr:GetUINode(panel_nation, "panel_info/panel_exp/bg_lv"):SetVisible(show_bar)
		end
	end
end

function NationTaskEnd:UpdateGloryUI( is_push )

	local len = 0
	if self.glorys.NationMVP then
		for k,v in pairs(self.glorys.NationMVP) do
			len = len + 1
		end
	end

	if not self.glorys.NationMVP or len < 1 then
		self.glorys.NationMVP = {playerName = "",mvpForce = PlayerData.force,playerPic = "caiwenji",keepWinNum = 0,harmNum = 0,occupyNum = 0,eventType = 3,mvpPraiseNum = 0}
	end
	self.nation_idx = self.nation_idx or 1
	local uid = self.taskListE[self.nation_idx].taskUid or self.taskUid

	local data = self.glorys.NationMVP
	local hero = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/hero")
	local _data = UIicon.RolePics(data)
	UIicon.SetItem(hero,_data)
	DownloadMgr.AddDownloadPic("NationTaskEnd", _data.pic, hero)

	local label = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/img_name_bg/label")
	label:SetTextStr(tostring(data.playerName))
	local img = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/img_name_bg/img_force")
	Utils.GetNationAlias(img, data.mvpForce)
	Utils.GetNationAlias(img, data.mvpForce)

	local label = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/label_continuous/label")
	label:SetTextStr(Utils.GetValueStr( data.keepWinNum ))
	local img = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/label_continuous/img")
	if data.keepWinRank then
		img:SetImageInfo("icon_paihang_"..data.keepWinRank)
	else
		img:Hide()
	end

	local label = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/label_kill/label")
	label:SetTextStr(Utils.GetValueStr(data.harmNum))
	local img = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/label_kill/img")
	if data.harmRank then
		img:SetImageInfo("icon_paihang_"..data.harmRank)
	else
		img:Hide()
	end
	

	local label = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/label_occupied/label")
	label:SetTextStr(Utils.GetValueStr(data.occupyNum))
	local img = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/label_occupied/img")
	if data.occupyRank then
		img:SetImageInfo("icon_paihang_"..data.occupyRank)
	else
		img:Hide()
	end
	

	local label_like = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/label_like")
	if not is_push then
		label_like:SetTextStr(tostring(data.mvpPraiseNum))
		label_like.numValue = data.praiseNum
	end
	label_like:Hide()
	local btn_like = nil
	local btn_like_clicked = nil

	btn_like_clicked = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/btn_like_clicked")
	btn_like_clicked:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		self:RequestLike(uid,data.eventType, data.eventId,function ( ... )
			-- data.mvphasClickedLike = false
			-- -- self:PlayLickEffects(label_like,-1)
			-- btn_like:Show()
			-- btn_like_clicked:Hide()
		end)

	end)

	btn_like = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_best/btn_like")
	btn_like:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		self:RequestLike(uid,data.eventType, data.eventId,function ( ... )
			data.mvphasClickedLike = true
			btn_like:Hide()
			btn_like_clicked:Show()
		end)
	end)

	if data.mvphasClickedLike then
		btn_like:Hide()
		btn_like_clicked:Hide()
	else
		btn_like:Hide()
		btn_like_clicked:Hide()
	end
	local is_clicked = false

	for i=1,#self.glorys.eventList do
		local data = self.glorys.eventList[i]
		if data.hasclickedLike then
			is_clicked = true
			break
		end
	end

	for i=1,3 do
		local panel_wtask_glory = wolf.UnitUIMgr:GetUINode(self.ui, "panel_wtask_glory"..i)
		local data = self.glorys.eventList[i]
		if data then
			local hero = wolf.UnitUIMgr:GetUINode(panel_wtask_glory, "hero")
			local _data = UIicon.RolePics(data)
			UIicon.SetItem(hero,_data)
			DownloadMgr.AddDownloadPic("NationTaskEnd", _data.pic, hero)
			local label = wolf.UnitUIMgr:GetUINode(panel_wtask_glory, "img_name_bg/label")
			label:SetTextStr(tostring(data.playerName))
			local img = wolf.UnitUIMgr:GetUINode(panel_wtask_glory, "img_name_bg/img_force")
			Utils.GetNationAlias(img, data.playerForce)
			Utils.GetNationAlias(img, data.playerForce)
			local event_tip = require ("src.app.nationTaskUI.view.NationTaskEndEventTips").new(data)
			local rich = wolf.UnitUIMgr:GetUINode(panel_wtask_glory, "rich")
			rich:SetTextStr(event_tip:GetString())

			local label_like = wolf.UnitUIMgr:GetUINode(panel_wtask_glory, "label_like")
			if not is_push then
				label_like:SetTextStr(tostring(data.praiseNum))
				label_like.numValue = data.praiseNum
			end
			

			local btn_like = nil
			local btn_like_clicked = nil

			btn_like_clicked = wolf.UnitUIMgr:GetUINode(panel_wtask_glory, "btn_like_clicked")
			btn_like_clicked:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
				self:RequestLike(uid,data.eventType, data.eventId,function ( ... )
					-- data.hasclickedLike = false
					-- self:PlayLickEffects(label_like,-1)
					-- btn_like:Show()
					-- btn_like_clicked:Hide()
				end)

			end)

			btn_like = wolf.UnitUIMgr:GetUINode(panel_wtask_glory, "btn_like")
			btn_like:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
				self:RequestLike(uid,data.eventType, data.eventId,function ( ... )
					data.hasclickedLike = true
					btn_like:Hide()
					btn_like_clicked:Show()
				end)
			end)

			if data.hasclickedLike then
				btn_like:Hide()
				btn_like_clicked:Show()
			elseif not is_clicked then
				btn_like:Show()
				btn_like_clicked:Hide()
			else
				btn_like:Hide()
				btn_like_clicked:Hide()
			end
			panel_wtask_glory:Show()
		else
			panel_wtask_glory:Hide()
		end
	end

end

function NationTaskEnd:UpdateForceUI(idx)
	idx = idx or 1
	local pnbg = wolf.UnitUIMgr:GetUINode(self.ui, "pnbg")
	local clip = wolf.UnitUIMgr:GetUINode(pnbg, "clip")
	if not self.map_node then
		self.map_node = WPoolMgr.BorrowHzdt(  clip  ) 
	end
	local mapInfo = self.mapInfos.mapInfos[idx]
	local targetAreas = self.mapInfos.targetAreas
	local size = clip:GetSize()
	size.width = size.x - 52
	size.height = size.y - 80
	if targetAreas then
		self.map_node:DrawNationTaskMap( mapInfo.forceMaps,mapInfo.maxForceId,targetAreas[1].targetAreaId,targetAreas[2].targetAreaId,size)
	else
		self.map_node:DrawNationTaskMap( mapInfo.forceMaps,mapInfo.maxForceId,nil,nil,size)
	end

	self.map_node:SetLocalPos(cc.p(27,40))

	local label_page = wolf.UnitUIMgr:GetUINode(self.ui, "label_page")
	label_page:SetTextStr("- "..idx.." -")

	local left_btn = wolf.UnitUIMgr:GetUINode(self.ui, "panel_left_btn/btn")
	left_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		if self.is_auto and self.isAnim then
			if self.tab_idx == TYPES.NATION then
				self.tab:InitTab(TYPES.FORCE)
			elseif self.tab_idx == TYPES.FORCE then
				self.tab:InitTab(TYPES.GLORY)
			end
		end
		self:UpdateForceUI(idx - 1)
	end)
	left_btn:SetUIState(true)

	local right_btn = wolf.UnitUIMgr:GetUINode(self.ui, "panel_right_btn/btn")
	right_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		if self.is_auto and self.isAnim then
			if self.tab_idx == TYPES.NATION then
				self.tab:InitTab(TYPES.FORCE)
			elseif self.tab_idx == TYPES.FORCE then
				self.tab:InitTab(TYPES.GLORY)
			end
		end
		self:UpdateForceUI(idx + 1)
	end)
	right_btn:SetUIState(true)

	if idx < 2 then
		left_btn:SetUIState(false)
	end

	if idx > #self.mapInfos.mapInfos - 1 then
		right_btn:SetUIState(false)
	end

end

function NationTaskEnd:PlaySwitchAnmition(  )
	local pos = self.ui:GetLocalPos()
	self.ui:SetLocalPos(cc.p(pos.x + 1334,pos.y))
	self.ui:SetLocalAlpha(0)
	self.ui:Show()
	local targetPos = cc.p(pos.x -1334,pos.y)
	self:Move(self.last_ui,targetPos,"out")
	self:Move(self.ui,pos,"in",function ( ... )
		self:CheckNext()
	end)
end

function NationTaskEnd:Move( node,pos,fade_type,calback,duration )

	duration = duration or 1

	local moveAction = wolf.DoMoveTo:Create(duration, pos)
    local scaleAction = wolf.DoScaleTo:Create(duration, 1)
    
    local fade = nil
    if fade_type == "in" then
    	fade = wolf.DoFadeIn:Create(duration)
    else
    	fade = wolf.DoFadeOut:Create(duration)
    end
    local easeFadeAction = wolf.DoEaseInOut:Create(fade, 2)
    local easeMoveAction = wolf.DoEaseInOut:Create(moveAction, 2)
    local easeScaleAction = wolf.DoEaseInOut:Create(scaleAction, 2)
    local actionRoot = wolf.DoSpawn:Create(easeFadeAction, easeMoveAction, easeScaleAction)
    actionRoot:AddEventLua(Evt.Evt_Core_DoAction_Over, calback)
    node:RunAction(actionRoot)
end

function NationTaskEnd:PlayLickEffects( label,add_num )
	local num = tonumber(label:GetTextStr())
	Utils.PlayNumChangeAction(label, num, num + add_num)
end

function NationTaskEnd:CheckNext(  )

	if not self.isAnim then
		return
	end

	if self.last_ui then
		self.last_ui:SetLocalAlpha(255)
		local pos = self.last_ui:GetLocalPos()
		self.last_ui:SetLocalPos(cc.p(pos.x + 1334,pos.y))
		self.last_ui:Hide()
	end

	local duration = 2.5
	if self.tab_idx == TYPES.GLORY then
		self.isAnim = false
		self.btn_close:Show()
		self.Layout_mask_anim:SetVisible(false)
	elseif self.tab_idx == TYPES.NATION then
		Utils.Delay(function ( ... )
			if not self.isAnim and self.tab_idx ~= TYPES.NATION then
				return
			end
			self.tab:InitTab(TYPES.FORCE)
		end,duration)
	elseif self.tab_idx == TYPES.FORCE then
		Utils.Delay(function ( ... )
			if not self.isAnim and self.tab_idx ~= TYPES.FORCE then
				return
			end
			self.tab:InitTab(TYPES.GLORY)
		end,duration)
	end
end

function NationTaskEnd:SwitchNationInfos( idx )
	if self.lock_switch then
		return
	end
	idx = idx or 1

	local panel_btn = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/panel_btn")
	local btn3 = wolf.UnitUIMgr:GetUINode(panel_btn, "tab/btn3")

	if idx == 1 then
		btn3:Show()
	else
		btn3:Hide()
		if self.tab_idx == TYPES.FORCE then
			self.tab:InitTab(TYPES.NATION)
		end
	end

	local data = self.taskListE[idx]
	UITitle.SetTitleText(data.taskName,TitleType.sp,"NationTaskEnd")
	self:SwitchNationAction(function ( cb )
		local function enterGruop (  )
			if cb then
				cb()
			end
			if self.chat_id then
				self:RequestLeaveShotGruop(self.chat_id,function (  )
					self.chat_id = self.taskUid
					self:RequestEnterShotGruop(self.taskUid)
				end)
			else
				self.chat_id = self.taskUid
				self:RequestEnterShotGruop(self.taskUid)
			end
		end
		self:RequestNationEndInfo(data.taskUid, enterGruop)
		
	end)

	local label_date = wolf.UnitUIMgr:GetUINode(self.top_layout, "label_date")
	local format = wolf.TranslateMgr:GetInstance():GetText("nation_task_repeat_date_format")
	label_date:SetTextStr(os.date(format, tonumber(data.date) / 1000))

	local left_btn = wolf.UnitUIMgr:GetUINode(self.top_layout, "panel_left_btn/btn")
	left_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		self:SwitchNationInfos(idx - 1)
	end)
	left_btn:SetUIState(true)

	local right_btn = wolf.UnitUIMgr:GetUINode(self.top_layout, "panel_right_btn/btn")
	right_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		self:SwitchNationInfos(idx + 1)
	end)
	right_btn:SetUIState(true)

	if idx < 2 then
		left_btn:SetUIState(false)
	end

	if idx > #self.taskListE - 1 then
		right_btn:SetUIState(false)
	end 

	self.nation_idx = idx

end

function NationTaskEnd:SwitchNationAction( cb )
	if not self.ui then
		if cb then
			cb()
		end
		return
	end
	self.lock_switch = true
	local ShowNext = function ( ... )
		self:Move(self.ui,self.ui:GetLocalPos(),"in",function ( ... )
			self.lock_switch = false
		end,0.5)
		
	end
	self:Move(self.ui,self.ui:GetLocalPos(),"out",function ( ... )
		if cb then
			cb(ShowNext)
		end
	end,nil,0.5)
end

--[[
	弹幕相关
]]

function NationTaskEnd:InitShot( datas )
	if self.shots then
		self.shots:StopShot()
	else
		local panel_shot = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_shot/panel_shot")
		self.shots = require("src.app.common.message.ShotMessage").new(panel_shot, 160, 10,1)
		self.shots:SetLoop(-1)
		self.shots:SetOverlapping(false)
	end
	self.shots:SetShotDatas(datas)
	self.shots:StartShot()
end

function NationTaskEnd:AddShot( data ,uid )
	if uid and uid ~= self.taskUid then
		return
	end

	self.shots:AddShotData(data)
end

function NationTaskEnd:SendShot( msg )
	ChatMgr.SendTextContent(msg, ChatChannelType.NATIONTASKSHOT, function ( ... )
		local edit_input = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/panel_btn/panel_edit/edit_input")
		edit_input:SetText("")
	end,self.taskUid)
end

--[[
	网络相关
]]

function NationTaskEnd:RequestNationEndInfoList( )
    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
            self.taskListE = recv_data.data.tableList
            self:SwitchNationInfos()
        else
        	
        	if recv_data.data.msg then
        		MessageBox.ShowMsg(recv_data.data.msg)
        	end

        	if not self.taskListE or #self.taskListE < 1 then
        		PageMgr.CloseStackView("NationTaskEnd")
        	end
        end
    end

    if self.taskListE then
        Utils.DebugLog("Feat","使用本地缓存")
        self:SwitchUI()
        return
    end

    local ret = Network.Send_A_2("getNationTaskTableList",nil,recv)
end

function NationTaskEnd:RequestNationEndInfo( tid,cb )
	local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
            local data = nil

		    for i=1,#self.taskListE do
		    	local task = self.taskListE[i]
		    	if task.taskUid == tid then
		    		data = task
		    		break
		    	end
		    end
            data.detail = recv_data.data

			for i=1,5 do
				self.taskId = i
				self.taskUid = tid
				self.taskData 	 = data.detail["taskData" .. self.taskId]
				if self.taskData then
					self.taskName    = self.taskData.taskName
					self.taskResults = data.detail.forceList or {}
					self.glorys = {NationMVP = data.detail.NationMVP, eventList = data.detail.eventList}
					break
				end	
			end
			self:SwitchUI()
			if cb then
				cb()
			end
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
    end

    local data = nil

    for i=1,#self.taskListE do
    	local task = self.taskListE[i]
    	if task.taskUid == tid then
    		data = task
    		break
    	end
    end

    if data.detail then
        Utils.DebugLog("Feat","使用本地缓存")
        for i=1,5 do
			self.taskId = i
			self.taskUid = tid
			self.taskData 	 = data.detail["taskData" .. self.taskId]
			if self.taskData then
				self.taskName    = self.taskData.taskName
				self.taskResults = data.detail.forceList or {}
				self.glorys = {NationMVP = data.detail.NationMVP, eventList = data.detail.eventList}
				break
			end	
		end
		self:SwitchUI()
		if cb then
			cb()
		end
        return
    end

    local ret = Network.Send_A_2("getNationTaskEndInfo",{taskUid = tid},recv)
end

function NationTaskEnd:RequestNationForce(  )
	local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
            self.mapInfos = recv_data.data
            self:SwitchUI()
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
    end

    if self.mapInfos then
        Utils.DebugLog("Feat","使用本地缓存")
        self:SwitchUI()
        return
    end

    if TYPES.FORCE == 2 then
    	local ret = Network.Send_A_2("getHistoryForceMap",{["taskUid"] = tostring(self.taskUid)},recv)
    else
    	local ret = Network.Send_A_2("getForceMap",nil,recv)
    end
end

function NationTaskEnd:RequestNationGlory(  )
	local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
            self.glorys = recv_data.data
            self:SwitchUI()
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
    end

    if self.glorys then
        Utils.DebugLog("Feat","使用本地缓存")
        self:SwitchUI()
        return
    end

    local ret = Network.Send_A_2("getShowTimeTable",nil,recv)
end

function NationTaskEnd:RequestLike( uid, type, eid,calback )
	local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
            if calback then
            	calback()
            end
            self:UpdateGloryUI(true)
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
    end
    local ret = Network.Send_A_2("clickNationTableLike",{taskUid = uid, eventType = type, eventId = eid},recv)
end

function NationTaskEnd:RequestDisLike( uid,type, eid,calback )
	-- local function recv(evt_data)
 --        local recv_data = Network.RecvEvt(evt_data)
 --        if UserDefine.MsgRecvOK == recv_data.state then
 --            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
 --            if calback then
 --            	calback()
 --            end
 --            self:UpdateGloryUI()
 --        else
 --            MessageBox.ShowMsg(recv_data.data.msg)
 --        end
 --    end

 --    local ret = Network.Send_A_2("clickNationTableLike",{taskUid = uid, eventType = type, eventId = eid},recv)
end


--[[
	弹幕网络相关
]]
function NationTaskEnd:RequestEnterShotGruop( gid,cb )
	local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
            self:FormatShotDatas(recv_data.data.data.messages) 
            if cb then
            	cb()
            end
            self:InitShot(self.shot_datas)
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
    end

    local ret = Network.Send_A_2("joinNationReportChatChannel",{channelName = gid},recv)
end

function NationTaskEnd:FormatShotDatas( messages )
	self.shot_datas = {}
	if messages then
		for i=1,#messages do
			local message = messages[i]
			local data = {}
            data.name = message.from.name
            data.content = message.content
            data.forceId = message.from.forceId
			self.shot_datas[#self.shot_datas + 1] = data
		end
	end
end

function NationTaskEnd:RequestLeaveShotGruop( gid,cb )
	local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
            self.shot_datas = {}
            if cb then
            	cb()
            end
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
    end

    local ret = Network.Send_A_2("leaveNationReportChatChannel",{channelName = gid},recv)
end
--[[
    {
    "eventType": 3,
    "eventId": 0,
    "praiseNum": 1
}
    ]]
function NationTaskEnd:RecvPushLike( data )

	if self.tab_idx ~= TYPES.GLORY then
		return
	end

	local event = nil
	local key = "praiseNum"
	local panel_wtask_glory = nil
	local label = nil
	for i=1,#self.glorys.eventList do
		event = self.glorys.eventList[i]
		if event.eventType == data.eventType and event.eventId == data.eventId then
			panel_wtask_glory = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/root_glory/panel_wtask_glory"..i)
			break
		end
		event = nil
	end

	if not event then
		event = self.glorys.NationMVP
		key = "mvpPraiseNum"
		panel_wtask_glory = wolf.UnitUIMgr:GetUINode(self.layout, "layout_over/root_glory/panel_wtask_best")
	end
	label = wolf.UnitUIMgr:GetUINode(panel_wtask_glory, "label_like")
	local add = data.praiseNum - event[key]
	event[key] = data.praiseNum
	self:PlayLickEffects(label,add)
	self:UpdateGloryUI(true)
end

function NationTaskEnd:IsCross( )
	return MainUI.IsType("CrossMgr") or MainUI.IsType("EptMgr") or MainUI.IsType("CFTMgr")  or MainUI.IsType("QMXMgr")
end

return NationTaskEnd