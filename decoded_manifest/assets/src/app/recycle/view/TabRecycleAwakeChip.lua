local TabRecycleAwakeChip = class("TabRecycleAwakeChip")

function TabRecycleAwakeChip:ctor(ui)
	self.ui = ui

	self.iconList = {}
	self.soulID = nil
    self.tSelSoulVid = {
        [1] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 武将碎片选中列表
        [2] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 武将选中列表
    }
	--
	self.panel_detail = wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
	self.panel_intro  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")
	self.panel_six 	  = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_six")
	self.panel_soul   = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_soul")
    self.panel_no_sel = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel")
    
	--
	self.panel_btns = wolf.UnitUIMgr:GetUINode(self.panel_six, "panel_btns")
	self.btn_auto_sel = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_auto_sel")
	self.btn_sel_soldier = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_sel_soldier")
	--
	self.btn_resolve = wolf.UnitUIMgr:GetUINode(self.panel_soul, "btn_resolve")
	self.lbl_tip  = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_tip")
	self.icon 	  = wolf.UnitUIMgr:GetUINode(self.panel_soul, "icon")
	self.lbl_num  = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num")
	self.lbl_soul = wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_soul")
	--
	self.lbl_num:SetTextStr(0)

end

function TabRecycleAwakeChip:Start()
    UIbtn.MakeBtn(self.btn_sel_soldier, "recycle_select_full_awake", function()
        RecycleMgr.ShowSelectAwakeView(1, self.tSelSoulVid, 1, function(_tSelSoulVid)
            self.tSelSoulVid = _tSelSoulVid
            self:SetUI()
            self:UpdateSelectIntro()
        end)
    end)
    wolf.UnitUIMgr:GetUINode(self.panel_no_sel, "btn_detail"):Hide()
	self:SetUI(false)
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_soldier_awake_return_resources")
    
	UIbtn.MakeBtn(self.btn_auto_sel, "recycle_soul_resolve_auto", function()
		self:AutoSelect()
	end)
	UIbtn.MakeBtn(self.btn_resolve, "recycle_soul_resolve", function()
		self:ConfirmRecycle()
	end)
	--

    if self.is_selected then
        self.panel_no_sel:Hide()
        self.panel_soul:Show()
    else
        self.panel_no_sel:Show()
        self.panel_soul:Hide()
    end

    self.panel_six:Show()
	
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "lblak_tips"):Hide()
	self.ui:Show()
end

function TabRecycleAwakeChip:Over()
    self.icon:SetLocalScale(cc.p(0.8,0.8))
    self.panel_six:Hide()
	self.panel_soul:Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_btns, "lblak_tips"):Hide()
	for _, item in pairs(self.iconList) do
		item:ClearUserNodeOnBtn()
	end
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Awake_List, self.soulID)
	--
    wolf.UnitUIMgr:GetUINode(self.panel_soul, "icon_other"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num_other"):Hide()
    self.ui:Hide()
end

function TabRecycleAwakeChip:SetUI()
    self.icon:SetImageInfo("kuafurongyu")
    self.icon:SetLocalScale(cc.p(1.4,1.4))
    self.lbl_tip:SetTextStr("")
    self.lbl_soul:SetTextStr("recycle_awake_obtain")
    self.lbl_soul:Show()
    --

	self:UpdateSelectIntro()
    --
    for i = 1, 6 do
    	local icon = wolf.UnitUIMgr:GetUINode(self.panel_six, tostring(i))
		if not self.iconList[i] then
			local cost_obj = require("src.app.equipment.view.CommonItemWithPlus").new(icon, function()
				self.tSelSoulVid[1][i], self.tSelSoulVid[2][i] = -1, -1
            	self:UpdateSelectIntro()
			end)
			table.insert(self.iconList, cost_obj)
		end
        local bagVid = self.tSelSoulVid[1][i]
        local heroVid = self.tSelSoulVid[2][i]
		local data = self:GetData(bagVid, heroVid)
		--
		self.iconList[i]:Start(data, (-1==bagVid and -1==heroVid), function()
			RecycleMgr.ShowSelectAwakeView(i, self.tSelSoulVid, 0, function(_tSelSoulVid)
            	self.tSelSoulVid = _tSelSoulVid
            	self:SetUI()
            	self:UpdateSelectIntro()
            end)
		end)
		--
		self.iconList[i]:SetUserNodeOnBtn(function(node)
			local txt, template = self:GetItemNodeTextInfo(bagVid, heroVid)
			if not node then
				node = UIHelper.CreateRichText(Utils.GenerateHtmlStr({txt, template, 24}), 100)
				node:SetHorAligment(1)
				node:SetAnchorPoint(cc.p(0.5, 0.5))
				node:SetLocalPos(cc.p(90, 105))
			end
			node:SetTextStr(Utils.GenerateHtmlStr({txt, template, 24}))
			return node
		end, "soul_status")
    end
end

function TabRecycleAwakeChip:UpdateSelectIntro()
    local soulCnt,supCnt = RecycleMgr.awakeListCtrl:GetSoulCnt(self.tSelSoulVid[1], self.tSelSoulVid[2])
    wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num"):SetTextStr(soulCnt)

    if soulCnt > 0 or supCnt > 0 then
        self.panel_soul:Show()
        self.panel_no_sel:Hide()
        self.is_selected = true
    else
        self.panel_no_sel:Show()
        self.panel_soul:Hide()
        self.is_selected = false
    end

    if supCnt > 0 then
        wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num_other"):SetTextStr(supCnt)
        wolf.UnitUIMgr:GetUINode(self.panel_soul, "icon_other"):Show()
        wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num_other"):Show()
    else
        wolf.UnitUIMgr:GetUINode(self.panel_soul, "icon_other"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_soul, "lbl_num_other"):Hide()
    end
end

function TabRecycleAwakeChip:GetData(bagVid, heroVid)
	if -1 == bagVid and -1 == heroVid then
		return UIicon.CultivateTreasureAddData({})
	elseif -1 == bagVid then
		return UIicon.RecycleAwake(RecycleMgr.awakeListCtrl:GetHeroInfo(heroVid))
	elseif -1 == heroVid then
		return UIicon.RecycleSoulIconData(RecycleMgr.awakeListCtrl:GetSoulDefByVid(1, bagVid).bagInfo)
	end
end

function TabRecycleAwakeChip:GetItemNodeTextInfo(bagVid, heroVid)
	if -1 == bagVid and -1 == heroVid then
		return "", "new_common_24"
	elseif -1 == bagVid then
		local soulDef = RecycleMgr.awakeListCtrl:GetHeroInfo(heroVid)
		return soulDef.showLink and "card_yuanfen" or "", "new_touxiang_tishi"
	elseif -1 == heroVid then
		return RecycleMgr.awakeListCtrl:GetSoulText(1, bagVid)
	end
end

function TabRecycleAwakeChip:AutoSelect()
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
            local list = RecycleMgr.awakeListCtrl:GetSoulNoArmyList()
            
            local cnt1 = 0
            for i=1,6 do
                if self.tSelSoulVid[1][i] ~= -1 or self.tSelSoulVid[2][i] ~= -1 then
                    cnt1 = cnt1 + 1
                end
            end

            if #list == 0 then
                MessageInfo.ShowMsgError("recycle_awake_resolve_none_merge")
            else
                local cnt = 6 - (TableNum(self.tSelSoulVid[1]) + TableNum(self.tSelSoulVid[2]))
                print(self.tSelSoulVid)
                if cnt <= 0 then return end
                for _, t in ipairs(list) do
                    for k,v in pairs(t) do
                        local idx = table.indexof(self.tSelSoulVid[_], v.bagVid)
                        if false == idx then
                            local vid = -1
                            for i=1,6 do
                                if self.tSelSoulVid[1][i] == -1 and self.tSelSoulVid[2][i] == -1 then
                                    idx = i
                                    break
                                end
                            end

                            if idx and cnt > 0 then
                                self.tSelSoulVid[_][idx] = v.bagVid
                                cnt = cnt - 1
                            else
                                break
                            end
                        end
                    end
                end
                local cnt2 = 0
                for i=1,6 do
                    if self.tSelSoulVid[1][i] ~= -1 or self.tSelSoulVid[2][i] ~= -1 then
                        cnt2 = cnt2 + 1
                    end
                end

                if cnt1 == cnt2 then
                    MessageInfo.ShowMsgError("recycle_awake_resolve_none_merge")
                end
            
                self:SetUI()
                self:UpdateSelectIntro()
            end
        end
    end
    self.soulID = DoEvent.RequestEvent(Evt.Evt_Recycle_Awake_List, RefreshUI, 1)
end

function TabRecycleAwakeChip:ConfirmRecycle()
    local cnt_1,cnt_2 = RecycleMgr.awakeListCtrl:GetSoulCnt(self.tSelSoulVid[1], self.tSelSoulVid[2])
    local str = nil
    local msg_data = nil

    if cnt_2 ~= 0 then
        str = Common.DialogBox_pic(46, cnt_1)
        msg_data = Common.DialogBox_Str("recycle_awake2_resolve_confirm", str,Common.DialogBox_pic(59, cnt_2))
    else
        str = Common.DialogBox_pic(46, cnt_1)
        msg_data = Common.DialogBox_Str("recycle_awake1_resolve_confirm", str)
    end

	PageMgr.OpenView("src.app.common.view.UIDialogBox", Common.Pack("message_box_title", msg_data, str2, "san_slg_btn_common_ok", function()            
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                for idx, _tVids in ipairs(self.tSelSoulVid) do
                    for _, vid in ipairs(_tVids) do
                        if -1 ~= vid then
                            RecycleMgr.awakeListCtrl:RemoveSoulDefByVid(vid, idx)
                        end
                    end
                end
			    self.tSelSoulVid = {
			        [1] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 武将碎片选中列表
			        [2] = {[1]=-1, [2]=-1, [3]=-1, [4]=-1, [5]=-1, [6]=-1}, -- 武将选中列表
			    }
                RecycleMgr.recycleView:RecycleCallFunc()
                PageMgr.CloseView()

                -- local data = recv_data.data
                -- if data[1] then
                --     data = data[1]
                -- end
                -- data.pic = pic
                local reward = recv_data.data.returnList
                Utils.ShowRewards(reward)
            end
        end
        local vids1, vids2 = {}, {}
        for _, id in ipairs(self.tSelSoulVid[1]) do
            if -1 ~= id then
                table.insert(vids1, id)
            end
        end
        for _, id in ipairs(self.tSelSoulVid[2]) do
            if -1 ~= id then
                table.insert(vids2, id)
            end
        end
        local param1 = table.concat(vids1, ",")
        local param2 = table.concat(vids2, ",")
        local params = nil
        if #param1 > 1 and  #param2 > 1 then
            params = param1..","..param2
        else
            params = #param1 > 1 and param1 or param2
        end

        Network.Send_A("hero@decomposeJx", {bagVids = params}, Recv)
    end))
end

return TabRecycleAwakeChip