local TabHeroQuality = class("TabHeroQuality")

function TabHeroQuality:ctor(ui)
    self.ui = ui

    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.funid_copper_listener = nil
    self.fp_listener = nil
    self.qualityID = nil
    self.nextInfoID = nil
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

    self.panel_cost       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cost")
    self.panel_title      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")
    self.panel_active     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_active")
    self.panel_attr       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr")
    self.panel_master     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")
    self.panel_top_limit  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_top_limit")

    self.icon_arms        = wolf.UnitUIMgr:GetUINode(self.panel_title, "icon_arms")
    self.rich_name_bf     = wolf.UnitUIMgr:GetUINode(self.panel_title, "rich_name_bef")
    self.rich_name_af     = wolf.UnitUIMgr:GetUINode(self.panel_title, "rich_name_aft")
    self.btn_arms_tips    = wolf.UnitUIMgr:GetUINode(self.panel_title, "btn_arms_tips")
    -- self.icon_material    = wolf.UnitUIMgr:GetUINode(self.panel_cost, "icon_daoju")
    -- self.icon_chip        = wolf.UnitUIMgr:GetUINode(self.panel_cost, "icon_chip")
    self.lbl_cost         = wolf.UnitUIMgr:GetUINode(self.panel_cost, "lbl_cost")
    self.panel_name       = wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_name")
    self.panel_val_bf     = wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_val_bf")
    self.panel_val_af     = wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_val_af")
    self.rich_active      = wolf.UnitUIMgr:GetUINode(self.panel_active, "rich_active")
    self.rich_a_intro     = wolf.UnitUIMgr:GetUINode(self.panel_active, "rich_active_intro")
    self.btn_up           = wolf.UnitUIMgr:GetUINode(self.panel_cost, "btn_upqual")
    self.btn_convert      = wolf.UnitUIMgr:GetUINode(self.panel_cost, "btn_convert")
    self.lbl_limit        = wolf.UnitUIMgr:GetUINode(self.panel_cost, "lbl_limit")
    self.btn_chain        = wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain")
    self.btn_detail       = wolf.UnitUIMgr:GetUINode(self.panel_active, "bg_btn/btn")
    self.lbl_lv           = wolf.UnitUIMgr:GetUINode(self.btn_chain, "lbl_lv")
    self.box_item         = wolf.UnitUIMgr:GetUINode(self.panel_cost,"box_item")
    self.ui:Hide()

    -- self.icon_chip:Hide()
    -- self.icon_material:Hide()

    local function MaterialShow( evt )
        --self.upgrade_quality_data.upgrade_material[1]
        local item = evt:GetData_object()
        local idx = item:GetIndex()
        local ui = item:GetUIControl()
        local mdata = self.upgrade_quality_data.upgrade_material[idx + 1]
        local icon_data = nil
        if SanItemType.TYPE_CHIP == mdata.type then
            icon_data = UIicon.SoliderUpQualityChip(mdata)
        else
            mdata.hasNum = HeroMgr.heroQualityCtrl:GetMaterialMaxCnt(self.hero_vid,idx + 1)
            icon_data = UIicon.SoliderUpQualityMaterial(mdata)
        end

        UIicon.SetItem(ui, icon_data, function()
                PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpQualityMaterial(mdata)))
            end)
    end

    self.box_item:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,MaterialShow)
    local function QualityUp()
        self:UpgradeQuality()
        TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueHeroUpLv)
    end
    UIbtn.MakeBtn(self.btn_up, "hero_upgrade_quality", QualityUp)

    local function Convert()
        HeroMgr.heroTopCtrl:ShowUniversalPieceView(self.hero_vid, function()
            self.upgrade_quality_data = HeroMgr.heroQualityCtrl:GetHeroQualityData(self.hero_vid)
            print("--------------self.upgrade_quality_data.upgrade_material[2]---------------")
            print(self.upgrade_quality_data.upgrade_material)
            print("--------------self.upgrade_quality_data.upgrade_material[2]---------------")
            self:UpdateUpQualityHeroInfo()
        end)
    end
    UIbtn.MakeBtn(self.btn_convert, "hero_universal_piece", Convert)

    local function LookDetail()
        HeroMgr.heroTopCtrl:ShowHeroQualityDetail(self.hero_vid)
    end
    self.btn_detail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, LookDetail)
    
    self.btn_arms_tips:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
        if not heroDef then return end
        MessageInfo.ShowMsgError("new_hero_type_" .. Utils.GetRoleType(heroDef.role))           
    end)
    
    UnLockMgr.AddBtnEventLua(self.btn_chain, UnLock.CHAIN, function()
        if HeroMgr.IsArmyChainOpened() then
            EquipmentMgr.JumpArmyChain(ChainMgr.chainTypes.GENERALS_QULITY)
        end
    end, UnLockMgr.CR)
    --
    AppUser.AddPush("push@armyChain", "TabHeroQuality", function(pushData) self:_RecvArmyChain(pushData) end)
end

-- refreshData: 重新获取数据
function TabHeroQuality:Start(hero_vid, refreshData)
    self.hero_vid = hero_vid
    self.active = true
    local function RefreshUI(hero_vid)
        if nil == hero_vid then
            print("--- server error ---")
        else
            self.upgrade_quality_data = HeroMgr.heroQualityCtrl:GetHeroQualityData(hero_vid)
            self:UpdateUI(hero_vid)
            self:SetView()
            self.ui:Show()
        end
    end
    self.qualityID = DoEvent.RequestEvent(Evt.Evt_Heros_Quality_Info, RefreshUI, {hero_vid, refreshData})
    self:UpdateNextHeroInfo()
    --
    if not self.funid_copper_listener then
        self.funid_copper_listener = ValueModify.AddEventListen(ValueModify.type.gold, function()
            self:UpdateUpgradeCostLabel()
        end)
    end
    --
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
    --
    RedPointMgr.AddRdEvent("HeroMgr",RedPointType.YingXiongShenPinBtn,{heroVid = hero_vid},self.btn_up) 
end

function TabHeroQuality:Over()
    if self.funid_copper_listener then
        ValueModify.RemoveEventListen(ValueModify.type.gold, self.funid_copper_listener)
        self.funid_copper_listener = nil
    end
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    if self.nextInfoID then
        Network.Remove_B(self.nextInfoID)
        self.nextInfoID = nil
    end
    self.hero_vid = HeroMgr.HERO_VID_NONE
    if self.ui then
        self.ui:Hide()
    end
    self.active = false
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain/panel_chn"):ClearChild()
    AppUser.RemovePush("push@armyChain", "TabHeroQuality")
    DoEvent.RemoveEvent(Evt.Evt_Heros_Quality_Info, self.qualityID)
end

function TabHeroQuality:SetView()
    local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    if nil == heroDef then return end
    if 6 <= heroDef.aptitude and heroDef.aptitude < 8 then
        self.btn_convert:Show()
        wolf.UnitUIMgr:GetUINode(self.panel_cost, "img_coin"):SetLocalPos(cc.p(504, -133))
        self.btn_up:SetLocalPos(cc.p(483, -193))
        self.lbl_cost:SetLocalPos(cc.p(540, -132))
    else
        self.btn_convert:Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_cost, "img_coin"):SetLocalPos(cc.p(504, -185))
        self.btn_up:SetLocalPos(cc.p(483, -247))
        self.lbl_cost:SetLocalPos(cc.p(540, -183))
    end
end

function TabHeroQuality:UpdateUI(hero_vid, hasAction)
    if hero_vid ~= self.hero_vid then return end

    hasAction = hasAction or false
    self:UpdateUpQualityHeroInfo(hasAction)
    --
    HeroMgr.GetEquipChainLv(ChainMgr.chainTypes.GENERALS_QULITY, function(chain_type, chain_lv)
        if chain_type ~= ChainMgr.chainTypes.GENERALS_QULITY then return end
        self.lbl_lv:SetTextStr(chain_lv or 0)
    end)
end

function TabHeroQuality:UpdateNextHeroInfo()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            wolf.UnitUIMgr:GetUINode(self.panel_val_af, "lbl_att"):SetTextStr(recv_data.data.heroInfo.att)
            wolf.UnitUIMgr:GetUINode(self.panel_val_af, "lbl_def"):SetTextStr(recv_data.data.heroInfo.def)
            wolf.UnitUIMgr:GetUINode(self.panel_val_af, "lbl_hp"):SetTextStr(recv_data.data.heroInfo.maxHp)
        end
    end
    self.nextInfoID = Network.Send_B("hero@getNextQualityLvHeroInfo", {heroVid = self.hero_vid}, Recv)
end

function TabHeroQuality:UpdateUpQualityHeroInfo(hasAction)
    local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    if nil == heroDef then return end

    local attr = {"att", "def", "maxHp"}
    for i = 0, self.panel_name:GetChildNum()-1 do
        local child = self.panel_name:GetChildByName("panel_" .. attr[i+1])
        Utils.CreateHeroAttrNode(child, attr[i+1])
    end

    -- attr
    wolf.UnitUIMgr:GetUINode(self.panel_val_bf, "lbl_att"):SetTextStr(heroDef.att)
    wolf.UnitUIMgr:GetUINode(self.panel_val_bf, "lbl_def"):SetTextStr(heroDef.def)
    wolf.UnitUIMgr:GetUINode(self.panel_val_bf, "lbl_hp"):SetTextStr(heroDef.hp_max)

    self.lbl_limit:SetTextStr(self.upgrade_quality_data.desc)

    -- before
    local hero_name_bf = heroDef.quality_lv-1 == 0 and heroDef.name or heroDef.name .. "+" .. heroDef.quality_lv-1
    local html_str = Utils.GenerateHtmlStr({hero_name_bf, "new_" .. Utils.GetColorByAptitude(heroDef.aptitude), 24})
    self.rich_name_bf:SetTextStr(html_str)
    --
    self.icon_arms:SetImageInfo(Utils.GetHeroArms(heroDef.role, "icon_bingzhong_"))
    self:UpdateUpgradeCostLabel()
    --
    if heroDef.quality_lv >= self.upgrade_quality_data.max_quality then
        -- 属性值相同
        wolf.UnitUIMgr:GetUINode(self.panel_val_af, "lbl_att"):SetTextStr(heroDef.att)
        wolf.UnitUIMgr:GetUINode(self.panel_val_af, "lbl_def"):SetTextStr(heroDef.def)
        wolf.UnitUIMgr:GetUINode(self.panel_val_af, "lbl_hp"):SetTextStr(heroDef.hp_max)

        local top_name = Utils.GenerateHtmlStr({"", "new_red", 24})
        self.rich_name_af:SetTextStr(top_name)
        self.rich_active:SetTextStr("")
        self.rich_a_intro:SetTextStr("")
        UIbtn.ForbidBtnLarge(self.btn_up)
    else
        -- 材料
        -- local mdata = self.upgrade_quality_data.upgrade_material[1]
        -- if mdata then
        --     mdata.hasNum = HeroMgr.heroQualityCtrl:GetMaterialMaxCnt()
        --     UIicon.SetItem(self.icon_material, UIicon.SoliderUpQualityMaterial(mdata), function()
        --         PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpQualityMaterial(mdata)))
        --     end)
        -- end
        -- self.icon_material:SetVisible(mdata ~= nil)
        -- -- 碎片
        -- local cdata = self.upgrade_quality_data.upgrade_material[2]
        -- if cdata then
        --     UIicon.SetItem(self.icon_chip, UIicon.SoliderUpQualityChip(cdata), function()
        --         PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpQualityChip(cdata)))
        --     end)
        --     self.icon_material:SetLocalPos(cc.p(91, -259))
        --     wolf.UnitUIMgr:GetUINode(self.panel_cost, "img_huawen"):SetImageInfo("yangcheng_huawen_shengpin")
        -- else
        --     self.icon_material:SetLocalPos(cc.p(191, -259))
        --     wolf.UnitUIMgr:GetUINode(self.panel_cost, "img_huawen"):SetImageInfo("yangcheng_huawen_hecheng")
        -- end
        -- self.icon_chip:SetVisible(cdata ~= nil)

        -- self.box_item:SetItemNum(#self.upgrade_quality_data.upgrade_material)
        self.box_item:SetItemNum(#self.upgrade_quality_data.upgrade_material)

        local hero_name_af = heroDef.name .. "+" .. heroDef.quality_lv
        local html_str = Utils.GenerateHtmlStr({hero_name_af, "new_" .. Utils.GetColorByAptitude(heroDef.aptitude), 24})
        self.rich_name_af:SetTextStr(html_str)

        -- active
        local color = Utils.GetQualityColorName(heroDef.aptitude, heroDef.quality_lv, true)
        local name = self.upgrade_quality_data.name[heroDef.quality_lv]
        local attribute_intro = self.upgrade_quality_data.intro[heroDef.quality_lv]
        print("----------------UpdateUpQualityHeroInfo---------------------")
        print(self.upgrade_quality_data.skillType)
        print("----------------UpdateUpQualityHeroInfo---------------------")
        if self.upgrade_quality_data.skillType[heroDef.quality_lv] == 2 then
            name = Utils.GetString("hero_upgrade_quality_skill_small")
            attribute_intro = self.upgrade_quality_data.name[heroDef.quality_lv]
        elseif self.upgrade_quality_data.skillType[heroDef.quality_lv] == 3 then
            name = Utils.GetString("hero_upgrade_quality_skill_trigger")
            attribute_intro = self.upgrade_quality_data.name[heroDef.quality_lv]
        end
        local str = string.format(Utils.GetString("hero_upgrade_quality_active"), "+"..(heroDef.quality_lv))
        local html_str = Utils.GenerateHtmlStr({str, "new_" .. Utils.GetColorByAptitude(heroDef.aptitude), 24},
                                               {" " .. name, "new_zhanli", 24})
        self.rich_active:SetTextStr(html_str)

        local html_str = Utils.GenerateHtmlStr({attribute_intro, "new_common", 24})
        self.rich_a_intro:SetTextStr(html_str)
        UIbtn.ActiveBtnLarge(self.btn_up)
    end
    --
    local isTop = heroDef.quality_lv >= self.upgrade_quality_data.max_quality
    self.panel_top_limit:SetVisible(isTop)
    self.rich_name_af:SetVisible(not isTop)
    self.panel_cost:SetVisible(not isTop)
    wolf.UnitUIMgr:GetUINode(self.panel_title, "img_arrow"):SetVisible(not isTop)
end

function TabHeroQuality:UpdateUpgradeCostLabel()
    local copper = ValueModify.GetValue(ValueModify.type.gold)
    local font_template = "new_common"
    if copper < self.upgrade_quality_data.upgrade_copper_cost then
        font_template = "new_red"
    end
    self.lbl_cost:SetTextStr(tostring(self.upgrade_quality_data.upgrade_copper_cost))
    self.lbl_cost:SetTextTemplate(font_template)
end

function TabHeroQuality:UpgradeQuality()    
    -- local hasNum_1 = HeroMgr.heroQualityCtrl:GetMaterialMaxCnt()
    -- local chipData = self.upgrade_quality_data.upgrade_material[2]
    -- local hasNum_2 = chipData and chipData.hasNum or 0
    -- if nil ~= self.upgrade_quality_data.desc and "" ~= self.upgrade_quality_data.desc then
    --     MessageInfo.ShowMsgError(self.upgrade_quality_data.desc)
    --     HeroMgr.heroView:ShowHand(self.upgrade_quality_data.desc)
    -- elseif self.upgrade_quality_data.upgrade_material[1] and hasNum_1 < self.upgrade_quality_data.upgrade_material[1].num then
    --     local data = self.upgrade_quality_data.upgrade_material[1]
    --     data.hasNum = hasNum_1
    --     PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpQualityMaterial(data)))
    -- elseif self.upgrade_quality_data.upgrade_material[2] and hasNum_2 < self.upgrade_quality_data.upgrade_material[2].num then
    --     local data = self.upgrade_quality_data.upgrade_material[2]
    --     PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpQualityChip(data)))
    -- elseif self.upgrade_quality_data.upgrade_copper_cost > ValueModify.GetValue(ValueModify.type.gold) then
    --     MessageInfo.ShowMsgError("equip_strength_coin_shortage")
    -- else
    --     -- 升品时屏蔽升级
    --     UpgradeMgr.SetLevelUpState(false)
    --     -- tips屏蔽
    --     TipsMgr.SetTipsShowStatus(false)
    --     self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    --     --
    --     HeroMgr.UpgradeHeroQuality(self.hero_vid, function(hero_vid, hero_def_before) self:OnQualityUpgraded(hero_vid, hero_def_before) end)
    -- end

    if self:CanUpgradeQuality() then
        -- 升品时屏蔽升级
        UpgradeMgr.SetLevelUpState(false)
        -- tips屏蔽
        TipsMgr.SetTipsShowStatus(false)
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        --
        HeroMgr.UpgradeHeroQuality(self.hero_vid, function(hero_vid, hero_def_before) self:OnQualityUpgraded(hero_vid, hero_def_before) end)
    end
end

function TabHeroQuality:CanUpgradeQuality( )
    local can_up = true
    if nil ~= self.upgrade_quality_data.desc and "" ~= self.upgrade_quality_data.desc then
        can_up = false
        MessageInfo.ShowMsgError(self.upgrade_quality_data.desc)
        HeroMgr.heroView:ShowHand(self.upgrade_quality_data.desc)
        return can_up
    end

    --充足检查
    for i,item in ipairs(self.upgrade_quality_data.upgrade_material) do
        local enough = item.hasNum >= item.num
        if not enough and SanItemType.TYPE_CHIP == item.type then
            local data = clone(item)
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpQualityChip(data)))
            break
        elseif not enough then
            local data = clone(item)
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpQualityMaterial(data)))
            break
        end
    end

    --金币检查
    if can_up and self.upgrade_quality_data.upgrade_copper_cost > ValueModify.GetValue(ValueModify.type.gold) then
        can_up = false
        MessageInfo.ShowMsgError("equip_strength_coin_shortage")
    end

    return can_up
end

function TabHeroQuality:OnQualityUpgraded(hero_vid, hero_def_before)
    local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
    self:UpdateUI(hero_vid, true)
    self:UpdateNextHeroInfo()
    --
    AudioMgr.PlaySound(AudioMgr.UISound.SoldierUpQuality)

    local function callback() 
        -- HeroMgr.heroView:SetHeroPic(hero_def.pic)
        HeroMgr.heroView:UpdateHeroLeft(hero_vid)
        --
        TipsMgr.SetTipsShowStatus(true)
    end    
    HeroMgr.heroTopCtrl:ShowUpQualActView(hero_def.champ_id, function()
        HeroMgr.heroTopCtrl:ShowHeroQualityUpdated(hero_vid, hero_def_before, hero_def, callback)
    end)
end

function TabHeroQuality:ShowChainPromote(lv)
    if not self.active then return end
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


function TabHeroQuality:_RecvArmyChain(pushData)
    local chainInfo = pushData.data
    local current = chainInfo.achieve[1]
    local chainType = current.type
    if chainType == ChainMgr.chainTypes.GENERALS_QULITY then
        local _t_tips = {
            title = "hero_armys_chain_quality_achive",
            sub_title = Utils.GenerateHtmlStr({"hero_armys_chain", "new_common", 30}, {current.lv, "new_ts2", 30}),
            fightPower = chainInfo.fightPower,
            fp_add = chainInfo.fightPower - self.pre_fp,
            attrs = current.attr,
            TipsType = 2,
            sp_disapear = function() return self.active end,
            sp_target_pos = cc.p(1260, 700),
            callback = function()
                self:ShowChainPromote(current.lv)
                self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            end
        }
        TipsMgr.AddTips(_t_tips)
    end
end

function TabHeroQuality:_DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local _t_tips = {
        title = "",
        sub_title = "",
        fightPower = cur_fp,
        fp_add = cur_fp-self.pre_fp,
        onlyfp = true,
        attrs = {
            att = -1,
            def = -1,
            maxHp = -1,
        },
        TipsType = 1,
        callback = function()
            self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        end
    }
    TipsMgr.AddTips(_t_tips)
end

return TabHeroQuality