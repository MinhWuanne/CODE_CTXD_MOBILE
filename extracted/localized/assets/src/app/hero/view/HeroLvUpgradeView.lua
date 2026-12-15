local HeroLvUpgradeView = class("HeroLvUpgradeView", require "src.app.common.view.UIDialogNew")

function HeroLvUpgradeView:ctor(ui)
    self.ui = ui

    self.exp_consume = {10, 20, 40, 80, 160, 160, 240,240, 320, 320, 480, 480, 640,640, 860} -- 经验卷轴每秒消耗数量
    
    self.consume_timer = nil
    self.idx = -1  -- 英雄索引
    self.heros_array = {}

    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.use_num = 0
    self.use_timestamp = 0
    self.current_lv = 0
    self.current_exp = 0
    self.fight_power_added = 0
    self.num_of_lv_upgraded_to_show = 0
    self.to_play_attribute_changed = false
    self.play_next_lv_upgraded_timer = nil

    self.lvID = nil

    self.panel_title        = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")
    self.panel_hero         = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero")
    self.panel_quality_exp  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_quality_exp")
    self.panel_exp_add      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_exp_add")
    self.panel_attr         = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr")
    self.panel_lv           = wolf.UnitUIMgr:GetUINode(self.ui, "panel_lv")
    self.hero_name          = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/rich_name")
    self.icon_arms          = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/icon_arms")
    self.btn_arms_tips      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/btn_arms_tips")
    self.panel_star         = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/panel_star")

    self.img_hero           = wolf.UnitUIMgr:GetUINode(self.panel_hero, "img_hero")
    self.label_exp          = wolf.UnitUIMgr:GetUINode(self.panel_lv, "lbl_exp")
    self.prog_bar           = wolf.UnitUIMgr:GetUINode(self.panel_lv, "prog_bar")
    self.label_lv           = wolf.UnitUIMgr:GetUINode(self.panel_lv, "lbl_lv")
    self.panel_name         = wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_name")
    self.panel_val          = wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_val")

    self.btn_left           = wolf.UnitUIMgr:GetUINode(self.panel_hero, "btn_left")
    self.btn_right          = wolf.UnitUIMgr:GetUINode(self.panel_hero, "btn_right")
    self.btn_onekey         = wolf.UnitUIMgr:GetUINode(self.ui, "btn_onekey")

    self.lv_experience_map = nil
    local xml = Config.GetData("experience")
    self.lv_experience_map = {}
    self.lv_experience_map[0] = 0
    for _, lv_data in pairs(xml) do
        self.lv_experience_map[tonumber(lv_data["level"])] = 
            self.lv_experience_map[tonumber(lv_data["level"]) - 1] + tonumber(lv_data["champ_exp"])
    end

    self.btn_arms_tips:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
        if not heroDef then return end
        MessageInfo.ShowMsgError("new_hero_type_" .. Utils.GetRoleType(heroDef.role))                
    end)

    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:_SwitchHero("left")
    end)

    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:_SwitchHero("right")
    end)

    UIbtn.MakeBtn(self.btn_onekey, "hero_lv_upgrade", function()
        self:UpgradeLv()
    end)
    self.btn_onekey:SetVisible(ValueModify.GetValue(ValueModify.type.player_lv)>=60)

    self.super.ctor(self, DialogType.tishi)
end

function HeroLvUpgradeView:Start(hero_vid)
    self.hero_vid = hero_vid
    self.heros_array = HeroMgr.heroCtrl:GetHerosList()
    self.idx = HeroMgr.heroCtrl:GetHeroIdxByVid(self.hero_vid)
    self:_SetBtnStatus()

    self:UpdateHeroInfo(false)

    self.super.Start(self, self.ui, "hero_upgrade_lv_title")

    local function RefreshUI(hero_vid)
        if not hero_vid then
            print("--- server error ---")
        else
            self.upgrade_lv_data = HeroMgr.heroLvCtrl:GetHeroLvData()
            self:UpdateUI(hero_vid)
            --
            Utils.Delay(function () GuideMgr.CheckShow() end, 0.5)
        end
    end
    self.lvID = DoEvent.RequestEvent(Evt.Evt_Heros_Lv_Info, RefreshUI, hero_vid)
end

function HeroLvUpgradeView:Over()
    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.super.Over(self)
    DoEvent.RemoveEvent(Evt.Evt_Heros_Lv_Info, self.lvID)
    self.ui = nil
end

function HeroLvUpgradeView:_SwitchHero(dir)
    if "left" == dir then
        self.idx = self.idx - 1
    else
        self.idx = self.idx + 1
    end
    self:_SetBtnStatus()
    if 0 < self.idx and #self.heros_array >= self.idx then
        local hero_def = self.heros_array[self.idx]
        self.hero_vid = hero_def.hero_vid
        self:UpdateUI(self.hero_vid)
        HeroMgr.heroView:SwitchHero(self.idx-1)
    end
end

function HeroLvUpgradeView:_SetBtnStatus()
    if self.idx <= 1 then
        self.btn_left:SetUIState(false)
        self.btn_right:SetUIState(true)
    elseif self.idx >= #self.heros_array then
        self.btn_left:SetUIState(true)
        self.btn_right:SetUIState(false)
    else
        self.btn_left:SetUIState(true)
        self.btn_right:SetUIState(true)
    end
end

function HeroLvUpgradeView:UpdateUI(hero_vid)
    if self.ui and self.ui:IsVisible() then
        self:UpdateHeroInfo(false)
        self:UpdateUpLvInfo()
    end
end

function HeroLvUpgradeView:UpdateHeroInfo(hasAction)
    if not self.ui or not self.ui:IsVisible() then return end
    local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    if not hero_def then return end
    Utils.SetHeroFrameAction(self.img_hero, hero_def.pic)
    Utils.ShowStar(self.panel_star, hero_def.star, false)
    local hero_name = hero_def.quality_lv-1 == 0 and hero_def.name or hero_def.name .. "+" .. hero_def.quality_lv-1
    local lv_str = "   " .. Utils.GetString("san_slg_common_lv") .. " "    
    local html_str = Utils.GenerateHtmlStr({hero_name, "new_" .. Utils.GetColorByAptitude(hero_def.aptitude), 24}, 
                                           {"", "new_common", 24}, 
                                           {lv_str .. hero_def.lv, "new_" .. Utils.GetColorByAptitude(hero_def.aptitude), 24, 2})
    self.hero_name:SetTextStr(html_str)
    --
    self.icon_arms:SetImageInfo(Utils.GetHeroArms(hero_def.role, "icon_bingzhong_"))

    self:UpdateHeroAttr(hasAction)
end

function  HeroLvUpgradeView:UpdateHeroAttr(hasAction)
    local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    if not hero_def then return end
    local attr = {"att", "def", "maxHp"}
    for i = 0, self.panel_name:GetChildNum()-1 do
        local child = self.panel_name:GetChildByName("panel_" .. attr[i+1])
        Utils.CreateHeroAttrNode(child, attr[i+1])
    end
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_att"):SetTextStr(hero_def.att)
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_def"):SetTextStr(hero_def.def)
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_hp"):SetTextStr(hero_def.hp_max)
end

function HeroLvUpgradeView:UpdateUpLvInfo()
    self:UpdateExpbarInfo()
    self:UpdateExpConsume()
    self:SetUseColumnExpVal()
end

function HeroLvUpgradeView:UpdateExpbarInfo()
    if not self.ui or not self.ui:IsVisible() then return end
    local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    if nil == hero_def then return end

    self.label_exp:SetTextStr(hero_def.exp .. "/" .. hero_def.exp_max)
    self.prog_bar:SetPercentage(hero_def.exp/hero_def.exp_max, true)
    self.label_lv:SetTextStr(hero_def.lv)
end

function HeroLvUpgradeView:UpdateExpConsume()
    if self.ui and self.ui:IsVisible() then 

        for index = self.panel_quality_exp:GetChildNum(), 1, -1 do
            local item = self.panel_quality_exp:GetChildByName(index)
            local material_def = self.upgrade_lv_data.materials[index]
            if nil == material_def then return end

            local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
            if nil == hero_def then return end

            local btn_top = UIicon.GetNodeUserInBtnTop(item, true)
            local plusNode = wolf.UnitUIMgr:CreateUITemplate("panel_btn_plus")
            btn_top:AddChild(plusNode)
            
            local function StartUse()
                self:StartUseMaterial(material_def, hero_def, item)
                TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueHeroUpGrade)
            end
            local function AddPressListener()
                self:AddTouchEventListen(item, material_def, StartUse, "press")
            end
            self:AddTouchEventListen(item, material_def, AddPressListener, "click")
            AddPressListener()
        end
    end
end

function HeroLvUpgradeView:GetExpConsumeBtn()
    local item = self.panel_quality_exp:GetChildByName(tostring(1))
    return wolf.UnitUIMgr:GetUINode(item, "item/common_item/btn")
end

function HeroLvUpgradeView:GetCloseBtn()
    return self._close_btn
end

function HeroLvUpgradeView:AddTouchEventListen(item, material_def, callback, event_type)
    local data = material_def.material
    data.hasNum = material_def.has_num
    UIicon.GetNodeUserInBtnTop(item, false):SetVisible(data.hasNum <= 0)
    if "click" == event_type then
        UIicon.SetItem(item, UIicon.SoliderExpColumnData(data), callback, 1, 1, 1)
    elseif "hold" == event_type then
        UIicon.SetItem(item, UIicon.SoliderExpColumnData(data), 1, callback, 1, 1)
    elseif "press" == event_type then
        UIicon.SetItem(item, UIicon.SoliderExpColumnData(data), 1, 1, callback, 1)
    elseif "release" == event_type then
        UIicon.SetItem(item, UIicon.SoliderExpColumnData(data), 1, 1, 1, callback)
    end
end

-- 设置经验卷轴值
function HeroLvUpgradeView:SetUseColumnExpVal()
    for i = 1, 4 do
        local rich = wolf.UnitUIMgr:GetUINode(self.panel_exp_add, "rich_" .. i)
        local material_def = self.upgrade_lv_data.materials[i]
        if nil == material_def then return end
        local add_val = material_def.exp_reward.add_value
        local color = "new_" .. Utils.GetQuality(material_def.material.quality)
        local html_str = Utils.GenerateHtmlStr({"san_slg_attribute_heroExp", "new_common", 20}, {"+"..add_val, color, 20})
        rich:SetTextStr(html_str)
    end
end

function HeroLvUpgradeView:RefreshMaterialItem(item, material_def)
    local data = material_def.material
    data.hasNum = material_def.has_num
    UIicon.GetNodeUserInBtnTop(item, false):SetVisible(data.hasNum <= 0)
    UIicon.RefreshItem(item, UIicon.SoliderExpColumnData(data))
end

function HeroLvUpgradeView:StartUseMaterial(material_def, hero_def, item)
    if material_def.has_num <= 0 then
        self:AddTouchEventListen(item, material_def, nil, "press")
        if material_def.need_lv > ValueModify.GetValue(ValueModify.type.player_lv) then
            MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("hero_upgrade_lv_material_need_lv_not_meet"), material_def.material.name, material_def.need_lv))
        else
            local function OnMaterialBought(_, _, _, num)
                material_def.has_num = material_def.has_num + num
                print("------------------StartUseMaterial-------------------")
                print(material_def.has_num)
                print("------------------StartUseMaterial-------------------")
                self:RefreshMaterialItem(item, material_def)
            end
            PageMgr.OpenView("src.app.common.view.UIItemBuyView", Common.Pack(material_def.material, 1, material_def.price, OnMaterialBought))
        end
    else
        self.use_num = 0
        self.use_timestamp = os.time()
        local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
        if nil == hero_def then return end
        self.current_lv = hero_def.lv
        self.current_exp = hero_def.exp + self:CalcExpMax(hero_def.lv - 1, hero_def.aptitude)
    
        if false == self.to_play_attribute_changed then
            self.fight_power_added = 0
            self.att_added = 0
            self.def_added = 0
            self.hp_added = 0
    
            self.to_play_attribute_changed = true
        end
    
        local function DoUse(run_timer)
            if run_timer then  
                if not self.consume_timer then
                    self.consume_timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
                        self:DoUseMaterial(material_def, hero_def, item)
                    end, 0.005, false)
                    self:DoUseMaterial(material_def, hero_def, item)
                end
            else
                self:DoUseMaterial(material_def, hero_def, item)
            end
        end
        local function EndUse()
            self:EndUseMaterial(material_def, hero_def, item)
            self.use_num = 0
            self.current_lv = 0
            self.current_exp = 0
            --
            Utils.Delay(function () GuideMgr.CheckShow() end, 0.1)
        end
        DoUse(false)
        self:AddTouchEventListen(item, material_def, function() DoUse(true) end, "hold")
        self:AddTouchEventListen(item, material_def, EndUse, "release")
    end
end

function HeroLvUpgradeView:DoUseMaterial(material_def, hero_def, item)
    if material_def.has_num > 0 then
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

        if material_def.has_num < use_num then use_num = material_def.has_num end
        local top_exp = self:CalcExpMax(ValueModify.GetValue(ValueModify.type.player_lv) - 1, hero_def.aptitude)

        if self.current_lv >= ValueModify.GetValue(ValueModify.type.player_lv) then
            MessageInfo.ShowMsgError("hero_upgrade_lv_exp_to_top")
            self:EndUseMaterial(material_def, hero_def, item)
            return
        end

        if self.current_exp + use_num * material_def.exp_reward.add_value > top_exp then
            use_num = math.ceil((top_exp - self.current_exp) / material_def.exp_reward.add_value)
            if use_num <= 0 then use_num = 1 end
        end
        
        self.current_exp = self.current_exp + use_num * material_def.exp_reward.add_value    

        self.use_num = self.use_num + use_num

        while
            self.current_exp >= self:CalcExpMax(self.current_lv, hero_def.aptitude)
              and self.current_lv + 1 <= ValueModify.GetValue(ValueModify.type.player_lv)
        do
            self.current_exp = self:CalcExpMax(self.current_lv, hero_def.aptitude)
            self.current_lv = self.current_lv + 1
            self:PlayLvUpgraded()
        end

        hero_def.lv = self.current_lv
        hero_def.exp = self.current_exp - self:CalcExpMax(hero_def.lv - 1, hero_def.aptitude)
        hero_def.exp_max = self:CalcExpMax(hero_def.lv, hero_def.aptitude) - self:CalcExpMax(hero_def.lv - 1, hero_def.aptitude)

        self:UpdateExpbarInfo()

        material_def.has_num = material_def.has_num - use_num
        self:RefreshMaterialItem(item, material_def)

    else
        self:EndUseMaterial(material_def, hero_def, item)
    end  
end

function HeroLvUpgradeView:EndUseMaterial(material_def, hero_def, item)
    self:AddTouchEventListen(item, material_def, nil, "press")
    self:AddTouchEventListen(item, material_def, nil, "hold")
    self:AddTouchEventListen(item, material_def, nil, "release")
    if self.consume_timer then
        self.consume_timer:TimerOver()
        self.consume_timer = nil
    end
    if self.use_num > 0 then
        HeroMgr.UpgradeHeroLv(self.hero_vid, material_def.material.itemId, self.use_num, function(hero_vid, item_id, num, attributes_added) 
            self:OnUseMaterialFinished(hero_vid, item_id, num, attributes_added) 
        end)
    end

    -- self.use_num = 0
    -- self.current_lv = 0
    -- self.current_exp = 0
end

function HeroLvUpgradeView:DoPlayLvUpgraded()
    if self.num_of_lv_upgraded_to_show <= 0 then return end

    self.play_next_lv_upgraded_timer = wolf.TimerMgr:GetInstance():CreateTimer(function() self:OnPlayLvUpgradedEnd() end, 0.5)
end

function HeroLvUpgradeView:OnUseMaterialFinished(hero_vid, item_id, num, attributes_added)
    self:FinishPlayAttributesChanged()

    self.fight_power_added = self.fight_power_added + (attributes_added.fight_power or 0)
    self.att_added = self.att_added + (attributes_added.att or 0)
    self.def_added = self.def_added + (attributes_added.def or 0)
    self.hp_added = self.hp_added + (attributes_added.hp or 0)
end

function HeroLvUpgradeView:FinishPlayAttributesChanged( ... )
    self:UpdateHeroInfo(false)
    self:UpdateUpLvInfo()
end

function HeroLvUpgradeView:OnPlayLvUpgradedEnd( ... )
    wolf.TimerMgr:GetInstance():RemoveTimer(self.play_next_lv_upgraded_timer)
    self.play_next_lv_upgraded_timer = nil

    self.num_of_lv_upgraded_to_show = self.num_of_lv_upgraded_to_show - 1

    if self.num_of_lv_upgraded_to_show > 0 then
        self:DoPlayLvUpgraded()
    end
end

function HeroLvUpgradeView:PlayLvUpgraded()
    self.num_of_lv_upgraded_to_show = self.num_of_lv_upgraded_to_show + 1

    if 1 == self.num_of_lv_upgraded_to_show then
        AudioMgr.PlaySound(AudioMgr.UISound.Upgrade)
        UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/img_eff_shine"))
        UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/img_eff_di"))

        self:DoPlayLvUpgraded()
        self:UpdateHeroInfo(true)
    end
end

function HeroLvUpgradeView:CalcExpMax(lv, aptitude)
    if nil == self.lv_experience_map[lv] then return 0 end
    return math.round(self.lv_experience_map[lv] * (0.8 + (aptitude-3) * 0.2))
end


function HeroLvUpgradeView:UpgradeLv()
    local totalExp = 0
    for _, material_def in ipairs(self.upgrade_lv_data.materials) do
        totalExp = totalExp + material_def.has_num*material_def.exp_reward.add_value
    end
    local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    if hero_def.exp + totalExp >= hero_def.exp_max then
        local needExp = hero_def.exp_max - hero_def.exp
        for _, material_def in ipairs(self.upgrade_lv_data.materials) do
            if needExp - material_def.has_num*material_def.exp_reward.add_value > 0 then
                needExp = needExp - material_def.has_num*material_def.exp_reward.add_value
                if material_def.has_num > 0 then
                    HeroMgr.UpgradeHeroLv(self.hero_vid, material_def.material.itemId, material_def.has_num, function()
                        material_def.has_num = 0
                    end)
                end
            else
                local use_num = 0
                for i = 1, material_def.has_num, 1 do
                    needExp = needExp - material_def.exp_reward.add_value
                    use_num = use_num + 1
                    if needExp <= 0 then
                        HeroMgr.UpgradeHeroLv(self.hero_vid, material_def.material.itemId, use_num, function()
                            material_def.has_num = material_def.has_num - use_num
                            self:UpdateHeroInfo(false)
                            self:UpdateUpLvInfo()
                            AudioMgr.PlaySound(AudioMgr.UISound.Upgrade)
                            UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/img_eff_shine"))
                            UIHelper.RunImageDB(wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/img_eff_di"))
                        end)
                        return
                    end
                end
            end
        end
    else
        MessageInfo.ShowMsgError("hero_lv_exp_column_not_enough")
    end
end

return HeroLvUpgradeView
