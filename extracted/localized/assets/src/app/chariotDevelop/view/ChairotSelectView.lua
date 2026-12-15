local ChairotSelectView = class("ChairotSelectView", require "src.app.common.view.UIDialogNew")

function ChairotSelectView:ctor(ui)
	self.ui = ui

	self.TYPE = {CHIP = 1, CHARIOT = 2}

	self.sel_idx  = nil
    self.callback   = nil

	self.panel_chariot  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_chariot")
	local box = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "box")
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowChariotItem(event)
    end)

    local btn_left = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn_left")
    local btn_right = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn_right")
	UIHelper.SetBoxLRBtnActive(btn_left, btn_right, box, 257)

	self.btn_confirm = wolf.UnitUIMgr:GetUINode(self.ui, "btn_confirm")

	UIbtn.MakeBtn(self.btn_confirm, "san_slg_common_ok", function()
        local cnt = self:GetSelectCnt()
        if self.limit_num == 1 and cnt < self.limit_num then
            MessageInfo.ShowMsgError("recycle_select_chariot")
            return
        end

		PageMgr.CloseView()
		if self.callback then
            print("CONFIRM")
            print(self._tSelVid)
			self.callback(self._tSelVid, self.datas )
		end
	end)
	self.btn_confirm:Hide()

	self.super.ctor(self, DialogType.tishi)
end
--[[
    +data+chariotList+1+armyId [0]
                 | +lv [0]
                 | +picType [111]
                 | +star [0]
                 | +quality [3]
                 | +pic [huowuche]
                 | +hpAptitude [92]
                 | +name [水陆走舸]
                 | +attAptitude [58]
                 | +defAptitude [52]
                 | +attColor [2]
                 | +defColor [2]
                 | +hpColor [3]
                 | +chariotVid [3527]
                 | +itemId [5101]
                 +2+armyId [0]
                 | +lv [0]
                 | +picType [111]
                 | +star [0]
                 | +quality [3]
                 | +pic [huowuche]
                 | +hpAptitude [64]
                 | +name [水陆走舸]
                 | +attAptitude [82]
                 | +defAptitude [86]
                 | +attColor [3]
                 | +defColor [3]
                 | +hpColor [2]
                 | +chariotVid [3528]
                 | +itemId [5101]
]]
function ChairotSelectView:Start(datas,sel_index, _tSelVid, callback,title,limit_num)
    self.sel_idx   = sel_index
    self.callback  = callback
    self.limit_num = limit_num or 6
    self.datas     = datas
    self._tSelVid  = clone(_tSelVid)

    self._tOrignSel = _tSelVid
    self.selectCnt = self:GetSelectCnt()
    -- --
    self.super.Start(self, self.ui, title, nil, nil, nil, function()
        -- self._tSelVid = self._tOrignSel
    end)
    self:UpdateCurPanel()
end

function ChairotSelectView:Over()
	--
    self.super.Over(self)
end

function ChairotSelectView:UpdateCurPanel(  )

	local box = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "box")
	box:SetItemNum(#self.datas)

	local cnt = self:GetSelectCnt()
	local sel_num_bg = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "select_nums")
	local sel_num = wolf.UnitUIMgr:GetUINode(sel_num_bg, "num")

	sel_num_bg:SetVisible(0 ~= cnt)
    sel_num:SetTextStr(cnt)

	self.btn_confirm:Show()
	self.panel_chariot:Show()
end

-- 获得当前选择碎片或者武将的数量
function ChairotSelectView:GetSelectCnt()
    local selectCnt = 0
    for _, _tVid in ipairs(self._tSelVid) do
        if -1 ~= _tVid then
            selectCnt = selectCnt + 1
        end
    end
    return selectCnt
end

--战车
function ChairotSelectView:ShowChariotItem( event )
	local item  = event:GetData_object()
    local ui   = item:GetUIControl()
    local index = item:GetIndex() + 1
    
    local chariotInfo = self.datas[index]
    if not chariotInfo then return end

    local img_yes       = wolf.UnitUIMgr:GetUINode(ui, "btn_select_box/img_select")
    local item_chariot  = wolf.UnitUIMgr:GetUINode(ui, "item_chariot")
    local label_name    = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_name/label")
    local panel_tip     = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_tip")
    panel_tip:Hide()
    local img_seq       = wolf.UnitUIMgr:GetUINode(item_chariot, "img_seq")
    img_seq:Hide()
    local panel_star = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_star")
    self:UpdateStarPanel(panel_star,chariotInfo.star,chariotInfo.quality)
    -- local panel_star    = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_star")
    -- local img_frame = wolf.UnitUIMgr:GetUINode(panel_hero_card, "img_frame")
    -- local img_hero = wolf.UnitUIMgr:GetUINode(panel_hero_card, "clip/icon")
    -- local img_juexing   = wolf.UnitUIMgr:GetUINode(ui, "img_juexing")
    if false == table.indexof(self._tSelVid, chariotInfo.chariotVid) then
        img_yes:Hide()
    else
        img_yes:Show()
    end
    local img_chariot = wolf.UnitUIMgr:GetUINode(item_chariot, "img_chariot")
    Utils.SetChariotBigModeByName( img_chariot,chariotInfo.pic )

    -- local hero_data = Config.tHERO_ID[tostring(soul_def.heroId)]
    -- img_bz:SetImageInfo(Utils.GetHeroArms(tonumber(hero_data.role)))
    -- img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    -- img_juexing:SetVisible(soul_def.isJuexing~=0)
    
    if chariotInfo.lv == 0 then
        label_name:SetTextStr(chariotInfo.name)
    else
        label_name:SetTextStr(chariotInfo.name .. "+" .. chariotInfo.lv)
    end
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(chariotInfo.quality))

    -- img_hero:SetImageFileInfo("Data/Art/Frame/pic/miniCard.module")
    -- img_hero:SetImageInfo(soul_def.chariotInfo.pic)
    -- img_hero:SetLocalScale(1.2)

    local btn_select_box = wolf.UnitUIMgr:GetUINode(ui, "btn_select_box")
    btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
    	self:Selcet(chariotInfo.chariotVid,img_yes)
    end)

    local btn = wolf.UnitUIMgr:GetUINode(item_chariot, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        self:Selcet(chariotInfo.chariotVid,img_yes)
    end)
    local panel_attr = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_attr")
    panel_attr:Show()
    local label = nil
    --att
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_att/label")
        label:SetTextStr(chariotInfo.attAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(chariotInfo.attColor))
    --def
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_def/label")
        label:SetTextStr(chariotInfo.defAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(chariotInfo.defColor))
    --hp
        label = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_hp/label")
        label:SetTextStr(chariotInfo.hpAptitude)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(chariotInfo.hpColor))
end

function ChairotSelectView:UpdateStarPanel( panel,star,quality )
    -- local img_juexing = wolf.UnitUIMgr:GetUINode(panel, "img_juexing")
    -- if star > 0 then
    --     img_juexing:Show()
    --     -- img_juexing:SetUIState(true)
    -- else
    --     img_juexing:Hide()
    --     -- img_juexing:SetUIState(false)
    -- end
    local max = 10
    if SanChariotStarLimit < 10 or quality < 6 then
        max = 6
    end
    local node_list = {}
    for i=1,10 do
        local star_node = wolf.UnitUIMgr:GetUINode(panel, "img_star"..i)
        star_node:Show()
        if star >= i then
            star_node:SetImageInfo("common_xing1")
            table.insert(node_list, star_node)
        elseif i > max then
            star_node:Hide()
        else
            star_node:SetImageInfo("common_xing2")
            table.insert(node_list, star_node)
        end
    end
    UIHelper.RearrangementPos(panel, node_list)
end

function ChairotSelectView:Selcet( vid , img )
	local cnt = self:GetSelectCnt()
	local vids = self._tSelVid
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

        -- --优先第一位置
        -- if vids[self.sel_idx] == -1 and other_vids[self.sel_idx] == -1 then
        --     img:Show()
        --     vids[self.sel_idx] = vid
        --     return
        -- end
        local input = false
		for i=1,#vids do
			local _vid = vids[i]
			if _vid == -1 then
				img:Show()
				vids[i] = vid
                input = true
				break
			end
		end
        if not input then
            vids[#vids + 1] = vid
            img:Show()
        end
	end
    print(self._tSelVid)
end

function ChairotSelectView:GetSelectVids(_tVids)
	self._tSelVid = _tVids
end

return ChairotSelectView