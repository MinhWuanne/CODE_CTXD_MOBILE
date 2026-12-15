local TabEquipStrength = class("TabEquipStrength")

function TabEquipStrength:ctor(ui)
    self.ui = ui
    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.equip_pos = EquipmentMgr.EQUIP_POS_NONE

    self.timer = nil
    self.equipment_strength_info = nil
    self.funid_copper_listener = nil
    self.fp_listener = nil
    self.attr_val = {}
    self.action = nil
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    self.attr_growth = {}

    self.strengthID = nil
    self.isMasterAchive = false

    self.ui:Hide()

    self.panel_icon      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_icon")
    self.panel_attrs     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
    self.panel_master    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")
    self.panel_effect    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_effect")
    
    self.btn_one         = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/btn_one")
    self.btn_five        = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/btn_five")
    self.lbl_cost_one    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/lbl_cost_one")
    self.lbl_cost_five   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/lbl_cost_five")

    self.equip_name      = wolf.UnitUIMgr:GetUINode(self.panel_icon, "lbl_name")
    self.panel_equip_icon= wolf.UnitUIMgr:GetUINode(self.panel_icon, "panel_icon")
    self.equip_icon      = wolf.UnitUIMgr:GetUINode(self.panel_icon, "panel_icon/equip_icon")

    self.orignPos =  self.panel_equip_icon:GetLocalPos()

    UIbtn.MakeBtn(self.btn_one, "hero_educate", function()
        self:_ClickStrength("one")
    end)
end

function TabEquipStrength:Start(hero_vid, equip_pos)
    self.hero_vid = hero_vid
    self.equip_pos = equip_pos

    self:_ShowEquipIconMove()

    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else
            self.equipment_strength_info = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Strength)
            UIbtn.MakeBtn(self.btn_five, string.format(Utils.GetString("equip_strength_times"), self.equipment_strength_info.nextUpLvNum), function()
                self:_ClickStrength("more")
                TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueEquipStrong)
                --
                GuideMgr.CheckShow()
            end)
            self:UpdateUI(args[1], args[2])
            self.ui:Show()
        end
    end
    self.strengthID = DoEvent.RequestEvent(Evt.Evt_Equip_Strength_Info, RefreshUI, {hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Strength})

    if not self.funid_copper_listener then
        self.funid_copper_listener = ValueModify.AddEventListen(ValueModify.type.gold, function()
            self:UpdateUpgradeCostLabel()
        end)
    end
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
end

function TabEquipStrength:Over()
    if self.funid_copper_listener then
        ValueModify.RemoveEventListen(ValueModify.type.gold, self.funid_copper_listener)
        self.funid_copper_listener = nil
    end
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    UIbtn.ActiveBtn(self.btn_one)
    UIbtn.ActiveBtn(self.btn_five)
    self.ui:Hide()
    TipsMgr.RemoveAllActions()
    if self.action then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
        self.action = nil
    end
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_master/panel_chn"):ClearChild()
    self.panel_equip_icon:SetLocalPos(self.orignPos)
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Equip_Strength_Info, self.strengthID)
end

function TabEquipStrength:_ShowEquipIconMove()
    if not self.action then
        self.action = UIHelper.FloatUpAndDown(self.panel_equip_icon, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
    end
end

function TabEquipStrength:_ResetImgStrengthAction()
    self.panel_effect:Show()
    local img_action = wolf.UnitUIMgr:GetUINode(self.panel_effect, "img_3")    
    local action = img_action:GetImage():GetAction()
    local function OnOver()
        self.panel_effect:Hide()
    end
    action:AddEventLua(Evt.Evt_Core_Action_Over, OnOver)
end

-- 强化成功回调
function TabEquipStrength:_StrengthCallback(attr_growth, isMasterAchive)
    local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
    self.equipment_strength_info = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(self.hero_vid, self.equip_pos, EquipmentMgr.E_TAB_INDEX.Strength)
    EquipmentMgr.eqiupView:UpdateHeroAttr(attr_growth)
    UIbtn.MakeBtn(self.btn_five, string.format(Utils.GetString("equip_strength_times"), self.equipment_strength_info.nextUpLvNum))
    equip_def.current = self.equipment_strength_info.current
    EquipmentMgr.eqiupView:UpdateEquipItems()
    self.isMasterAchive = isMasterAchive    
    self:UpdateAttr()
    for i = 1, 3 do
        local img_db = wolf.UnitUIMgr:GetUINode(self.panel_effect, "img_" .. i)
        UIHelper.RunImageDB(img_db)
    end
end

function TabEquipStrength:_ClickStrength(times)
    EquipmentMgr.ForbidTouch()
    UIbtn.ForbidBtn(self.btn_one)
    UIbtn.ForbidBtn(self.btn_five)
    local function DelayTime()
        EquipmentMgr.ActiveTouch()
        UIbtn.ActiveBtn(self.btn_one)
        UIbtn.ActiveBtn(self.btn_five)
        self.timer = nil
    end
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.5, true)
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    if "one" == times then
        self:_Strength()
    else
        self:_StrengthFive()
    end
end

function TabEquipStrength:_Strength()
    if self.equipment_strength_info.costs[1].num > ValueModify.GetValue(ValueModify.type.gold) then
        MessageInfo.ShowMsgError("equip_strength_coin_shortage")
    elseif self.equipment_strength_info.current.lv >= self.equipment_strength_info.current.lvMax then
        MessageInfo.ShowMsgError("equip_strength_full_Lv")
    else
        AudioMgr.PlaySound(AudioMgr.UISound.Equipment_Strength)
        EquipmentMgr.EquipmentUpLv(self.hero_vid, self.equip_pos, 1, function(attr_growth, isMasterAchive)
            self.attr_growth = attr_growth
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.StrengthOnce)
            self:_StrengthCallback(attr_growth, isMasterAchive)
        end)
    end
end

function TabEquipStrength:_StrengthFive()
    if self.equipment_strength_info.costs[1].num > ValueModify.GetValue(ValueModify.type.gold) then
        MessageInfo.ShowMsgError("equip_strength_coin_shortage")
    elseif self.equipment_strength_info.current.lv >= self.equipment_strength_info.current.lvMax then
        MessageInfo.ShowMsgError("equip_strength_full_Lv")
    else
        AudioMgr.PlaySound(AudioMgr.UISound.Equipment_Strength)
        -- if TipsMgr.hasAttrAction then
        --     self:UpdateAttr()
        --     TipsMgr.hasAttrAction = false
        -- end
        EquipmentMgr.EquipmentUpLv(self.hero_vid, self.equip_pos, self.equipment_strength_info.nextUpLvNum, function(attr_growth, isMasterAchive)
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.StrengthMore)
            self.attr_growth = attr_growth
            self:_StrengthCallback(attr_growth, isMasterAchive)
        end)
    end
end

function TabEquipStrength:UpdateUI(hero_vid, equip_pos)
    if self.hero_vid ~= hero_vid or self.equip_pos ~= equip_pos then return end    
    self:UpdateAttr()
    self:UpdateUpgradeCostLabel()
end

function TabEquipStrength:UpdateAttr()
    if not self.equipment_strength_info.next.attr then
        self.equipment_strength_info.next = self.equipment_strength_info.current
    end
    local master_lv = EquipmentMgr.equipStrengthCtrl:GetMasterLv(self.hero_vid, EquipmentMgr.MASTER_TYPE.EquipStrength)
    EquipmentMgr.eqiupView:UpdateMasterView(self.panel_master, EquipmentMgr.MASTER_TYPE.EquipStrength, master_lv)

    local lbl_lv = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_lv/lbl_lv")
    local lbl_lv_a = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_lv/lbl_lv_a")

    lbl_lv:SetTextStr(self.equipment_strength_info.current.lv)
    lbl_lv_a:SetTextStr(self.equipment_strength_info.next.lv)
    self.equip_name:SetTextStr(self.equipment_strength_info.current.name)
    Utils.UpdateFontColorByQuality(self.equip_name, self.equipment_strength_info.current.quality, "new_")
    UIicon.SetIcon(self.equip_icon, self.equipment_strength_info.current.type, self.equipment_strength_info.current.pic)
    
    -- base attr
    local i = 1
    if self.equipment_strength_info.current.attr.att then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "att", false)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.att))
        lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.att))
        i = i + 1
    end
    if self.equipment_strength_info.current.attr.def then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "def", true)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.def))
        lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.def))
        i = i + 1
    end
    if self.equipment_strength_info.current.attr.maxHp then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "maxHp", true)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.maxHp))
        lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.maxHp))
        i = i + 1
    end
    wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr2"):SetVisible(i >= 3)
end

function TabEquipStrength:UpdateUpgradeCostLabel()
    if not self.equipment_strength_info then return end
    local copper = ValueModify.GetValue(ValueModify.type.gold)
    local one_font = "new_common"
    local five_font = "new_common"
    if copper < self.equipment_strength_info.costs[1].num then
        one_font = "new_red"
    end
    if copper < self.equipment_strength_info.nextUpLvCost.num then
        five_font = "new_red"
    end
    self.lbl_cost_one:SetTextStr(tostring(self.equipment_strength_info.costs[1].num))
    self.lbl_cost_one:SetTextTemplate(one_font)
    self.lbl_cost_five:SetTextStr(tostring(self.equipment_strength_info.nextUpLvCost.num))
    self.lbl_cost_five:SetTextTemplate(five_font)
end

-- 大师等级提升
function TabEquipStrength:ShowMasterPromote(lv)
    local panel_chn = wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_master/panel_chn")
    local master_db  = wolf.UnitUIMgr:GetUINode(self.panel_master, "master_db")
    UIHelper.RunImageDB(master_db)

    local lbl_lv_chn = UIHelper.CreateText("+1", "new_common", 20, {w = 128, h = 32})
    panel_chn:AddChild(lbl_lv_chn)
    lbl_lv_chn:SetLocalPos(cc.p(0, 63))
    local move = wolf.DoMoveBy:Create(2.4, cc.p(0, 40))
    local fadeout = wolf.DoFadeOut:Create(2.4)
    local sp = wolf.DoSpawn:Create(move, fadeout)
    local callback = wolf.DoCallFunc:Create(function()
        lbl_lv_chn:LeaveParent()
        lbl_lv_chn:UnActive()
        lbl_lv_chn = nil
    end)
    lbl_lv_chn:RunAction(wolf.DoSequence:Create(sp, callback))
end

function TabEquipStrength:_DoFpTips()
    if not self.attr_growth.lv then return end
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    local lv_str = string.format(Utils.GetString("hero_avatar_lv"), self.attr_growth.lv)
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = Utils.GenerateHtmlStr({"tech_attr_1", "new_common", 30}, {lv_str, "new_ts2", 30}),
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = false,
            attrs = {
                att = self.attr_growth.att,
                def = self.attr_growth.def,
                maxHp = self.attr_growth.maxHp,
            },
            TipsType = 1,
        }
        TipsMgr.AddTips(_t_tips)
    end
end

return TabEquipStrength