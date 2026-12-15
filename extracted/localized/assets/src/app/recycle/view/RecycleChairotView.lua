local RecycleChairotView = class("RecycleChairotView", require "src.app.common.view.UIDialogNew")

function RecycleChairotView:ctor(ui,just_one)
	self.ui = ui

	self.TYPE = {CHIP = 1, CHARIOT = 2}

	self.sel_idx  = nil
    self._tSelVid = {
						[1] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 碎片
						[2] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 整车
                        [3] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 觉醒道具
					}
    self.callback   = nil
    self.selectCnt 	= 0
    self.tab_idx    = 0

    self.ui_piece   = nil
    self.ui_soldier = nil

	self.panel_tab 	 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
	self.panel_chip = wolf.UnitUIMgr:GetUINode(self.ui, "panel_chip")
	local box = wolf.UnitUIMgr:GetUINode(self.panel_chip, "box")
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowChariotChipItem(event)
    end)

	self.panel_chariot  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_chariot")
	local box = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "box")
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowChariotItem(event)
    end)

    self.panel_aweaking = wolf.UnitUIMgr:GetUINode(self.ui, "panel_aweaking")
    local box = wolf.UnitUIMgr:GetUINode(self.panel_aweaking, "box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowAweakingItem(event)
    end)

    local btn_left = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn_left")
    local btn_right = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn_right")
	UIHelper.SetBoxLRBtnActive(btn_left, btn_right, box, 257)

	self.btn_confirm = wolf.UnitUIMgr:GetUINode(self.ui, "btn_confirm")

	self.tab = UITab.MakeTabVerDlg(self.panel_tab, 192, 506, {"recycle_soul_select_chip", "recycle_soul_select_chariot","recycle_soul_select_aweaking"})
	self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event)
		self:SwitchTab(event)
	end)

	UIbtn.MakeBtn(self.btn_confirm, "san_slg_common_ok", function()
        local cnt = self:GetSelectCnt()
        if self.limit_num == 1 and cnt < self.limit_num then
            MessageInfo.ShowMsgError("recycle_select_chariot")
            return
        end

		PageMgr.CloseView()
		if self.callback then
			self.callback(self._tSelVid)
		end
	end)
	self.btn_confirm:Hide()
	self.panel_tab:Show()

	if just_one then
		self.panel_tab:Hide()
        local lbl_tips = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "lbl_tips")
        lbl_tips:Hide() 
	end

	self.super.ctor(self, DialogType.tishi)

	self.panel_chip:Hide()
	self.panel_chariot:Hide()
    self.panel_aweaking:Hide()
	self.ui:Hide()
end

function RecycleChairotView:Start(sel_index, _tSelVid, tab_idx, callback,title,limit_num)
    self.sel_idx   = sel_index
    self.tab_idx   = tab_idx or 0
    self.callback  = callback
    self.limit_num = limit_num or 6
    self._tSelVid  = clone(_tSelVid)

    if type(self._tSelVid[1]) ~= "table" then
        local _tSelVid = {
                        [1] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 碎片
                        [2] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 整车
                        [3] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 觉醒道具
                    }
        for i=1,#_tSelVid[2] do
            _tSelVid[2][i] = self._tSelVid[i]
        end
        self._tSelVid = _tSelVid
    end

    self._tOrignSel = _tSelVid
    self.selectCnt = self:GetSelectCnt()
    --
    self.super.Start(self, self.ui, title, nil, nil, nil, function()
        -- self._tSelVid = self._tOrignSel
    end)

    self.tab:InitTab(self.tab_idx)
    if limit_num == 1 then
        self.tab:Hide()
    end
end

function RecycleChairotView:Over()
	if self.ui_piece then
		self.ui_piece:Over()
		self.ui_piece = nil
	end
	if self.ui_soldier then
		self.ui_soldier:Over()
		self.ui_soldier = nil
	end
	if self.ui then
		self.ui:Hide()
		self.ui = nil
	end
	--
    self.super.Over(self)

    DoEvent.RemoveEvent(Evt.Evt_Chariot_List, self.eventID)
end

function RecycleChairotView:UpdateCurPanel(  )

	local box = wolf.UnitUIMgr:GetUINode(self.cur_panel, "box")
	box:SetItemNum(#self.datas)

	local cnt = self:GetSelectCnt()
	local sel_num_bg = wolf.UnitUIMgr:GetUINode(self.cur_panel, "select_nums")
	local sel_num = wolf.UnitUIMgr:GetUINode(sel_num_bg, "num")

	sel_num_bg:SetVisible(0 ~= cnt)
    sel_num:SetTextStr(cnt)

	self.btn_confirm:Show()
	self.cur_panel:Show()
end

-- 获得当前选择碎片或者武将的数量
function RecycleChairotView:GetSelectCnt()
    local selectCnt = 0
    print("GetSelectCnt")
    print(self._tSelVid)
    for _, _tVid in ipairs(self._tSelVid) do
        for _, v in ipairs(_tVid) do
            if -1 ~= v then
                selectCnt = selectCnt + 1
            end
        end
    end
    return selectCnt
end

function RecycleChairotView:GetChariotInfo(idx, callback)

    local function RefreshUI(cnt)
        if nil == cnt then
            -- print("--- server error ---")
            if idx == 1 then
                tips = "recycle_chariot_resolve_none_chip"
            elseif idx == 2 then
                tips = "recycle_chariot_resolve_none_chariot"
            else
                tips = "recycle_chariot_resolve_none_aweaking"
            end
            MessageInfo.ShowMsgError(tips)
            local visible = self.panel_tab:IsVisible()
            if not visible then
            	Utils.Delay(function ( ... )
            		PageMgr.CloseView()
            	end,0.1)
            	return
            end
        else
        	if cnt == 0 then
	        	local tips = ""
	        	if idx == 1 then
                    tips = "recycle_chariot_resolve_none_chip"
                elseif idx == 2 then
                    tips = "recycle_chariot_resolve_none_chariot"
                else
                    tips = "recycle_chariot_resolve_none_aweaking"
                end
	            MessageInfo.ShowMsgError(tips)
        	end
            local visible = self.panel_tab:IsVisible()
            if not visible and cnt == 0 then
                Utils.Delay(function ( ... )
                    PageMgr.CloseView()
                end,0.1)
                return
            end
        	if callback then
        		callback()
        	end
        end
    end
    local function SetDatas( datas )
    	self.datas = datas
    end
    local params = {func = SetDatas,id = idx}

    self.eventID = DoEvent.RequestEvent(Evt.Evt_Chariot_List, RefreshUI, params)
end

function RecycleChairotView:SwitchTab(event)
    local index = event:GetData_int() + 1
    self.tab_idx = index

    if self.cur_panel then
    	self.cur_panel:Hide()
    	self.cur_panel = nil
    end

    if self.tab_idx == 1 then
    	self.cur_panel = self.panel_chip
    elseif self.tab_idx == 2 then
        self.cur_panel = self.panel_chariot
    else
    	self.cur_panel = self.panel_aweaking
    end
    local callback = function (  )
    	self:UpdateCurPanel()
    end
	self:GetChariotInfo(index, callback)
end

--碎片
function RecycleChairotView:ShowChariotChipItem( event )
	local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex()

    local btn_select 	= wolf.UnitUIMgr:GetUINode(ui, "ui_btn_select")
    local img_yes 		= wolf.UnitUIMgr:GetUINode(ui, "img_yes")
    local img_noarmy    = wolf.UnitUIMgr:GetUINode(ui, "img_noarmy")
    local lbl_fate      = wolf.UnitUIMgr:GetUINode(ui, "lbl_fate")
    local hero_icon 	= wolf.UnitUIMgr:GetUINode(ui, "common_item_90")
    local rich_exp 		= wolf.UnitUIMgr:GetUINode(ui, "rich_exp")
    local equip_name 	= wolf.UnitUIMgr:GetUINode(ui, "name")
    local quality_bg 	= wolf.UnitUIMgr:GetUINode(ui, "qual_bg")
    
    local soul_def = self.datas[index + 1]
    if not soul_def then return end

    if false == table.indexof(self._tSelVid[1], soul_def.bagInfo.bagVid) then
        img_yes:Hide()
    else
        img_yes:Show()
    end

    img_noarmy:SetVisible(false)
    local txt = ""
    local template = "new_common"

    lbl_fate:SetTextStr(txt)
    lbl_fate:SetTextTemplate(template)

    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
    	self:Selcet(soul_def.bagInfo.bagVid,img_yes)
    end)
        
    UIicon.SetItem(hero_icon, UIicon.RecycleSoulData(soul_def.bagInfo))
    --
    local html_str = Utils.GenerateHtmlStr({"recycle_soul_num", "new_common2_24"}, {soul_def.bagInfo.num, "new_common_24"})
    rich_exp:SetTextStr(html_str)
    local quality = (soul_def.bagInfo and soul_def.bagInfo.quality) and soul_def.bagInfo.quality or 1
    equip_name:SetTextStr(soul_def.bagInfo.name)
    Utils.UpdateFontColorByQuality(equip_name, quality, "new_")
    quality_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
end

--战车
function RecycleChairotView:ShowChariotItem( event )
	local item  = event:GetData_object()
    local ui   = item:GetUIControl()
    local index = item:GetIndex() + 1
    
    local soul_def = self.datas[index]
    if not soul_def then return end

    local img_yes       = wolf.UnitUIMgr:GetUINode(ui, "btn_select_box/img_select")
    local item_chariot  = wolf.UnitUIMgr:GetUINode(ui, "item_chariot")
    local label_name    = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_name/label")
    local panel_tip     = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_tip")
    panel_tip:Hide()
    local img_seq       = wolf.UnitUIMgr:GetUINode(item_chariot, "img_seq")
    img_seq:Hide()
    local panel_star = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_star")
    self:UpdateStarPanel(panel_star,soul_def.chariotInfo.star,soul_def.chariotInfo.quality)
    -- local panel_star    = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_star")
    -- local img_frame = wolf.UnitUIMgr:GetUINode(panel_hero_card, "img_frame")
    -- local img_hero = wolf.UnitUIMgr:GetUINode(panel_hero_card, "clip/icon")
    -- local img_juexing   = wolf.UnitUIMgr:GetUINode(ui, "img_juexing")
    if false == table.indexof(self._tSelVid[2], soul_def.chariotInfo.chariotVid) then
        img_yes:Hide()
    else
        img_yes:Show()
    end
    local img_chariot = wolf.UnitUIMgr:GetUINode(item_chariot, "img_chariot")
    Utils.SetChariotBigModeByName( img_chariot,soul_def.chariotInfo.pic )

    -- local hero_data = Config.tHERO_ID[tostring(soul_def.heroId)]
    -- img_bz:SetImageInfo(Utils.GetHeroArms(tonumber(hero_data.role)))
    -- img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    -- img_juexing:SetVisible(soul_def.isJuexing~=0)
    
    if soul_def.chariotInfo.lv == 0 then
        label_name:SetTextStr(soul_def.chariotInfo.name)
    else
        label_name:SetTextStr(soul_def.chariotInfo.name .. "+" .. soul_def.chariotInfo.lv)
    end
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(soul_def.chariotInfo.quality))

    -- img_hero:SetImageFileInfo("Data/Art/Frame/pic/miniCard.module")
    -- img_hero:SetImageInfo(soul_def.chariotInfo.pic)
    -- img_hero:SetLocalScale(1.2)

    local btn_select_box = wolf.UnitUIMgr:GetUINode(ui, "btn_select_box")
    btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
    	self:Selcet(soul_def.chariotInfo.chariotVid,img_yes)
    end)

    local btn = wolf.UnitUIMgr:GetUINode(item_chariot, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        self:Selcet(soul_def.chariotInfo.chariotVid,img_yes)
    end)

    local panel_attr = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_attr")
    panel_attr:Show()
    local data = soul_def.chariotInfo
    local label = nil
    --att
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_att/label")
        label:SetTextStr(data.attAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.attColor))
    --def
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_def/label")
        label:SetTextStr(data.defAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.defColor))
    --hp
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_hp/label")
        label:SetTextStr(data.hpAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.hpColor))

end

--觉醒
function RecycleChairotView:ShowAweakingItem( event )
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex()

    local btn_select    = wolf.UnitUIMgr:GetUINode(ui, "ui_btn_select")
    local img_yes       = wolf.UnitUIMgr:GetUINode(ui, "img_yes")
    local img_noarmy    = wolf.UnitUIMgr:GetUINode(ui, "img_noarmy")
    local lbl_fate      = wolf.UnitUIMgr:GetUINode(ui, "lbl_fate")
    local hero_icon     = wolf.UnitUIMgr:GetUINode(ui, "common_item_90")
    local rich_exp      = wolf.UnitUIMgr:GetUINode(ui, "rich_exp")
    local equip_name    = wolf.UnitUIMgr:GetUINode(ui, "name")
    local quality_bg    = wolf.UnitUIMgr:GetUINode(ui, "qual_bg")
    
    local soul_def = self.datas[index + 1]
    if not soul_def then return end
    if false == table.indexof(self._tSelVid[3], soul_def.upStarItem.itemId) then
        img_yes:Hide()
    else
        img_yes:Show()
    end

    img_noarmy:SetVisible(false)
    local txt = ""
    local template = "new_common"

    lbl_fate:SetTextStr(txt)
    lbl_fate:SetTextTemplate(template)

    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        self:Selcet(soul_def.upStarItem.itemId,img_yes)
    end)
        
    UIicon.SetItem(hero_icon, UIicon.RecycleSoulData(soul_def.upStarItem))
    --
    local html_str = Utils.GenerateHtmlStr({"recycle_soul_num", "new_common2_24"}, {soul_def.upStarItem.num, "new_common_24"})
    rich_exp:SetTextStr(html_str)
    local quality = (soul_def.upStarItem and soul_def.upStarItem.quality) and soul_def.upStarItem.quality or 1
    equip_name:SetTextStr(soul_def.upStarItem.name)
    Utils.UpdateFontColorByQuality(equip_name, quality, "new_")
    quality_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
end

function RecycleChairotView:UpdateStarPanel( panel,star,quality )
    -- local img_juexing = wolf.UnitUIMgr:GetUINode(panel, "img_juexing")
    -- if star > 0 then
    --     img_juexing:Show()
    --     -- img_juexing:SetUIState(true)
    -- else
    --     img_juexing:Hide()
    --     -- img_juexing:SetUIState(false)
    -- end
    local max = 10 
    if quality < 6 or SanChariotStarLimit < 10 then
        max = 6
    end
    for i=1,10 do
        local star_node = wolf.UnitUIMgr:GetUINode(panel, "img_star"..i)
        star_node:Show()
        if star >= i then
            star_node:SetImageInfo("common_xing1")
        elseif i > max then
            star_node:Hide()
        else
            star_node:SetImageInfo("common_xing2")
        end
    end
end

function RecycleChairotView:Selcet( vid , img )
	local cnt = self:GetSelectCnt()
	local vids = self._tSelVid[self.tab_idx]
    local other_vids = self._tSelVid[4 - self.tab_idx]
	local index = table.indexof(vids, vid)
	if index then
		vids[index] = -1
		img:Hide()
	else
		if cnt >= self.limit_num then
			local tips = string.format(wolf.TranslateMgr:GetInstance():GetText("recycle_chariot_select_cnt_limit"),self.limit_num)
			MessageInfo.ShowMsgError(tips)
			return
		end 

        --优先第一位置
        if vids[self.sel_idx] == -1 and other_vids[self.sel_idx] == -1 then
            img:Show()
            vids[self.sel_idx] = vid
            return
        end

		for i=1,#vids do
			local _vid = vids[i]
			if _vid == -1 and other_vids[i] == -1 then
				img:Show()
				vids[i] = vid
				break
			end
		end
	end
end

function RecycleChairotView:GetSelectVids(_tVids)
	self._tSelVid = _tVids
end

return RecycleChairotView