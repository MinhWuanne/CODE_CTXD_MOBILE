local TabRecycleTreasureChip = class("TabRecycleTreasureChip")

function TabRecycleTreasureChip:ctor(ui)
	self.ui = ui

	self.iconList = {}
	self.treasureChipID = nil
    self.tSelTreasureChipVid = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}  -- 装备选中列表
	--
	self.panel_detail = wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
	self.panel_intro  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")
	self.panel_six 	  = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_six")
	self.panel_soul   = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_soul")
    self.panel_no_sel = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel")
	--
	self.panel_btns = wolf.UnitUIMgr:GetUINode(self.panel_six, "panel_btns")
	self.btn_auto_sel = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_auto_sel")
	--
	self.btn_resolve = wolf.UnitUIMgr:GetUINode(self.panel_soul, "btn_resolve")
	self.lbl_tip  = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_tip")
	self.icon 	  = wolf.UnitUIMgr:GetUINode(self.panel_soul, "icon")
	self.lbl_num  = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num")
	self.lbl_soul = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_soul")
	--
	self.lbl_num:SetTextStr(0)
end

function TabRecycleTreasureChip:Start()
	self:SetUI()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_treasure_resources")

	UIbtn.MakeBtn(self.btn_auto_sel, "recycle_soul_resolve_auto", function()
		self:AutoSelect()
	end)
	UIbtn.MakeBtn(self.btn_resolve, "recycle_soul_resolve", function()
		self:ConfirmRecycle()
	end)
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_sel_soldier"):Hide()
	--
    self.panel_six:Show()
	if self.is_selected  then
        self.panel_no_sel:Hide()
        self.panel_soul:Show()
    else
        self.panel_no_sel:Show()
        self.panel_soul:Hide()
    end
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "lblr_tips"):Show()
	self.ui:Show()
end

function TabRecycleTreasureChip:Over()
    self.panel_six:Hide()
	self.panel_soul:Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "lblr_tips"):Hide()
	for _, item in pairs(self.iconList) do
		item:ClearUserNodeOnBtn()
	end
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_sel_soldier"):Show()
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Treasure, self.treasureChipID)
	--
    self.ui:Hide()
end

function TabRecycleTreasureChip:SetUI(isSelect)
    self.lbl_tip:SetTextStr("recycle_treasure_resources_tip")
    self.lbl_soul:SetTextStr("")
    self.icon:SetImageInfo("")
    self.lbl_num:SetTextStr("")
    if false == isSelect then  -- 确认分解重置选择的宝物
        self.tSelTreasureChipVid = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}
    end
    --
    self.is_selected = false
    for i = 1, 6 do
    	local icon = wolf.UnitUIMgr:GetUINode(self.panel_six, tostring(i))
		if not self.iconList[i] then
			local cost_obj = require("src.app.equipment.view.CommonItemWithPlus").new(icon, function()
				self.tSelTreasureChipVid[i] = -1
                self:SetUI()
			end)
			table.insert(self.iconList, cost_obj)
		end
        local bagVid = self.tSelTreasureChipVid[i]
		local data = self:GetData(bagVid)
        if bagVid ~= -1 then
            self.is_selected = true
        end
		--
		self.iconList[i]:Start(data, -1==bagVid, function()
            local function RefreshUI(cnt)
                if nil == cnt then
                    -- print("--- server error ---")
                elseif cnt == 0 then
                    MessageInfo.ShowMsgError("recycle_soul_resolve_none_chip")
                else
                    self.list = RecycleMgr.treasureCtrl:GetTreasureInfoList()
                    local function ConfirmSelect(selectVids, multiSelectList)
                        self.tSelTreasureChipVid = multiSelectList
                        self:SetUI()
                    end
                    PageMgr.OpenView("src.app.equipment.view.TreasureSelectView", Common.Pack(
                        "recycle_recycle_select_treasure_to_chip",
                        nil,
                        self.list,
                        6,
                        self.tSelTreasureChipVid,
                        ConfirmSelect))
		        end
		    end
			self.treasureChipID = DoEvent.RequestEvent(Evt.Evt_Recycle_Treasure, RefreshUI)
		end)
    end
    if self.is_selected then
        self.panel_no_sel:Hide()
        self.panel_soul:Show()
    else
        self.panel_no_sel:Show()
        self.panel_soul:Hide()
    end
end

function TabRecycleTreasureChip:GetData(bagVid)
	if -1 == bagVid then
		return UIicon.CultivateTreasureAddData({})
	else
		return UIicon.RecycleSoulIconData(RecycleMgr.treasureCtrl:GetTreasureDefByVid(bagVid).info)
	end
end

function TabRecycleTreasureChip:AutoSelect()
    local function FindIndex(_t1, _t2)
        for idx, v in ipairs(_t1) do
            if v == -1 then
                if _t2 then
                    if _t2[idx] == -1 then
                        return idx
                    end
                else
                    return idx
                end
            end
        end
        return -1
    end
    local function TableNum(_t)
        local cnt = 0
        for _, v in ipairs(_t) do
            if -1 ~= v then
                cnt = cnt + 1
            end
        end
        return cnt
    end
    local function RefreshUI(cnt)
        if nil == cnt then
            -- print("--- server error ---")
        else
            local list = RecycleMgr.treasureCtrl:GetTreasureList()
            if #list == 0 then
                MessageInfo.ShowMsgError("recycle_soul_resolve_none_chip")
            else
                for k, v in ipairs(list) do
                    local idx = table.indexof(self.tSelTreasureChipVid, v.info.bagVid)
                    if false == idx then
                        local idx = FindIndex(self.tSelTreasureChipVid)
                        if -1 ~= idx then
                            self.tSelTreasureChipVid[idx] = v.info.bagVid
                        else
                            break
                        end
                    end
                end
                self:SetUI()
            end
        end
    end
    self.treasureChipID = DoEvent.RequestEvent(Evt.Evt_Recycle_Treasure, RefreshUI)
end

function TabRecycleTreasureChip:ConfirmRecycle()
    PageMgr.OpenView("src.app.recycle.view.RecyclePreview", Common.Pack(self.tSelTreasureChipVid, RecycleMgr.SHOW_TAB.TREASURECHIP, 0), Common.Pack(RecycleMgr.ui_preview))
end

return TabRecycleTreasureChip