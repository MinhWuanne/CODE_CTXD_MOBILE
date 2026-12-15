local TabRecycleEquip = class("TabRecycleEquip")

function TabRecycleEquip:ctor(ui)
	self.ui = ui

	self.iconList = {}
	self.equipID = nil
    self.tSelEquipVid = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}  -- 装备选中列表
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

function TabRecycleEquip:Start()
	self:SetUI(false)
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_equip_return_resources")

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
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "lblrc_tips"):Show()
	self.ui:Show()
end

function TabRecycleEquip:Over()
    self.panel_six:Hide()
	self.panel_soul:Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "lblrc_tips"):Hide()
	for _, item in pairs(self.iconList) do
		item:ClearUserNodeOnBtn()
	end
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_sel_soldier"):Show()
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Equip_List, self.equipID)
	--
    self.ui:Hide()
end

function TabRecycleEquip:SetUI()
    self.icon:SetImageInfo("jungong")
    self.lbl_tip:SetTextStr("")
    self.lbl_soul:SetTextStr("recycle_equip_obtain")
    self.lbl_soul:Show()
    --
	self:UpdateSelectIntro()
    --
    for i = 1, 6 do
    	local icon = wolf.UnitUIMgr:GetUINode(self.panel_six, tostring(i))
		if not self.iconList[i] then
			local cost_obj = require("src.app.equipment.view.CommonItemWithPlus").new(icon, function()
				self.tSelEquipVid[i] = -1
            	self:UpdateSelectIntro()
			end)
			table.insert(self.iconList, cost_obj)
		end
        local bagVid = self.tSelEquipVid[i]
		local data = self:GetData(bagVid)
		--
		self.iconList[i]:Start(data, -1==bagVid, function()
            local function RefreshUI(cnt)
                if nil == cnt then
                    -- print("--- server error ---")
                elseif cnt == 0 then
                    MessageInfo.ShowMsgError("recycle_soul_resolve_none_chip")
                else
					RecycleMgr.ShowSelectEquipView(i, self.tSelEquipVid, function(_tSelEquipVid)
		            	self.tSelEquipVid = _tSelEquipVid
		            	self:SetUI()
		            	self:UpdateSelectIntro()
		            end)
		        end
		    end
			self.equipID = DoEvent.RequestEvent(Evt.Evt_Recycle_Equip_List, RefreshUI)
		end)
    end
end

function TabRecycleEquip:UpdateSelectIntro()
	local soulCnt = RecycleMgr.equipmentListCtrl:GetSoulCnt(self.tSelEquipVid)
    wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num"):SetTextStr(soulCnt)
    if soulCnt > 0 then
        self.panel_soul:Show()
        self.panel_no_sel:Hide()
        self.is_selected = true
    else
        self.panel_no_sel:Show()
        self.panel_soul:Hide()
        self.is_selected = false
    end
end

function TabRecycleEquip:GetData(bagVid)
	if -1 == bagVid then
		return UIicon.CultivateTreasureAddData({})
	else
		return UIicon.RecycleSoulIconData(RecycleMgr.equipmentListCtrl:GetItemDefByVid(bagVid))
	end
end

function TabRecycleEquip:AutoSelect()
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
            local list = RecycleMgr.equipmentListCtrl:GetEquipList()
            if #list == 0 then
                MessageInfo.ShowMsgError("recycle_soul_resolve_none_merge")
            else
                for k, v in ipairs(list) do
                    local idx = table.indexof(self.tSelEquipVid, v.bagVid)
                    if false == idx then
                        local idx = FindIndex(self.tSelEquipVid)
                        if -1 ~= idx then
                            self.tSelEquipVid[idx] = v.bagVid
                        else
                            break
                        end
                    end
                end
                self:SetUI()
                self:UpdateSelectIntro()
            end
        end
    end
    self.equipID = DoEvent.RequestEvent(Evt.Evt_Recycle_Equip_List, RefreshUI)
end

function TabRecycleEquip:ConfirmRecycle()
    local str = Common.DialogBox_pic(28, RecycleMgr.equipmentListCtrl:GetSoulCnt(self.tSelEquipVid))
    local msg_data = Common.DialogBox_Str("recycle_equip_resolve_confirm", str)
	PageMgr.OpenView("src.app.common.view.UIDialogBox", Common.Pack("message_box_title", msg_data, str2, "san_slg_btn_common_ok", function()            
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                for _, bagVid in ipairs(self.tSelEquipVid) do
                    if -1 ~= bagVid then
                        RecycleMgr.equipmentListCtrl:RemoveSoulDefByVid(bagVid)
                    end
                end
    			self.tSelEquipVid = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}
                RecycleMgr.recycleView:RecycleCallFunc()
                PageMgr.CloseView()

                local data = recv_data.data
                if data[1] then
                    data = data[1]
                end
                data.pic = pic
                local reward = {}
                table.insert(reward, data)
                Utils.ShowRewards(reward)
            end
        end
	    local vids = {}
	    for _, bagVid in ipairs(self.tSelEquipVid) do
	        if -1 ~= bagVid then
	            table.insert(vids, bagVid)
	        end
	    end
        Network.Send_A("equip@equipChipDecompose", {bagVids = table.concat(vids, ",")}, Recv)
    end))
end

return TabRecycleEquip