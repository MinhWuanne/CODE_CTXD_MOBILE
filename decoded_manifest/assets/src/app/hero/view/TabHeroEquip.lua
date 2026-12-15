local TabHeroEquip = class("TabHeroEquip")

function TabHeroEquip:ctor(ui)
	self.ui = ui
	self.hero_vid = HeroMgr.HERO_VID_NONE
    self.hero_attr_add = {[1] = 0, [2] = 0, [3] = 0, [4] = 0}
    self.equip_list = {}

    self.jumpRecycleLv = 100

    self.equipsID = nil
    self.linkInfoID = nil
    self.fp_listener = nil
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

	self.panel_attr 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr")
	self.img_hero 		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/img_hero")
    self.img_bagua      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/img_bagua")
	self.panel_icons 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_icons")
	self.hero_name		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/rich_name")
	self.icon_arms		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/icon_arms")
    self.btn_arms_tips  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/btn_arms_tips")
	self.panel_star		= wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_star")
    self.panel_name     = wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_name")
    self.panel_val      = wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_val")
    self.btn_upgrade    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/btn_upgrade")

    self.btn_fate      = wolf.UnitUIMgr:GetUINode(self.ui, "btn_fate")
    self.btn_fate:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        HeroMgr.heroView:SetTab(HeroMgr.Tab_INDEX.Fate)
    end)
    self.btn_arms_tips:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
        if not heroDef then return end
        MessageInfo.ShowMsgError("new_hero_type_" .. Utils.GetRoleType(heroDef.role))               
    end)

    local btn_jump = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/panel_tips/btn_click")
    btn_jump:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenMgr("RecycleMgr", Common.Pack(RecycleMgr.SHOW_TAB.SOLIDER))             
    end)

    self.ui:Hide()

    self.btn_upgrade:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()

        local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
        HeroMgr.hero_attr_a  = {["fightPower"] = hero_def.fight_power, ["att"] = hero_def.att, ["def"] = hero_def.def, ["maxHp"] = hero_def.hp_max}

        HeroMgr.EquipOneKeyUpgrade(self.hero_vid, function (heroDef)
            self:UpdateHeroAttr(heroDef)
            self:UpdateEquipItems(self.hero_vid, 4)

            hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
            HeroMgr.hero_attr_b = {["fightPower"] = hero_def.fight_power, ["att"] = hero_def.att, ["def"] = hero_def.def, ["maxHp"] = hero_def.hp_max}
            self.hero_attr_add[1] = HeroMgr.hero_attr_b["fightPower"] - HeroMgr.hero_attr_a["fightPower"]
            self.hero_attr_add[2] = HeroMgr.hero_attr_b["att"] - HeroMgr.hero_attr_a["att"]
            self.hero_attr_add[3] = HeroMgr.hero_attr_b["def"] - HeroMgr.hero_attr_a["def"]
            self.hero_attr_add[4] = HeroMgr.hero_attr_b["maxHp"] - HeroMgr.hero_attr_a["maxHp"]
            self:UpdateHeroAttrChange(heroDef)

            HeroMgr.heroView:UpdateLeftCallfunc(self.hero_vid)
        end)
    end)
end

function TabHeroEquip:Start(hero_vid)
	self.hero_vid = hero_vid
	local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if not heroDef then return end

    self.hero_attr_add[1] = HeroMgr.hero_attr_a["fightPower"] - HeroMgr.hero_attr_b["fightPower"]
    self.hero_attr_add[2] = HeroMgr.hero_attr_a["att"] - HeroMgr.hero_attr_b["att"]
    self.hero_attr_add[3] = HeroMgr.hero_attr_a["def"] - HeroMgr.hero_attr_b["def"]
    self.hero_attr_add[4] = HeroMgr.hero_attr_a["maxHp"] - HeroMgr.hero_attr_b["maxHp"]
    HeroMgr.hero_attr_b   = {["fightPower"] = 0, ["att"] = 0, ["def"] = 0, ["maxHp"] = 0}
    HeroMgr.hero_attr_a   = {["fightPower"] = 0, ["att"] = 0, ["def"] = 0, ["maxHp"] = 0}

    self.img_bagua:Hide()
    if heroDef.isJuexing~=0 then
        self.img_bagua:PlayShow()
        local function OnShowOver()
            self.img_bagua:Hide()
            self.img_bagua:PlayShow()
        end
        self.img_bagua:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
    end
    self:UpdateHeroAttr(heroDef)
    self:UpdateHeroAttrChange(heroDef)
    --
    self:UpdateFateRp()

    wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/panel_tips"):SetVisible(PlayerData.player_lv<self.jumpRecycleLv)

    local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else
        	self.equip_list = args[1]
        	self:UpdateEquipItems(args[2])
            self.ui:Show()
        end
    end
    self.equipsID = DoEvent.RequestEvent(Evt.Evt_Equips_List, RefreshUI, hero_vid)

    local function Callback(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local fate_list = recv_data.data
            for i = 1, 4 do
                local data = fate_list[i]
                if data then
                    local child = wolf.UnitUIMgr:GetUINode(self.btn_fate, "rich_"..i)
                    local txt_template = "new_common2"
                    if data.isPass then
                        txt_template = "new_zhanli"
                    end
                    local html_str = Utils.GenerateHtmlStr({data.name, txt_template, 24})
                    child:SetTextStr(html_str)
                end
            end
        end
    end
    self.linkInfoID = Network.Send_B("hero@getLinkSimpleInfo", {["heroVid"] = hero_vid}, Callback)

    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:DoFpTips()
        end)
    end
end

function TabHeroEquip:Over()
	self.ui:Hide()
    if self.action then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
        self.action = nil
    end
    if self.linkInfoID then
        Network.Remove_B(self.linkInfoID)
        self.linkInfoID = nil
    end
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    self.hero_attr_add = {[1] = 0, [2] = 0, [3] = 0, [4] = 0}
    DoEvent.RemoveEvent(Evt.Evt_Equips_List, self.equipsID)
end

function TabHeroEquip:UpdateHeroAttr(heroDef)
    local attr = {"att", "def", "maxHp"}
    for i = 0, self.panel_name:GetChildNum()-1 do
        local child = self.panel_name:GetChildByName(i+1)
        Utils.CreateHeroAttrNode(child, attr[i+1])
    end
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_att"):SetTextStr(heroDef.att)
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_def"):SetTextStr(heroDef.def)
    wolf.UnitUIMgr:GetUINode(self.panel_val, "lbl_hp"):SetTextStr(heroDef.hp_max)

    Utils.SetHeroFrameAction(self.img_hero, heroDef.pic)
    Utils.ShowStar(self.panel_star, heroDef.star, false)
    local hero_name = heroDef.quality_lv-1 == 0 and heroDef.name or heroDef.name .. "+" .. heroDef.quality_lv-1
    -- local lv_str = "   " .. Utils.GetString("san_slg_common_lv") .. " "    
    -- local html_str = Utils.GenerateHtmlStr({hero_name, "new_" .. Utils.GetColorByAptitude(heroDef.aptitude), 24}, 
    --                                        {"", "new_common", 24}, 
    --                                        {lv_str .. heroDef.lv, "new_" .. Utils.GetColorByAptitude(heroDef.aptitude), 24, 2})
    self.hero_name:SetTextStr(Utils.GenerateHtmlStr({hero_name, "new_" .. Utils.GetColorByAptitude(heroDef.aptitude), 24}))
    --
    self.icon_arms:SetImageInfo(Utils.GetHeroArms(heroDef.role, "icon_bingzhong_"))
end

function TabHeroEquip:UpdateHeroAttrChange(heroDef)
    local attr_chn = {
        fightPower = ValueModify.GetValue(ValueModify.type.player_fight),
        fp_add = self.hero_attr_add[1],
        attrs = {       -- 属性变化
            att = self.hero_attr_add[2],
            def = self.hero_attr_add[3],
            maxHp = self.hero_attr_add[4],
        },
        TipsType = 1,
    }
    if attr_chn.fp_add > 0 then
        TipsMgr.AddTips(attr_chn)
    end
end

function TabHeroEquip:UpdateEquipItems(hero_vid, equipNum)
    if self.hero_vid ~= hero_vid then return end

    if equipNum == nil then
        equipNum = 6
    end

	for i = 1, equipNum do
		local child = self.panel_icons:GetChildByName(tostring(i))
		local equip_pos = i
        local equip_data = HeroMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, equip_pos)
		self:UpdateEquipmentItem(equip_pos, equip_data)
        --
        if equip_data and equip_data.bagVid then
            RedPointMgr.AddRdEvent("HeroMgr",RedPointType.ZhuangBeiList,{heroVid = self.hero_vid,bagId = equip_data.bagVid},child,true)
        end
        if equip_pos == 5 then
            RedPointMgr.AddRdEvent("HeroMgr",RedPointType.BaoWuChuanDaiLeft,{heroVid = self.hero_vid},child,true)
        end
        if equip_pos == 6 then
            RedPointMgr.AddRdEvent("HeroMgr",RedPointType.BaoWuChuanDaiRight,{heroVid = self.hero_vid},child,true)
        end
	end
end

function TabHeroEquip:UpdateEquipmentItem(equip_pos, equip_data)
    if equip_pos < 1 or equip_pos > 6 or not equip_data then return end
    local item = self.panel_icons:GetChildByName(equip_pos)
    -- 添加加号按钮
    local panel_btn_plus = wolf.UnitUIMgr:CreateUITemplate("panel_btn_plus")
    local user_bottom = UIicon.GetNodeUserInBtnBottom(item, true)
    user_bottom:AddChild(panel_btn_plus)
    local isDressed = NEquipmentData.IsEquipmentDressed(equip_data)
    panel_btn_plus:SetVisible(not isDressed)
    -- 添加宝物开放提示
    if NEquipmentData.GetCurEquipType(equip_pos) == EquipmentMgr.SHOW_TAB.Treasure then
        local rf_lv = UIicon.GetNodeUserInBtnTop(item, false):GetChildByName("refine_lv")
        if rf_lv then
            rf_lv:SetVisible(isDressed)
        end
        if not UnLockMgr.GetUnLockState(UnLock.TREA) then
            local open_mask = wolf.UnitUIMgr:CreateUITemplate("open_mask")
            local txt = wolf.UnitUIMgr:GetUINode(open_mask, "txt_open")
            txt:SetTextStr(UnLockMgr.GetUnLockDesc(UnLock.TREA) or "")
            local on_btn = UIicon.GetNodeUserOnBtn(item, true)
            on_btn:AddChild(open_mask)
            open_mask:SetLocalPos(cc.p(5, 5))
        elseif isDressed then
            local on_btn = UIicon.GetNodeUserInBtnTop(item, false)
            local rich_rf_lv = on_btn:GetChildByName("refine_lv")
            if not rich_rf_lv then
                rich_rf_lv = wolf.UnitUIMgr:CreateUITemplate("ui_richtext")
                on_btn:AddChild(rich_rf_lv)
                rich_rf_lv:SetLocalPos(cc.p(3, 85))
                rich_rf_lv:GetRichText():SetHorAligment(0)
                rich_rf_lv:SetNodeName("refine_lv")
            end
            local str = string.format(Utils.GetString("equipment_refine_lv"), equip_data.current.star)
            rich_rf_lv:SetTextStr(Utils.GenerateHtmlStr({str, "new_jinglian", 20, 2}, {"", "new_jinglian", 20}))
        end
    else
        if UnLockMgr.GetUnLockState(UnLock.ZBJL) then
            local on_btn = UIicon.GetNodeUserInBtnTop(item, false)
            local rich_rf_lv = on_btn:GetChildByName("refine_lv")
            if not rich_rf_lv then
                rich_rf_lv = wolf.UnitUIMgr:CreateUITemplate("ui_richtext")
                on_btn:AddChild(rich_rf_lv)
                rich_rf_lv:SetLocalPos(cc.p(3, 85))
                rich_rf_lv:GetRichText():SetHorAligment(0)
                rich_rf_lv:SetNodeName("refine_lv")
            end

            local str = string.format(Utils.GetString("equipment_refine_lv"), equip_data.current.jlLv)
            rich_rf_lv:SetTextStr(Utils.GenerateHtmlStr({str, "new_jinglian", 20, 2}, {"", "new_jinglian", 20}))
        end
    end
    -- 更新icon
    if not isDressed then
        if EquipmentMgr.SHOW_TAB.Treasure == NEquipmentData.GetCurEquipType(equip_pos) then
            UIicon.SetItem(item, UIicon.CultivateTreasureAddData(equip_data or {}), function()
                if not equip_data or not equip_data.canEquip then
                    MessageInfo.ShowMsgError("equip_none_treasure_add")
                else
                    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
                    HeroMgr.GetTreasureList(equip_pos, function(treasureList)
                        self:SelectTreasure(self.hero_vid, equip_pos, treasureList)
                    end)
                end
            end)
        else
            -- 没穿装备时上传服务器
            Utils.RemoteLog("TabHeroEquip", "Equipment not dressed")
        end
    else
        if EquipmentMgr.SHOW_TAB.Treasure == NEquipmentData.GetCurEquipType(equip_pos) then
            UIicon.SetItem(item, UIicon.CultivateTreasureData(equip_data), function()
                PageMgr.OpenMgr("EquipmentMgr", Common.Pack(self.hero_vid, equip_pos, nil, nil, true))
            end)
        else
            UIicon.SetItem(item, UIicon.CultivateEquipmentData(equip_data), function()
                PageMgr.OpenMgr("EquipmentMgr", Common.Pack(self.hero_vid, equip_pos, nil, nil, true))
            end)
        end
    end
end

function TabHeroEquip:SelectTreasure(hero_vid, equip_pos, treasureList)
    local function ConfirmDress(selectVids)
        if selectVids[1] then
            HeroMgr.LoadEquip(hero_vid, equip_pos, selectVids[1], function()
                self:UpdateEquipItems(hero_vid)
                HeroMgr.heroFateCtrl:ResetFateByVid(hero_vid)
                local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
                HeroMgr.GetHeroInfo(heroDef, function()
                    self:UpdateHeroAttr(heroDef)
                    HeroMgr.heroView:UpdateLeftCallfunc(hero_vid)
                end)
                HeroMgr.heroView:RegistZBTabRp()
            end)
        end
    end
    PageMgr.OpenView("src.app.equipment.view.TreasureSelectView", Common.Pack(
        "equip_select_treasure_add", 
        "bag_item_equip",
        treasureList,
        1,
        nil,
        ConfirmDress))
end

function TabHeroEquip:DoFpTips()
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
        --
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    end
end

function TabHeroEquip:UpdateFateRp()
    local rpview = wolf.UnitUIMgr:GetUINode(self.btn_fate, "point")
    rpview:SetVisible(RedPointMgr.GetHeroFriendShipRp(self.hero_vid))
end

return TabHeroEquip