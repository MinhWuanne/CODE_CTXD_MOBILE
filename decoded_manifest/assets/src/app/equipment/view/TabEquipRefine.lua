local TabEquipRefine = class("TabEquipRefine")

function TabEquipRefine:ctor(ui)
	self.ui = ui
    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.equip_pos = EquipmentMgr.EQUIP_POS_NONE

    self.exp_consume = {10, 20, 40, 80, 160, 320} -- 经验卷轴每秒消耗数量
    self.speedRate = 1  -- 每0.03秒吃一个卷轴  可以增大的倍数
    self.exp_index = 1/(0.03*self.speedRate)
    --
    self.tx_duration = 0.3
    self.tx_index = self.tx_duration/(0.03*self.speedRate)

    self.weapon_list = nil
    self.consume_timer = nil
    self.current_lv = 0
    self.current_exp = 0
    self.upgrade_cnt = 0
    self.action = nil

    self.chn_listener = nil
    self.vals_chn = {}
    self.pre_lv = 0
    self.lv_chn = 0
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

    self.next_grade_timer = nil
    self.upId = nil

    -- 属性名字列表
    self.attr_n = {"att", "def", "maxHp", "crit", "dodge", "antiCrit", "hit"}
    -- 百分比属性
    self.attr_p = {"crit", "dodge", "antiCrit", "hit"}

	self.panel_bar 		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_bar")
	self.panel_icon 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_icon")
	self.panel_attrs 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
	self.panel_exps 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_exps")
	self.panel_exp_add 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_exp_add")
	self.panel_master 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")
    self.btn_up         = wolf.UnitUIMgr:GetUINode(self.ui, "btn_up")

	self.panel_c_attr 	= wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_curr")
	self.panel_n_attr 	= wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_next")

    self.panel_equip_icon= wolf.UnitUIMgr:GetUINode(self.panel_icon, "panel_icon")
	self.equip_icon		= wolf.UnitUIMgr:GetUINode(self.panel_icon, "panel_icon/equip_icon")	
    self.equip_name     = wolf.UnitUIMgr:GetUINode(self.panel_icon, "lbl_name")

	self.btn_master 	= wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_master")
	self.btn_weapon 	= wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_weapon")

	self.master_lv	 	= wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_master/lbl_lv")

	self.btn_weapon:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		EquipmentMgr.equipTopCtrl:ShowRefineDetail(self.bagVid, self.refineInfo.current.jlLv)
	end)

    self.orignPos = self.panel_equip_icon:GetLocalPos()

    self.ui:Hide()

    UIbtn.MakeBtn(self.btn_up, "equipment_refine_upLv", function()
        local canRefine = EquipmentMgr.equipStrengthCtrl:CanRefine(self.bagVid)
        if canRefine then
            self:UpRefine()
        else
            MessageInfo.ShowMsgError("equipment_chain_top_tips")
        end
    end)

    self.refineRatio = {1, 1, 1, 1, 1, 1}
    self.lv_exp_map = nil
    local xml = Config.GetData("jl_exp")
    EquipmentMgr.EQUIP_MAX_REFINE_LV = #xml
    self.lv_exp_map = {}
    self.lv_exp_map[0] = 0
    for _, lv_data in pairs(xml) do
        self.lv_exp_map[tonumber(lv_data["id"])] = 
            self.lv_exp_map[tonumber(lv_data["id"]) - 1] + tonumber(lv_data["exp"])
    end
end

function TabEquipRefine:Start(hero_vid, equip_pos)
	self.hero_vid = hero_vid
	self.equip_pos = equip_pos
    self.vals_chn = {}
    self.bagVid = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos).bagVid

    self:_ShowEquipIconMove()
    
	local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else
            self.weapon_list = EquipmentMgr.equipStrengthCtrl:GetRefineWeapon(self.bagVid)
            self.refineInfo = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Refine)
            self.refineRatio = EquipmentMgr.equipStrengthCtrl:GetRefineRatio()
            self.material_list = EquipmentMgr.equipStrengthCtrl:GetRefineMaterial()
            self:UpdateUI(args[1], args[2])
            self.ui:Show()
        end
    end
    self.strengthID = DoEvent.RequestEvent(Evt.Evt_Equip_Strength_Info, RefreshUI, {hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Refine})
    --
    if not self.chn_listener then
        self.chn_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:ShowAttrTips()
        end)
    end
end

function TabEquipRefine:Over()
	DoEvent.RemoveEvent(Evt.Evt_Equip_Strength_Info, self.strengthID)
    if self.action then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
        self.action = nil
    end
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_master/panel_chn"):ClearChild()
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain/panel_chn"):ClearChild()
    if self.upId then
        Network.Remove_B(self.upId)
        self.upId = nil
    end
    if self.chn_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.chn_listener)
        self.chn_listener = nil
    end
    self.panel_equip_icon:SetLocalPos(self.orignPos)
    self.ui:Hide()
end

function TabEquipRefine:UpdateUI(hero_vid, equip_pos)
	if self.hero_vid ~= hero_vid or self.equip_pos ~= equip_pos then return end
	UIicon.SetIcon(self.equip_icon, self.refineInfo.current.type, self.refineInfo.current.pic)
    self.equip_name:SetTextStr(self.refineInfo.current.name)
    Utils.UpdateFontColorByQuality(self.equip_name, self.refineInfo.current.quality, "new_")

    self.btn_weapon:SetVisible(self.weapon_list ~= nil and #self.weapon_list ~= 0)

    local master_lv = EquipmentMgr.equipStrengthCtrl:GetMasterLv(hero_vid, EquipmentMgr.MASTER_TYPE.EquipRefine)
    EquipmentMgr.eqiupView:UpdateMasterView(self.panel_master, EquipmentMgr.MASTER_TYPE.EquipRefine, master_lv)
    EquipmentMgr.eqiupView:UpdateChainLv(self.panel_master, ChainMgr.chainTypes.EQUIPMENT_AWKENING)

    self:RefreshAttr()
    self:RefreshProgbar()
    self:RefreshConsume()
    self:SetUseColumnExpVal()
end

function TabEquipRefine:RefreshAttr()
	local curr_attr = self.refineInfo.current.attr
	local next_attr = self.refineInfo.next.attr
	local idx = 1
    local canRefine = EquipmentMgr.equipStrengthCtrl:CanRefine(self.bagVid)
    self.panel_n_attr:SetVisible(canRefine)
    local lbl_chain_top = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_chain_top")
    lbl_chain_top:SetVisible(not canRefine)
    lbl_chain_top:SetTextStr("equipment_chain_top_tips")
	for i, name in ipairs(self.attr_n) do
		if (curr_attr[name] or next_attr[name]) and idx < 5 then
			local p_attr  = wolf.UnitUIMgr:GetUINode(self.panel_c_attr, "rich_attr_" .. idx)
			local n_attr = wolf.UnitUIMgr:GetUINode(self.panel_n_attr, "rich_attr_" .. idx)
            local value_b = (type(curr_attr[name]) == "string") and curr_attr[name] or math.floor(curr_attr[name])
			local str = Utils.GetString("san_slg_attribute_" .. name) .. " " .. value_b
			local html_str = Utils.GenerateHtmlStr({str, "new_common2_24"})
			p_attr:SetTextStr(html_str)
            local value_a = (type(next_attr[name]) == "string") and next_attr[name] or math.floor(next_attr[name])
			n_attr:SetTextStr(Utils.GenerateHtmlStr({"san_slg_attribute_"..name, "new_common2_24"}, {" "..value_a, "new_ts2", 24}))
			idx = idx + 1
		end
	end
end

function TabEquipRefine:RefreshProgbar()
	local lbl_lv   = wolf.UnitUIMgr:GetUINode(self.panel_bar, "lbl_lv")
	local lbl_exp  = wolf.UnitUIMgr:GetUINode(self.panel_bar, "lbl_exp")
	local prog_bar = wolf.UnitUIMgr:GetUINode(self.panel_bar, "prog_bar")

	local lv = self.refineInfo.current.jlLv
	local exp = self.refineInfo.current.jlExp
	local exp_max = self.refineInfo.current.nextJlExp
    if exp_max < 0  or exp_max == nil then
        exp_max = 0
    end

	lbl_lv:SetTextStr(string.format(Utils.GetString("equipment_refine_lv"), lv))    
    local canRefine = EquipmentMgr.equipStrengthCtrl:CanRefine(self.bagVid)
    lbl_lv:SetTextTemplate(canRefine and "new_zhanli" or "new_red2")
	lbl_exp:SetTextStr(exp .. '/' .. exp_max)
	prog_bar:SetPercentage(exp/exp_max, true)
end

-- 设卷轴值
function TabEquipRefine:SetUseColumnExpVal()
    for i = 1, 4 do
        local rich = wolf.UnitUIMgr:GetUINode(self.panel_exp_add, "rich_" .. i)
        local material_def = self.material_list[i]
        if nil == material_def then return end
        local add_val = material_def.useResult[1].num
        local color = "new_" .. Utils.GetQuality(material_def.quality)
        local html_str = Utils.GenerateHtmlStr({"san_slg_attribute_heroExp", "new_common", 20}, {"+"..add_val, color, 20})
        rich:SetTextStr(html_str)
    end
end

function TabEquipRefine:RefreshConsume()
    for idx = self.panel_exps:GetChildNum(), 1, -1 do
        local item = self.panel_exps:GetChildByName(idx)
        local material_def = self.material_list[idx]
        if nil == material_def then return end

        local btn_top = UIicon.GetNodeUserInBtnTop(item, true)
        local plusNode = wolf.UnitUIMgr:CreateUITemplate("panel_btn_plus")
        btn_top:AddChild(plusNode)
        
        local function StartUse()
            self:StartUseMaterial(material_def, item)
        end
        local function AddPressListener()
            self:AddTouchEventListen(item, material_def, StartUse, "press")
        end
        self:AddTouchEventListen(item, material_def, AddPressListener, "click")
        AddPressListener()
    end
end

function TabEquipRefine:RefreshConsumeItem(item, material_def)
    UIicon.GetNodeUserInBtnTop(item, false):SetVisible(material_def.hasNum <= 0)
    UIicon.RefreshItem(item, UIicon.SoliderExpColumnData(material_def))
end

function TabEquipRefine:AddTouchEventListen(item, material_def, callback, event_type)
    UIicon.GetNodeUserInBtnTop(item, false):SetVisible(material_def.hasNum <= 0)
    if "click" == event_type then
        UIicon.SetItem(item, UIicon.SoliderExpColumnData(material_def), callback, 1, 1, 1)
    elseif "hold" == event_type then
        UIicon.SetItem(item, UIicon.SoliderExpColumnData(material_def), 1, callback, 1, 1)
    elseif "press" == event_type then
        UIicon.SetItem(item, UIicon.SoliderExpColumnData(material_def), 1, 1, callback, 1)
    elseif "release" == event_type then
        UIicon.SetItem(item, UIicon.SoliderExpColumnData(material_def), 1, 1, 1, callback)
    end
end

function TabEquipRefine:StartUseMaterial(material_def, item)
    if material_def.hasNum <= 0 then
        self:AddTouchEventListen(item, material_def, nil, "press")
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.BagItemInfo(material_def)))
    else
        self.use_timestamp = os.time()

        self.use_num = 0
        self.current_lv = self.refineInfo.current.jlLv
        self.pre_lv = self.refineInfo.current.jlLv
        self.quality = self.refineInfo.current.quality
        self.current_exp = self.refineInfo.current.jlExp + self:CalcExpMax(self.current_lv, self.quality)
        local canRefine = EquipmentMgr.equipStrengthCtrl:CanRefine(self.bagVid)
    
        local function DoUse(run_timer)
            if run_timer then  
                if not self.consume_timer then
                    local tx_idx = 1
                    local exp_idx = 1
                    self.consume_timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
                        local idx = (math.ceil(os.time()-self.use_timestamp) > #self.exp_consume) and #self.exp_consume or math.ceil(os.time()-self.use_timestamp)
                        local cnt = self.exp_consume[idx]
                        if exp_idx >= self.exp_index/cnt and canRefine then
                            self:DoUseMaterial(material_def, item)
                            exp_idx = 1
                        elseif not canRefine then                            
                            MessageInfo.ShowMsgError("equipment_chain_top_tips")
                        end
                        exp_idx = exp_idx + 1
                        if tx_idx >= self.tx_index and self.current_lv < EquipmentMgr.EQUIP_MAX_REFINE_LV and canRefine then
                            TipsMgr.UseEquipRefineExpTx(item:GetWorldPos(), cc.p(310, -227))
                            tx_idx = 1
                        end
                        tx_idx = tx_idx + 1
                    end, 0.03*self.speedRate, false)
                    if canRefine then
                        self:DoUseMaterial(material_def, item)
                    end
                    if self.current_lv < EquipmentMgr.EQUIP_MAX_REFINE_LV and canRefine then
                        TipsMgr.UseEquipRefineExpTx(item:GetWorldPos(), cc.p(310, -227))
                    end
                end
            else
                if canRefine then
                    self:DoUseMaterial(material_def, item)
                    if self.current_lv < EquipmentMgr.EQUIP_MAX_REFINE_LV and canRefine then
                        TipsMgr.UseEquipRefineExpTx(item:GetWorldPos(), cc.p(310, -227))
                    end
                else                    
                    MessageInfo.ShowMsgError("equipment_chain_top_tips")
                end
            end
        end
        local function EndUse()
            self:EndUseMaterial(material_def, item)
        end
        DoUse(false)
        self:AddTouchEventListen(item, material_def, function() DoUse(true) end, "hold")
        self:AddTouchEventListen(item, material_def, EndUse, "release")
    end
end

function TabEquipRefine:DoUseMaterial(material_def, item)
    local chain_limit = EquipmentMgr.equipStrengthCtrl:GetRefineChainLimit()
    if material_def.hasNum > 0 and (self.current_lv < chain_limit or chain_limit == 0) then
        local duration = os.time() - self.use_timestamp

        local function GetUseNum(idx)
            local use_num = 1
            if idx>#self.exp_consume then
                idx = #self.exp_consume
            end
            if idx == 0 then
                use_num = 1
            elseif 1/self.exp_consume[math.ceil(idx)] >= 0.03 then
                use_num = 1
            else
                use_num = math.ceil(self.exp_consume[math.ceil(idx)] * 0.03)
            end
            return use_num
        end
        local use_num = GetUseNum(math.ceil(duration))
        if material_def.hasNum < use_num then use_num = material_def.hasNum end

        local add_value = material_def.useResult[1].num        
        self.current_exp = self.current_exp + use_num * add_value

        if self.current_lv >= EquipmentMgr.EQUIP_MAX_REFINE_LV and (self.current_lv < chain_limit or chain_limit == 0) then
            MessageInfo.ShowMsgError("equip_refine_top_lv")
            self:EndUseMaterial(material_def, item)
            return
        end

        self.use_num = self.use_num + use_num

        while self.current_exp >= self:CalcExpMax(self.current_lv+1, self.quality)
              and self.current_lv+1 <= EquipmentMgr.EQUIP_MAX_REFINE_LV
               and (self.current_lv < chain_limit or chain_limit == 0) do
            self.current_exp = self:CalcExpMax(self.current_lv+1, self.quality)
            self.current_lv = self.current_lv + 1
            self:PlayLvUpgraded()
        end

        self.refineInfo.current.jlLv = self.current_lv
        self.refineInfo.current.jlExp = self.current_exp - self:CalcExpMax(self.current_lv, self.quality)
        self.refineInfo.current.nextJlExp = self:CalcExpMax(self.current_lv+1, self.quality) - self:CalcExpMax(self.current_lv, self.quality)

        self:RefreshProgbar()

        material_def.hasNum = material_def.hasNum - use_num
        self:RefreshConsumeItem(item, material_def)
    else
        self:EndUseMaterial(material_def, item)
    end  
end

function TabEquipRefine:EndUseMaterial(material_def, item)
    self:AddTouchEventListen(item, material_def, nil, "press")
    self:AddTouchEventListen(item, material_def, nil, "hold")
    self:AddTouchEventListen(item, material_def, nil, "release")

    local canRefine = EquipmentMgr.equipStrengthCtrl:CanRefine(self.bagVid)
    if not self.consume_timer and canRefine then
        MessageInfo.ShowMsgTips("hero_long_touch_used_refine", cc.pMul(cc.p(970, 240), wolf.SystemData:GetScaleMin()))
    end
    if self.consume_timer then
        self.consume_timer:TimerOver()
        self.consume_timer = nil
    end
    if self.use_num > 0 then
        self.pre_attr = self.refineInfo.current.attr
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        --
        EquipmentMgr.EquipmentUpRefine(self.hero_vid, self.equip_pos, material_def.itemId, self.use_num, function()
        	self:RefreshAttr()
        	self:RefreshProgbar()
        	self.master_lv:SetTextStr(self.refineInfo.strLv)

            if EquipmentMgr.equipStrengthCtrl:IsWeaponReach(self.bagVid, self.refineInfo.current.jlLv) then
                local weaponDef = EquipmentMgr.equipStrengthCtrl:GetRefineWeaponLv(self.bagVid, self.refineInfo.current.jlLv)
                local rewardDef = weaponDef.reward
                local _tReward = string.split(rewardDef, ";")
                for _, reward in ipairs(_tReward) do
                    local _t = string.split(reward, ",")
                    self.vals_chn[_t[1]] = _t[3]
                end
                self.lv_chn = 0
            else
                --
                self.vals_chn["att"] = self.refineInfo.current.attr.att - self.pre_attr.att
                self.vals_chn["def"] = self.refineInfo.current.attr.def - self.pre_attr.def
                self.vals_chn["maxHp"] = self.refineInfo.current.attr.maxHp - self.pre_attr.maxHp
                self.lv_chn = self.refineInfo.current.jlLv - self.pre_lv
            end
        end)
    end
end

function TabEquipRefine:DoPlayLvUpgraded()
    if self.upgrade_cnt <= 0 then return end
    self.next_grade_timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
    	self:OnPlayLvUpgradedEnd()
    end, 0.5)
end

function TabEquipRefine:OnPlayLvUpgradedEnd()
	if self.next_grade_timer then
	    wolf.TimerMgr:GetInstance():RemoveTimer(self.next_grade_timer)
	    self.next_grade_timer = nil
	end

    self.upgrade_cnt = self.upgrade_cnt - 1
    if self.upgrade_cnt > 0 then
        self:DoPlayLvUpgraded()
    end
end

function TabEquipRefine:PlayLvUpgraded()
    self.upgrade_cnt = self.upgrade_cnt + 1

    if 1 == self.upgrade_cnt then
        AudioMgr.PlaySound(AudioMgr.UISound.Upgrade)
        UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.ui, "panel_icon/img_eff_shine"))

        self:DoPlayLvUpgraded()
        self:RefreshAttr()
    end
end

function TabEquipRefine:CalcExpMax(lv, quality)
	local ratio = self.refineRatio[quality]
    if nil == self.lv_exp_map[lv] then return 0 end
    return math.round(self.lv_exp_map[lv] * ratio)
end

function TabEquipRefine:UpRefine()
    --wolf.Utility:TraceTimeBegin(0)
    --
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local pre_material_list = EquipmentMgr.equipStrengthCtrl:GetRefineMaterial()
            for k, pre_material in ipairs(pre_material_list) do
                local cur_material = recv_data.data.costs[k]
                if pre_material.hasNum > cur_material.num then
                    local item = self.panel_exps:GetChildByName(k)
                    TipsMgr.UseEquipRefineExpTx(item:GetWorldPos(), cc.p(310, -227))
                end
            end
            --
            self.pre_attr = self.refineInfo.current.attr
            --
            EquipmentMgr.equipStrengthCtrl:SetRefineAttr(self.bagVid, recv_data)
            EquipmentMgr.equipStrengthCtrl:SetRefineMaterial(recv_data.data.costs)
            --
            self.refineInfo = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(self.hero_vid, self.equip_pos, EquipmentMgr.E_TAB_INDEX.Refine)
            self.material_list = EquipmentMgr.equipStrengthCtrl:GetRefineMaterial()
            self:UpdateUI(self.hero_vid, self.equip_pos)
            --
            if EquipmentMgr.equipStrengthCtrl:IsWeaponReach(self.bagVid, self.refineInfo.current.jlLv) then
                local weaponDef = EquipmentMgr.equipStrengthCtrl:GetRefineWeaponLv(self.bagVid, self.refineInfo.current.jlLv)
                local rewardDef = weaponDef.reward
                local _tReward = string.split(rewardDef, ";")
                for i, reward in ipairs(_tReward) do
                    local _t = string.split(reward, ",")
                    self.vals_chn[_t[1]] = weaponDef.rewardList[i]:GetValueString(true)--_t[3]
                end
                self.lv_chn = 0
            else
                self.vals_chn["att"] = self.refineInfo.current.attr.att - self.pre_attr.att
                self.vals_chn["def"] = self.refineInfo.current.attr.def - self.pre_attr.def
                self.vals_chn["maxHp"] = self.refineInfo.current.attr.maxHp - self.pre_attr.maxHp
                self.lv_chn = 1
            end
            --
            EquipmentMgr.eqiupView:UpdateHeroAttr()
            local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
            equip_def.current = recv_data.data.current
            EquipmentMgr.eqiupView:UpdateEquipItems()
            --
            AudioMgr.PlaySound(AudioMgr.UISound.Upgrade)
            UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.ui, "panel_icon/img_eff_shine"))
            --
            --wolf.Utility:TraceTimeEnd("TabEquipRefine:UpRefine")
        end
    end
    self.upId = Network.Send_B("equip@upOneJingLianLv", {vid = self.bagVid, heroVid = self.hero_vid, num = 1}, Recv)
end

-- 大师等级提升
function TabEquipRefine:ShowMasterPromote(lv)
    local panel_chn = wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_master/panel_chn")
    local master_db  = wolf.UnitUIMgr:GetUINode(self.panel_master, "master_db")
    UIHelper.RunImageDB(master_db)

    local lbl_master_chn = UIHelper.CreateText("+1", "new_common", 20, {w = 128, h = 32})
    panel_chn:AddChild(lbl_master_chn)
    lbl_master_chn:SetLocalPos(cc.p(0, 63))
    local move = wolf.DoMoveBy:Create(2.4, cc.p(0, 40))
    local fadeout = wolf.DoFadeOut:Create(2.4)
    local sp = wolf.DoSpawn:Create(move, fadeout)
    local callback = wolf.DoCallFunc:Create(function()
        lbl_master_chn:LeaveParent()
        lbl_master_chn:UnActive()
        lbl_master_chn = nil
    end)
    lbl_master_chn:RunAction(wolf.DoSequence:Create(sp, callback))
end

function TabEquipRefine:ShowChainPromote(lv)
    local panel_chn = wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain/panel_chn")
    local chain_db  = wolf.UnitUIMgr:GetUINode(self.panel_master, "chain_db")
    UIHelper.RunImageDB(chain_db)

    local lbl_chain_chn = UIHelper.CreateText("+1", "new_common", 20, {w = 128, h = 32})
    panel_chn:AddChild(lbl_chain_chn)
    lbl_chain_chn:SetLocalPos(cc.p(0, 63))
    local move = wolf.DoMoveBy:Create(2.4, cc.p(0, 40))
    local fadeout = wolf.DoFadeOut:Create(2.4)
    local sp = wolf.DoSpawn:Create(move, fadeout)
    local callback = wolf.DoCallFunc:Create(function()
        lbl_chain_chn:LeaveParent()
        lbl_chain_chn:UnActive()
        lbl_chain_chn = nil
    end)
    lbl_chain_chn:RunAction(wolf.DoSequence:Create(sp, callback))
end

function TabEquipRefine:ShowAttrTips()
    local lv_str = string.format(Utils.GetString("hero_avatar_lv"), self.lv_chn)
    local s_title = Utils.GenerateHtmlStr({"tech_attr_1", "new_common", 30}, {lv_str, "new_ts2", 30})
    if self.lv_chn == 0 then
        local weaponDef = EquipmentMgr.equipStrengthCtrl:GetRefineWeaponLv(self.bagVid, self.refineInfo.current.jlLv)
        local str = string.format(Utils.GetString("equip_refine_weapon_activity_name"), weaponDef.name)
        s_title = Utils.GenerateHtmlStr({str, "new_common", 30})
    end
    local _t_tips = {
        title = (self.lv_chn == 0) and "equip_refine_weapon_activity" or "",
        sub_title = s_title,
        fightPower = ValueModify.GetValue(ValueModify.type.player_fight),
        fp_add = ValueModify.GetValue(ValueModify.type.player_fight)-self.pre_fp,
        attrs = self.vals_chn,
        TipsType = (self.lv_chn == 0) and 2 or 1,
        sp_disapear = (self.lv_chn == 0) and true or false,
        sp_target_pos = (self.lv_chn == 0) and cc.p(709, 600) or cc.p(0, 0),
        callback = function()
            self.vals_chn = {}
            if self.lv_chn == 0 then
                local weapon_db  = wolf.UnitUIMgr:GetUINode(self.panel_master, "weapon_db")
                UIHelper.RunImageDB(weapon_db)
            end
        end,
    }
    TipsMgr.AddTips(_t_tips)
end

function TabEquipRefine:_ShowEquipIconMove()
    if not self.action then
        self.action = UIHelper.FloatUpAndDown(self.panel_equip_icon, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
    end
end

return TabEquipRefine