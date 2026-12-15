local TabTreasureStrength = class("TabTreasureStrength")

function TabTreasureStrength:ctor(ui)
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.equip_pos = EquipmentMgr.EQUIP_POS_NONE

	self.treasureExp = Config.GetData("treasure_lvlup")
	self.select_list = {} -- 选中宝物列表
	self.select_pos = -1
    self.add_lv = 0
    self.timer = nil
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    self.attr_growth = {
                        ["maxHp"] = 0,
                        ["att"] = 0,
                        ["def"] = 0,
                        ["lv"] = 0,
                    }

    self.treasureID = nil
    self.isMasterAchive = false
    self.action = nil
    self.fp_listener = nil

	self.ui = ui
    self.ui:Hide()

	self.panel_prog			= wolf.UnitUIMgr:GetUINode(self.ui, "panel_prog")
	self.panel_sel_icons	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_sel_icons")
	self.panel_attrs		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
	self.panel_icon 		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_icon")
    self.panel_master       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")

	self.btn_strength 		= wolf.UnitUIMgr:GetUINode(self.ui, "btn_strength")
	self.btn_auto_add 		= wolf.UnitUIMgr:GetUINode(self.ui, "btn_add")
	self.lbl_cost			= wolf.UnitUIMgr:GetUINode(self.ui, "lbl_cost")
	self.lbl_addLv			= wolf.UnitUIMgr:GetUINode(self.panel_prog, "lbl_add_lv")
	self.rich_exp			= wolf.UnitUIMgr:GetUINode(self.panel_prog, "rich_exp")
	self.lbl_lv				= wolf.UnitUIMgr:GetUINode(self.panel_prog, "lbl_lv")
	self.prog_bar			= wolf.UnitUIMgr:GetUINode(self.panel_prog, "prog_bar")
	self.prog_bar_b			= wolf.UnitUIMgr:GetUINode(self.panel_prog, "prog_bar_b")
	self.panel_attr_name	= wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_name")
	self.panel_attr_val		= wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val")
    self.panel_equip_icon   = wolf.UnitUIMgr:GetUINode(self.panel_icon, "panel_equip_icon")
	self.equip_icon 		= wolf.UnitUIMgr:GetUINode(self.panel_icon, "panel_equip_icon/equip_icon")
	self.lbl_name	 		= wolf.UnitUIMgr:GetUINode(self.panel_icon, "lbl_name")

    self.orignPos = self.panel_equip_icon:GetLocalPos()

    for i = 1, 4 do
    	local child = self.panel_sel_icons:GetChildByName(i)
    	local btn_add = wolf.UnitUIMgr:GetUINode(child, "con_add/add")
    	local btn_remove = wolf.UnitUIMgr:GetUINode(child, "con_add/btn")
    	local img_add = wolf.UnitUIMgr:GetUINode(child, "con_add/add/img_add")
        local function PlusAction()
            img_add:Hide()
            img_add:PlayShow()
        end
        img_add:AddEventLua(Evt.Evt_Core_UI_Show_Over, PlusAction)
        img_add:Hide()
        img_add:PlayShow()
        local function AddTreasure()
            local cur_lv = self.treasure_info.current.lv
            if not self.treasureExp[cur_lv] then
                MessageInfo.ShowMsgError("equip_refine_top_lv")
            else
            	self.select_pos = tonumber(child:GetNodeName())
                local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
                EquipmentMgr.GetTreasureUpMaterials(equip_def.bagVid, 0, function()
                    self.materials_list = EquipmentMgr.materials_list
                    if 0 == #self.materials_list then
                        MessageInfo.ShowMsgError("has_none_exp_treasure")
                    else
                    	EquipmentMgr.equipTopCtrl:ShowSelExpTreasure(self.select_pos, function()
                            self:UpdateSelectExp()
                            self:_UpdateAttr()
                        end, self:GetExpForStrengthToMaxLv())
                    end
                end)
            end
        end
        local function RemoveTreasure()
            NEquipmentData.StrengthBtnFlag[tonumber(child:GetNodeName())].select = false
            NEquipmentData.StrengthBtnFlag[tonumber(child:GetNodeName())].index = -1
            self:UpdateSelectExp()
            self:_UpdateAttr()
            wolf.UnitUIMgr:GetUINode(child, "con_add"):SetIndex(0)
        end
        btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, AddTreasure)
        btn_remove:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, RemoveTreasure)
    end
	UIbtn.MakeBtn(self.btn_auto_add, "equip_btn_autoadd", function() self:_AutoAdd() end)
    UIbtn.MakeBtn(self.btn_strength, "hero_btn_educate", function() self:_Strength() end)
end

function TabTreasureStrength:Start(hero_vid, equip_pos)
	self.hero_vid, self.equip_pos = hero_vid, equip_pos
	local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
	if not equip_def then return end
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
	local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else  
		    self.treasure_info = args[2]
		    self:UpdateUI(args[1])
		    self.ui:Show()
        end
	end
	self.treasureID = DoEvent.RequestEvent(Evt.Evt_Treasure_Info, RefreshUI, {hero_vid, equip_def.bagVid})
    --
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
end

function TabTreasureStrength:Over()
	self.ui:Hide()
    NEquipmentData.InitStrengthBtnFlag()
    if self.action then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
        self.action = nil
    end
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_master/panel_chn"):ClearChild()
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain/panel_chn"):ClearChild()
    self.panel_equip_icon:SetLocalPos(self.orignPos)
    DoEvent.RemoveEvent(Evt.Evt_Treasure_Info, self.treasureID)
end

function TabTreasureStrength:GetExpForStrengthToMaxLv()
    --计算升级到顶级所需宝物经验
    local cur_lv = self.treasure_info.current.lv
    local totalExp = tonumber(self.treasureExp[cur_lv].exp) - self.treasure_info.exp

    if cur_lv < #self.treasureExp - 1 then
        for i=cur_lv + 1, #self.treasureExp - 1 do
            totalExp = totalExp + tonumber(self.treasureExp[i].exp)
        end
    end

    return totalExp
end

function TabTreasureStrength:_AutoAdd()
    local hasBlueTreasure = false
    local select_count = 0

    local totalExp = self:GetExpForStrengthToMaxLv()
    local hadExp = 0
    for _, v in pairs(NEquipmentData.StrengthBtnFlag) do
        if v.select then
            hadExp = hadExp + self.materials_list[v.index+1].transExp
        end
    end

    if hadExp >= totalExp then
        MessageInfo.ShowMsgError("equip_select_treasure_beyound_max_lv")
        return
    end

    local function Callback()
        local cur_lv = self.treasure_info.current.lv
        if not self.treasureExp[cur_lv] then
            MessageInfo.ShowMsgError("equip_refine_top_lv")
        else           
            self.materials_list = EquipmentMgr.materials_list
            if #self.materials_list == 0 then
                MessageInfo.ShowMsgError("equip_none_treasure_devour")
            else
                local tmp = {}
                for _, v in pairs(NEquipmentData.StrengthBtnFlag) do
                    if v.select then
                        tmp[v.index] = v.index
                    end
                end

                local tempExp = 0
                for _, v in pairs(NEquipmentData.StrengthBtnFlag) do
                    if not v.select then
                        for k1, v1 in pairs(self.materials_list) do
                            if not tmp[k1-1] then
                                if 0 ~= v1.pos and v1.current.quality > 3 then
                                    hasBlueTreasure = true
                                else
                                    if tempExp >= totalExp then
                                        break
                                    end
                                    tempExp = tempExp + v1.transExp

                                    tmp[k1-1] = k1-1
                                    v.select = true
                                    v.index = k1-1
                                        
                                    select_count = select_count + 1
                                    break
                                end
                            end
                        end
                    else
                        select_count = select_count + 1

                        local material_def = self.materials_list[v.index+1]
                        tempExp = tempExp + material_def.transExp
                    end
                end
                if select_count < 4 and hasBlueTreasure then
                    MessageInfo.ShowMsgError("equip_add_high_quailty_treasure_manual")
                end
                self:UpdateSelectExp()
                self:_UpdateAttr()
                --
                GuideMgr.CheckShow()
            end
        end
    end
    local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
    EquipmentMgr.GetTreasureUpMaterials(equip_def.bagVid, 0, Callback)
end

function TabTreasureStrength:_Strength()
    local select_num = 0
    local list = {}
    local t_itemId = {}
    for _, v in pairs(NEquipmentData.StrengthBtnFlag) do
        if v.select then
            select_num = select_num + 1
            table.insert(list, self.materials_list[v.index+1].bagVid)
            table.insert(t_itemId, self.materials_list[v.index+1].itemId)
        end
    end

    local function HasHighQualityTreasure()
        for _, v in pairs(NEquipmentData.StrengthBtnFlag) do            
            if v.select then
                if self.materials_list[v.index+1].pos ~= 0 and self.materials_list[v.index+1].current.quality >= 5 then
                    return true
                end
            end
        end
        return false
    end

    local cur_lv = self.treasure_info.current.lv
    if not self.treasureExp[cur_lv] then
        MessageInfo.ShowMsgError("equip_refine_top_lv")
    elseif select_num <= 0 then
        MessageInfo.ShowMsgError("equip_put_treasure_first")
    elseif self.treasure_info.current.lv >= 2 * PlayerData.player_lv then
        MessageInfo.ShowMsgError("equip_treasure_strength_lv_limit")            
    elseif self.treasure_info.current.lv >= self.treasure_info.current.lvMax then
        MessageInfo.ShowMsgError("equip_treasure_strength_lv_limit")
    else
        local cur_lv = self.treasure_info.current.lv
        local cur_exp = self.treasure_info.exp
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        local function UpLv()
            local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
            local function Callback(isMasterAchive)
                self.isMasterAchive = isMasterAchive
                for i = 1, 4 do
                    local child = self.panel_sel_icons:GetChildByName(i)
                    wolf.UnitUIMgr:GetUINode(child, "con_add"):SetIndex(0)
                end
                self:UpdateStrengthAction()
                NEquipmentData.InitStrengthBtnFlag()
                local maxHpGrowth = equip_def.current.attr.maxHpGrowth and equip_def.current.attr.maxHpGrowth or 0
                local attGrowth = equip_def.current.attr.attGrowth and equip_def.current.attr.attGrowth or 0
                local defGrowth = equip_def.current.attr.defGrowth and equip_def.current.attr.defGrowth or 0
                self.attr_growth = {
                                        ["maxHp"] = maxHpGrowth*self.add_lv,
                                        ["att"] = attGrowth*self.add_lv,
                                        ["def"] = defGrowth*self.add_lv,
                                        ["lv"] = self.add_lv
                                    }
                EquipmentMgr.eqiupView:UpdateHeroAttr(attr_growth)
                self.treasure_info = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(equip_def.bagVid)
                equip_def.current = self.treasure_info.current
                EquipmentMgr.eqiupView:UpdateEquipItems()
                self:UpdateSelectExp()
                --
                EquipmentMgr.ForbidTouch()
                local function DelayTime()
                    EquipmentMgr.ActiveTouch()
                end
                self.timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.5, true)
                AudioMgr.PlaySound(AudioMgr.UISound.Treasure_Strength)
            end
            EquipmentMgr.TreasureUpLv(self.hero_vid, equip_def.bagVid, list, t_itemId, Callback)
        end
        if HasHighQualityTreasure() then
            local str = Utils.GenerateHtmlStr({"equip_treasure_devour", "ui_content", 30}, {"hero_upgrade_quality_quality_5", "ui_orange", 30}, {"equip_is_continue", "ui_content", 30})
            PageMgr.OpenView("src.app.common.view.UIDialogBox", Common.Pack("message_box_title", str, nil, nil, UpLv))
        else
            UpLv()
        end
    end
end

function TabTreasureStrength:_UpdateAttr()
    local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
    local canStrength = EquipmentMgr.treasureInfoCtrl:CanStrength(equip_def.bagVid)
    local lbl_chain_top = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_chain_top")
    lbl_chain_top:SetVisible(not canStrength)
    lbl_chain_top:SetTextStr("equipment_chain_top_tips")
    local i = 1
    if self.treasure_info.current.attr.att then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "att", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.att))
        local next_att = self.treasure_info.current.attr.att+self.treasure_info.current.attr.attGrowth
        if self.add_lv > 1 then
            next_att = self.treasure_info.current.attr.att+self.treasure_info.current.attr.attGrowth*self.add_lv
        end
        lbl_val_a:SetTextStr(math.floor(next_att))
        lbl_val_a:SetVisible(canStrength)
        i = i + 1
    end
    if self.treasure_info.current.attr.def then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "def", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.def))
        local next_def = self.treasure_info.current.attr.def+self.treasure_info.current.attr.defGrowth
        if self.add_lv > 1 then
            next_def = self.treasure_info.current.attr.def+self.treasure_info.current.attr.defGrowth*self.add_lv
        end
        lbl_val_a:SetTextStr(math.floor(next_def))
        lbl_val_a:SetVisible(canStrength)
        i = i + 1
    end
    if self.treasure_info.current.attr.maxHp then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "maxHp", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.maxHp))
        local next_maxHp = self.treasure_info.current.attr.maxHp+self.treasure_info.current.attr.maxHpGrowth
        if self.add_lv > 1 then
            next_maxHp = self.treasure_info.current.attr.maxHp+self.treasure_info.current.attr.maxHpGrowth*self.add_lv
        end
        lbl_val_a:SetTextStr(math.floor(next_maxHp))
        lbl_val_a:SetVisible(canStrength)
    end
end

function TabTreasureStrength:_GetExp()
	local select_total_exp = 0
    local cur_lv = self.treasure_info.current.lv
    local exp_max = tonumber(self.treasureExp[cur_lv].exp)
	for _, v in ipairs(self.select_list) do
        if v.select then
            local material_def = self.materials_list[v.index+1]
            select_total_exp = select_total_exp + material_def.transExp
        end
	end
	local totalExp = self.treasure_info.exp + select_total_exp

	while totalExp >= exp_max and PlayerData.player_lv * 2 >= cur_lv do
		totalExp = totalExp - exp_max
		cur_lv = cur_lv + 1

        if cur_lv > #self.treasureExp then
            cur_lv = #self.treasureExp
            break
        end

        exp_max = tonumber(self.treasureExp[cur_lv].exp)
	end
	return select_total_exp, cur_lv-self.treasure_info.current.lv, totalExp/exp_max, tonumber(self.treasureExp[self.treasure_info.current.lv].exp)
end

function TabTreasureStrength:_UpdateLvProg()
    local cur_lv = self.treasure_info.current.lv
    local cur_exp = self.treasure_info.exp
    local add_exp, add_lv, percent, exp_max = self:_GetExp()
    self.add_lv = add_lv
    self.lbl_addLv:SetVisible(0 ~= add_lv)
    self.lbl_addLv:SetTextStr("+" .. add_lv)
	DoAction.RunAction(self.lbl_addLv, DoActionConfig.tintAction)
    local add_exp_str = add_exp == 0 and "" or "+" .. add_exp
    local str = Utils.GenerateHtmlStr({cur_exp, "new_number", 20}, {add_exp_str, "new_ts2", 20}, {"/" .. exp_max, "new_number", 20})
    self.rich_exp:SetTextStr(str)

    if 0 == add_lv then
    	self.prog_bar_b:SetPercentage(percent, true)
    else
    	self.prog_bar_b:SetPercentage(100, true)
    end
    DoAction.RunAction(self.prog_bar_b, DoActionConfig.tintAction)
    self.prog_bar:SetPercentage(cur_exp/exp_max, true)
    local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
    local canStrength = EquipmentMgr.treasureInfoCtrl:CanStrength(equip_def.bagVid)
    self.lbl_lv:SetTextStr(cur_lv)
    self.lbl_lv:SetTextTemplate(canStrength and "new_common" or "new_red")
end

function TabTreasureStrength:_ShowEquipIconMove()
    if not self.action then
        self.action = UIHelper.FloatUpAndDown(self.panel_equip_icon, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
    end
end

function TabTreasureStrength:UpdateUI(hero_vid)
	if self.hero_vid ~= hero_vid then return end
    self:UpdateCommonLv()
    --
	UIicon.SetIcon(self.equip_icon, self.treasure_info.current.type, self.treasure_info.current.pic)
    self:_ShowEquipIconMove()
	self.lbl_name:SetTextStr(self.treasure_info.current.name)
	Utils.UpdateFontColorByQuality(self.lbl_name, self.treasure_info.current.quality, "new_")
	self:UpdateSelectExp()
end
-- 强化大师及连锁等级
function TabTreasureStrength:UpdateCommonLv()
    EquipmentMgr.eqiupView:UpdateMasterView(self.panel_master, EquipmentMgr.MASTER_TYPE.TreasureStrength, self.treasure_info.strLv)
    EquipmentMgr.eqiupView:UpdateChainLv(self.panel_master, ChainMgr.chainTypes.TREASURE_UPLEVEL)
end

function TabTreasureStrength:UpdateSelectExp()
    self:UpdateSelectIcon()
	self:_UpdateAttr()
	self:_UpdateLvProg()
end

function TabTreasureStrength:UpdateSelectIcon()
    self.select_list = NEquipmentData.StrengthBtnFlag
    for k, v in pairs(NEquipmentData.StrengthBtnFlag) do
        local panel = self.panel_sel_icons:GetChildByName(tostring(k))
        local child = wolf.UnitUIMgr:GetUINode(panel, "con_add")
        if v.select then
            child:SetIndex(1)
            local icon = wolf.UnitUIMgr:GetUINode(child, "btn/clip/icon")
            local img = Utils.GetItemPhotoByData(self.materials_list[v.index+1])
            -- if img then
            --     icon:SetImageInfo(img)
            -- end
            UIicon.SetIcon(icon, self.treasure_info.current.type, img)
        else
            child:SetIndex(0)
        end
    end
end

function TabTreasureStrength:UpdateStrengthAction()
    local panel_effect = wolf.UnitUIMgr:GetUINode(self.ui, "panel_effect")
    for k, v in pairs(NEquipmentData.StrengthBtnFlag) do
        local panel = self.panel_sel_icons:GetChildByName(tostring(k))
        if v.select then
            local img = Utils.GetItemPhotoByData(self.materials_list[v.index+1])
            local sel_temp = wolf.UnitUIMgr:CreateUITemplate("panel_treasure_strength")
            -- wolf.UnitUIMgr:GetUINode(sel_temp, "icon_treasure"):SetImageInfo(img)
            UIicon.SetIcon(wolf.UnitUIMgr:GetUINode(sel_temp, "icon_treasure"), self.treasure_info.current.type, img)
            self.panel_sel_icons:AddChild(sel_temp)
            sel_temp:SetLocalPos(panel:GetLocalPos())
            local function callback1()
                wolf.UnitUIMgr:GetUINode(sel_temp, "img_texiao"):Show()
            end
            local function callback2()
                UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(panel_effect, "img_1"))
            end
            local function callback3()
                for i = 2, 4 do
                    UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(panel_effect, "img_" .. i))
                end
            end
            local function callback4()
                sel_temp:Hide()
                sel_temp:UnActive()
            end
            local callfunc1 = wolf.DoCallFunc:Create(callback1)
            local delay1    = wolf.DoDelayTime:Create(0.3)
            local callfunc2 = wolf.DoCallFunc:Create(callback2)
            local delay2    = wolf.DoDelayTime:Create(0.1)
            local easeBackIn = wolf.DoEaseBackIn:Create(wolf.DoMoveTo:Create(0.7, cc.p(286, 89)))
            local delay3    = wolf.DoDelayTime:Create(0.1)
            local callfunc3 = wolf.DoCallFunc:Create(callback3)
            local delay4    = wolf.DoDelayTime:Create(0.6)
            local callfunc4 = wolf.DoCallFunc:Create(callback4)
            sel_temp:RunAction(wolf.DoSequence:Create(callfunc1, delay1, callfunc2, delay2, easeBackIn, delay3, callfunc3, delay4, callfunc4))
        end
    end
end

-- 大师等级提升
function TabTreasureStrength:ShowMasterPromote(lv)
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
        self:UpdateCommonLv()
        lbl_master_chn:LeaveParent()
        lbl_master_chn:UnActive()
        lbl_master_chn = nil
    end)
    lbl_master_chn:RunAction(wolf.DoSequence:Create(sp, callback))
end

function TabTreasureStrength:ShowChainPromote(lv)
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

function TabTreasureStrength:_DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    local lv_str = string.format(Utils.GetString("hero_avatar_lv"), self.attr_growth["lv"])
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = Utils.GenerateHtmlStr({"tech_attr_1", "new_common", 30}, {lv_str, "new_ts2", 30}),
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = false,
            attrs = {
                att = self.attr_growth["att"],
                def = self.attr_growth["def"],
                maxHp = self.attr_growth["maxHp"],
            },
            TipsType = 1,
        }
        TipsMgr.AddTips(_t_tips)
    end
end

return TabTreasureStrength