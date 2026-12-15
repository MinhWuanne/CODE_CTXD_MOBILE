local TabTreasureRefine = class("TabTreasureRefine")

function TabTreasureRefine:ctor(ui)
    self.ui = ui

    self.hero_vid      = HeroMgr.HERO_VID_NONE
    self.equip_pos     = EquipmentMgr.EQUIP_POS_NONE
    self.treasure_info = {}
    self.needItems     = {}
    self.action_b      = nil
    self.action_a      = nil

    self.consume_list = {}
    self.select_list = {}
    self.costIconList = {}

    self.treasureID = nil
    self.fp_listener = nil
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

    self.ui:Hide()

    self.panel_icons     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_icons")
    self.panel_attrs     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
    self.panel_awake     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_awake")
    self.panel_costs     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
    self.panel_master    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")
    self.panel_top_limit = wolf.UnitUIMgr:GetUINode(self.ui, "panel_top_limit")

    self.btn_awake          = wolf.UnitUIMgr:GetUINode(self.panel_costs, "btn_awake")
    self.img_huawen         = wolf.UnitUIMgr:GetUINode(self.ui, "panel_bg/img_huawen")
    self.panel_attr_name    = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_name")
    self.panel_attr_val     = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val")
    self.lbl_activate       = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_activate")
    self.lbl_lv_b           = wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_lv_b")
    self.lbl_lv_a           = wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_lv_a")
    self.equip_icons        = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons")
    self.pre_icon           = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons/pre_icon")
    self.aft_icon           = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons/aft_icon")

    self.orignPos_b = self.pre_icon:GetLocalPos()
    self.orignPos_a = self.aft_icon:GetLocalPos()
end

function TabTreasureRefine:Start(hero_vid, equip_pos)
    self.hero_vid  = hero_vid
    self.equip_pos = equip_pos
    self.equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)

    if not self.action_a then
        self.action_a = UIHelper.FloatUpAndDown(self.pre_icon, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
        self.action_b = UIHelper.FloatUpAndDown(self.aft_icon, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
    end

    local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else
            self.hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(hero_vid)
            self.needItems = EquipmentMgr.treasureInfoCtrl:GetNeedItems(self.equip_def.bagVid)
            self.treasure_info = args[2]
            self:UpdateUI(args[1])
            self.ui:Show()
            --
            local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
            if equipDef and equipDef.bagVid and self.hero_def.army_id ~= 0 then
                Utils.Delay(function ()
                    RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.BaoWuJueXingBtn,{heroVid = hero_vid,bagId = equipDef.bagVid},self.btn_awake)
                end,0.1)
            end
        end
    end
    self.treasureID = DoEvent.RequestEvent(Evt.Evt_Treasure_Info, RefreshUI, {hero_vid, self.equip_def.bagVid})

    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
end

function TabTreasureRefine:Over()
    self.select_list = {}
    self.ui:Hide()
    if self.action_a then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action_a)
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action_b)
        self.action_a = nil
        self.action_b = nil
    end
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_master/panel_chn"):ClearChild()
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain/panel_chn"):ClearChild()
    self.pre_icon:SetLocalPos(self.orignPos_b)
    self.aft_icon:SetLocalPos(self.orignPos_a)
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Treasure_Info, self.treasureID)
end

function TabTreasureRefine:UpdateUI(hero_vid)
    if self.hero_vid ~= hero_vid then return end

    self:_UpdateIcons()
    -- self:_UpdateNeedItems()
    EquipmentMgr.eqiupView:UpdateMasterView(self.panel_master, EquipmentMgr.MASTER_TYPE.TreasureAwake, self.treasure_info.strAwakeLv)
    EquipmentMgr.eqiupView:UpdateChainLv(self.panel_master, ChainMgr.chainTypes.TREASURE_STAR)
    --
    local isTop = self.treasure_info.current.star >= EquipmentMgr.TREASURE_MAX_REFINE_LV
    -- self.panel_top_limit:SetVisible(isTop)
    -- self.panel_costs:SetVisible(not isTop)
    -- self.img_huawen:SetVisible(not isTop)
    --
    if not VersionMgr.IsEnable(VersionMgr.FuncEnum.BWDZ) then
        -- 觉醒未开放
        self.panel_attrs:Show()
        self.panel_costs:Show()
        self.img_huawen:Show()
        self.panel_awake:Hide()
        self.panel_top_limit:Hide()
        UIbtn.MakeBtn(self.btn_awake, "equip_refine", function()
            self:_Refine()
        end)
        --
        self:_UpdateAttr()
        self:_UpdateRandomAttr()
        if self.treasure_info.quality < 7 then
            self.panel_top_limit:SetVisible(isTop)
            self.panel_costs:SetVisible(not isTop)
            self.img_huawen:SetVisible(not isTop)
            wolf.UnitUIMgr:GetUINode(self.panel_top_limit, "lbl_top_qual"):SetTextStr("treasure_refine_top_lv")
            if not isTop then
                self:_UpdateNeedItems()
            end
        else
            self:_UpdateNeedItems()
        end
    else
        if false == self.treasure_info.canAwaken and false == self.treasure_info.canForge then
            -- 未达到觉醒等级
            self.panel_attrs:Show()
            self.panel_costs:Show()
            self.img_huawen:Show()
            self.panel_awake:Hide()
            self.panel_top_limit:Hide()
            UIbtn.MakeBtn(self.btn_awake, "equip_refine", function()
                self:_Refine()
            end)
            --
            self:_UpdateAttr()
            self:_UpdateRandomAttr()
            if self.treasure_info.quality < 7 then
                self.panel_top_limit:SetVisible(isTop)
                self.panel_costs:SetVisible(not isTop)
                self.img_huawen:SetVisible(not isTop)
                wolf.UnitUIMgr:GetUINode(self.panel_top_limit, "lbl_top_qual"):SetTextStr("treasure_refine_top_lv")
                if not isTop then
                    self:_UpdateNeedItems()
                end
            else
                self:_UpdateNeedItems()
            end
        elseif self.treasure_info.canAwaken then
            -- 可觉醒
            self.panel_awake:Show()
            self.panel_costs:Show()
            self.img_huawen:Show()
            self.panel_attrs:Hide()
            self.panel_top_limit:Hide()
            UIbtn.MakeBtn(self.btn_awake, "equip_awake", function()
                self:_Awake()
            end)
            --
            local lbl_eff = wolf.UnitUIMgr:GetUINode(self.panel_awake, "lbl_eff")
            lbl_eff:SetTextStr(string.format(Utils.GetString("treasure_casting_info_6"), self.treasure_info.awakenSkillIntro))
            self:_UpdateNeedItems()
        elseif self.treasure_info.canForge then
            -- 锻造开放
            self.panel_top_limit:Show()
            self.panel_attrs:Show()
            self.panel_awake:Hide()
            self.panel_costs:Hide()
            self.img_huawen:Hide()
            wolf.UnitUIMgr:GetUINode(self.panel_top_limit, "lbl_top_qual"):SetTextStr("treasure_casting_info_9")
        end
    end
end

function TabTreasureRefine:_Refine()
    local bRet = EquipmentMgr.treasureInfoCtrl:IsTreasureRefine(self.equip_def.bagVid)
    if self.treasure_info.current.star >= EquipmentMgr.TREASURE_MAX_REFINE_LV then
        MessageInfo.ShowMsgError("treasure_refine_max_lv")
    elseif bRet and #self.select_list >= self.treasure_info.starNeedNum then
        TipsMgr.SetTipsShowStatus(false)
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        local function Callback(pre, after)
            AudioMgr.PlaySound(AudioMgr.UISound.Equip_Merge)
            --
            self.needItems = EquipmentMgr.treasureInfoCtrl:GetNeedItems(self.equip_def.bagVid)
            --
            self.consume_list = {}
            self.select_list = {}
            self:UpdateUI(self.hero_vid)
            self.treasure_info = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(self.equip_def.bagVid)
            self.equip_def.current = self.treasure_info.current
            EquipmentMgr.eqiupView:UpdateEquipItems()
            local open = ""
            for _, v  in ipairs(self.treasure_info.randomAttr) do
                if self.treasure_info.current.star == v.star then
                    open = v.effect
                end
            end
            EquipmentMgr.equipTopCtrl:ShowSuccessView(EquipmentMgr.SUCCESS_TYPE.TreasureUpStar, pre, after, open)
        end
        EquipmentMgr.TreasureUpRefine(self.hero_vid, self.equip_def.bagVid, self.select_list, Callback)
    elseif #self.select_list >= self.treasure_info.starNeedNum then
        local cost_1 = self.needItems[1]
        local cost_2 = self.needItems[2]
        if cost_1 and cost_1.hasNum < cost_1.num then
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.TreasureRefineMaterialData(cost_1)))
        elseif cost_2 and cost_2.hasNum < cost_2.num then
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.TreasureRefineMaterialData(cost_2)))
        end
    else
        MessageInfo.ShowMsgError("equip_treasure_select_consume")
    end 
end

function TabTreasureRefine:_Awake()
    local bRet = EquipmentMgr.treasureInfoCtrl:IsTreasureAwaken(self.equip_def.bagVid)
    if false == self.treasure_info.canAwaken and true == self.treasure_info.canForge then
        MessageInfo.ShowMsgError("treasure_casting_info_8")
    elseif bRet and #self.select_list >= self.treasure_info.starNeedNum then
        TipsMgr.SetTipsShowStatus(false)
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        local function Callback(pre, after)
            AudioMgr.PlaySound(AudioMgr.UISound.Equip_Merge)
            --
            self.needItems = EquipmentMgr.treasureInfoCtrl:GetNeedItems(self.equip_def.bagVid)
            self:UpdateUI(self.hero_vid)
            self.treasure_info = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(self.equip_def.bagVid)
            self.equip_def.current = self.treasure_info.current
            self.equip_def.forgeLevel = self.treasure_info.forgeLevel
            EquipmentMgr.eqiupView:UpdateEquipItems()
            EquipmentMgr.eqiupView:_SetTab(EquipmentMgr.T_TAB_INDEX.Casting)
            EquipmentMgr.equipTopCtrl:ShowSuccessView(EquipmentMgr.SUCCESS_TYPE.TreasureAwake, pre, after, self.treasure_info.current.skill.intro)
            --
            self.consume_list = {}
            self.select_list = {}
        end
        EquipmentMgr.TreasureAwaken(self.hero_vid, self.equip_def.bagVid, self.select_list, Callback)
    elseif #self.select_list >= self.treasure_info.forgeNeedNum then
        local cost_1 = self.needItems[1]
        local cost_2 = self.needItems[2]
        if cost_1 and cost_1.hasNum < cost_1.num then
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.TreasureRefineMaterialData(cost_1)))
        elseif cost_2 and cost_2.hasNum < cost_2.num then
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.TreasureRefineMaterialData(cost_2)))
        end
    else
        MessageInfo.ShowMsgError("equip_treasure_select_consume")
    end 
end

function TabTreasureRefine:_UpdateIcons()
    UIicon.SetIcon(self.pre_icon, self.treasure_info.current.type, self.treasure_info.current.pic)
    if not VersionMgr.IsEnable(VersionMgr.FuncEnum.BWDZ) then
       UIicon.SetIcon(self.aft_icon, self.treasure_info.current.type, self.treasure_info.current.pic)
    else
       UIicon.SetIcon(self.aft_icon, self.treasure_info.current.type, self.treasure_info.awakenItemIcon)
    end

    self.lbl_lv_b:SetTextStr(string.format(Utils.GetString("equip_refine_lv"), self.treasure_info.current.star))
    self.lbl_lv_a:SetTextStr(string.format(Utils.GetString("equip_refine_lv"), self.treasure_info.next.star))
end

function TabTreasureRefine:_UpdateAttr()
    local i = 1
    if self.treasure_info.current.attr.att then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "att", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.att))
        lbl_val_a:SetTextStr(math.floor(self.treasure_info.next.attr.att))
        i = i + 1
    end
    if self.treasure_info.current.attr.def then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "def", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.def))
        lbl_val_a:SetTextStr(math.floor(self.treasure_info.next.attr.def))
        i = i + 1
    end
    if self.treasure_info.current.attr.maxHp then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "maxHp", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.maxHp))
        lbl_val_a:SetTextStr(math.floor(self.treasure_info.next.attr.maxHp))
    end
end

function TabTreasureRefine:_UpdateRandomAttr()
    if #self.treasure_info.randomAttr == 0 then
        self.lbl_activate:SetTextStr("equip_random_attr_limit")
    else
        local cur_lv = self.treasure_info.current.star
        local max_lv = 1
        local next_lv = nil
        local idx = nil
        for i = #self.treasure_info.randomAttr, 1, -1 do
            local data = self.treasure_info.randomAttr[i]
            if data.star <= cur_lv and i == #self.treasure_info.randomAttr then
                self.lbl_activate:SetTextStr("equip_random_attr_all_open")
                break
            elseif data.star > cur_lv then
                next_lv = data.star
                idx = i
            end
        end
        if idx then
            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(self.treasure_info.randomAttr[idx].effect)
            local str = string.format(Utils.GetString("equip_refine_activation"), next_lv)
            self.lbl_activate:SetTextStr(str .. attribute_def:GetNameString() .. attribute_def:GetValueString())
        end
    end
end

function TabTreasureRefine:_UpdateNeedItems()
    local cnt = 0
    -- if self.treasure_info.current.star < EquipmentMgr.TREASURE_MAX_REFINE_LV then
    if false == self.treasure_info.canAwaken and false == self.treasure_info.canForge then
        cnt = self.treasure_info.starNeedNum
    elseif self.treasure_info.canAwaken then
        cnt = self.treasure_info.forgeNeedNum
    end
    if cnt > 0 then
        self.img_huawen:SetImageInfo("yangcheng_huawen_shengpin")
    else
        self.img_huawen:SetImageInfo("yangcheng_huawen_hecheng")
    end
    local cost_icon = wolf.UnitUIMgr:GetUINode(self.panel_costs, "costs/cost_1")
    UIicon.SetItem(cost_icon, UIicon.SoliderEquipMergeData(self.needItems[1]))
    --
    local panel_cost = wolf.UnitUIMgr:GetUINode(self.panel_costs, "costs")
    local width = panel_cost:GetSize().x
    local size = cost_icon:GetSize().x
    local disX = 13
    local orignX = (width-(cnt+1)*size-cnt*disX)/2+2
    for i = 1, cnt+1 do
        local cost_icon = wolf.UnitUIMgr:GetUINode(self.panel_costs, "costs/cost_"..i)
        cost_icon:SetLocalPos(cc.p(orignX+(i-1)*(disX+size), 49))
    end
    --
    self:UpdateSelectItem(cnt)
end

function TabTreasureRefine:UpdateSelectItem(cnt)
    local function SelectConsumeTreasure()
        EquipmentMgr.GetTreasureRefineMaterials(self.equip_def.bagVid, function(list)
            self.consume_list = list
            PageMgr.OpenView("src.app.equipment.view.TreasureRefineConsume", Common.Pack(list, cnt, self.select_list, function(select_list)
                self.select_list = select_list
                self:UpdateSelectItem(cnt)
            end))
        end)
    end
    for i = 1, 3 do
        local icon_cost = wolf.UnitUIMgr:GetUINode(self.panel_costs, "costs/cost_"..(i+1))
        icon_cost:SetVisible(i<=cnt)
        if not self.costIconList[i] then
            local cost_obj = require("src.app.equipment.view.CommonItemWithPlus").new(icon_cost)
            table.insert(self.costIconList, cost_obj)
        end
        local cost_info = self:GetConsumeInfo(self.select_list[i])
        self.costIconList[i]:Start(UIicon.TreasureUpstarMaterialData(cost_info), not self.select_list[i], function()
            EquipmentMgr.GetTreasureRefineMaterials(self.equip_def.bagVid, SelectConsumeTreasure)
        end)
    end
end

function TabTreasureRefine:GetConsumeInfo(bagVid)
    for _, info in ipairs(self.consume_list) do
        if info.bagVid == bagVid then
            return info
        end
    end
    return {}
end

-- 大师等级提升
function TabTreasureRefine:ShowMasterPromote(lv)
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

function TabTreasureRefine:ShowChainPromote(lv)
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

function TabTreasureRefine:_DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = "",
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = true,
            attrs = {
                att = -1,
                def = -1,
                maxHp = -1,
            },
            TipsType = 1,
        }
        TipsMgr.AddTips(_t_tips)
    end
end

return TabTreasureRefine