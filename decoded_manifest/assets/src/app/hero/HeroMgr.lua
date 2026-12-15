HeroMgr = tableEx("HeroMgr",HeroMgr)

HeroMgr.MAX_QUALITY = {[4] = 7, [5] = 13, [6] = 20, [7] = 41, [8] = 41, [9] = 41}
HeroMgr.HERO_VID_NONE = -1
HeroMgr.ARMY_ID_NONE = 0
HeroMgr.HERO_QUILITY_LV_TOP = 26
HeroMgr.HERO_AWAKE_LV_TOP = 24
HeroMgr.HERO_MAX_STAR = 7
HeroMgr.Tab_INDEX = {Equip = 0, Quality = 1, Suits = 2, Awake = 3, Official = 4, Fate = 5, Attr = 6}

function HeroMgr.Init()
    HeroMgr.hero_attr_b     = {["fightPower"] = 0, ["att"] = 0, ["def"] = 0, ["maxHp"] = 0}
    HeroMgr.hero_attr_a     = {["fightPower"] = 0, ["att"] = 0, ["def"] = 0, ["maxHp"] = 0}
end

function HeroMgr.Free()
    HeroMgr.hero_attr_b     = {["fightPower"] = 0, ["att"] = 0, ["def"] = 0, ["maxHp"] = 0}
    HeroMgr.hero_attr_a     = {["fightPower"] = 0, ["att"] = 0, ["def"] = 0, ["maxHp"] = 0}
end

function HeroMgr.Alloc()
    HeroMgr.layout_root     = nil
    HeroMgr.ui_hero         = nil

    HeroMgr.heroView        = nil

    HeroMgr.heroTopCtrl     = nil

    HeroMgr.heroCtrl        = nil
    HeroMgr.heroQualityCtrl = nil
    HeroMgr.heroFateCtrl    = nil
    HeroMgr.heroLvCtrl      = nil
    HeroMgr.heroStarCtrl    = nil
    HeroMgr.heroSkillCtrl   = nil
    HeroMgr.heroOfficialCtrl= nil
    HeroMgr.heroAwakeCtrl   = nil
    HeroMgr.decoListCtrl    = nil

    HeroMgr.equipCtrl       = nil
    HeroMgr.rydCtrl         = nil

    HeroMgr.armyChainID     = nil

    --
    HeroMgr.Tab_INDEX = {Equip = 0, Quality = 1, Suits = 2, Awake = 3, Official = 4, Fate = 5, Attr = 6}
    HeroMgr.TEST = false
end

function HeroMgr.Start(hero_vid, tab, champId)
    HeroMgr.Alloc()
    HeroMgr.layout_root = Utils.GetUI("Data/Art/Layout/hero.layout")

    if "string" == type(tab) then
        tab = HeroMgr.Tab_INDEX[tab]
    end

    HeroMgr.ui_forbid = wolf.UnitUIMgr:GetUINode(HeroMgr.layout_root, "forbid_touch")
    HeroMgr.ui_forbid:Hide()

    HeroMgr.ui_hero = wolf.UnitUIMgr:GetUINode(HeroMgr.layout_root, "hero_root/panel_hero")
    HeroMgr.ui_hero:Hide()

    HeroMgr.heroTopCtrl = require("src.app.hero.ctrl.HeroTopCtrl").new()
    HeroMgr.heroTopCtrl:Start()

    -- 武将信息
    HeroMgr.heroCtrl = require("src.app.hero.ctrl.HeroCtrl").new()
    HeroMgr.heroCtrl:Start()
    HeroMgr.heroQualityCtrl = require("src.app.hero.ctrl.HeroQualityInfoCtrl").new()
    HeroMgr.heroQualityCtrl:Start()
    HeroMgr.heroFateCtrl = require("src.app.hero.ctrl.HeroFateCtrl").new()
    HeroMgr.heroFateCtrl:Start()
    HeroMgr.heroLvCtrl = require("src.app.hero.ctrl.HeroLvInfoCtrl").new()
    HeroMgr.heroLvCtrl:Start()
    HeroMgr.heroOfficialCtrl = require("src.app.hero.ctrl.HeroOfficialCtrl").new()
    HeroMgr.heroOfficialCtrl:Start()
    HeroMgr.heroAwakeCtrl = require("src.app.hero.ctrl.HeroAwakeCtrl").new()
    HeroMgr.heroAwakeCtrl:Start()
    HeroMgr.heroStarCtrl = require("src.app.hero.ctrl.HeroStarCtrl").new()
    HeroMgr.heroStarCtrl:Start()
    HeroMgr.heroSkillCtrl = require("src.app.hero.ctrl.HeroSkillCtrl").new()
    HeroMgr.heroSkillCtrl:Start()
    -- 武将装备宝物信息
    HeroMgr.equipCtrl = require("src.app.equipment.ctrl.EquipCtrl").new()
    HeroMgr.equipCtrl:Start()
    HeroMgr.decoListCtrl = require("src.app.suits.ctrl.SuitsDecoListCtrl").new()
    HeroMgr.decoListCtrl:Start()
    --
    HeroMgr.rydCtrl = require("src.app.hero.ctrl.RydCtrl").new()
    HeroMgr.rydCtrl:Start()

    HeroMgr.ShowHeroView(hero_vid, tab, champId)

    if ValueModify.GetValue(ValueModify.type.player_lv) <= 25 then
        MessageInfo.ShowMsgTips("hero_can_recycle_tips", cc.pMul(cc.p(984, 594), wolf.SystemData:GetScaleMin()))
    end
end

function HeroMgr.Over()
    if HeroMgr.heroView then
        HeroMgr.heroView:Over()
    end
    if HeroMgr.heroTopCtrl then
        HeroMgr.heroTopCtrl:Over()
    end
    if HeroMgr.heroCtrl then
        HeroMgr.heroCtrl:Over()
        HeroMgr.heroQualityCtrl:Over()
        HeroMgr.heroFateCtrl:Over()
        HeroMgr.heroLvCtrl:Over()
        HeroMgr.heroOfficialCtrl:Over()
        HeroMgr.heroAwakeCtrl:Over()
        HeroMgr.heroStarCtrl:Over()
        HeroMgr.heroSkillCtrl:Over()
        HeroMgr.equipCtrl:Over()
        HeroMgr.decoListCtrl:Over()
        HeroMgr.rydCtrl:Over()
    end
    if HeroMgr.layout_root then
        wolf.UnitUIMgr:GetInstance():RemoveUI(HeroMgr.layout_root)
    end
    if HeroMgr.armyChainID then
        Network.Remove_B(HeroMgr.armyChainID)
    end
    HeroMgr.Alloc()
end

function HeroMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/hero.layout")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/hero_top.layout")
    HeroMgr.Alloc()
end

function HeroMgr.ForbidTouch()
    if HeroMgr.ui_forbid then
        HeroMgr.ui_forbid:Show()
    end
end

function HeroMgr.ActiveTouch()
    if HeroMgr.ui_forbid then
        HeroMgr.ui_forbid:Hide()
    end
end

function HeroMgr.ShowHeroView(hero_vid, tab, champId)
    HeroMgr.heroView = require("src.app.hero.view.HeroView").new(HeroMgr.ui_hero)
    HeroMgr.heroView:Start(hero_vid, tab, champId)
    UITitle.SetTitle("HeroMgr", "hero.layout", 0, "title_yangcheng")
end

--
-- 获取某单个英雄的信息
function HeroMgr.GetHeroInfo(heroDef, callback)
    assert(heroDef ~= nil, "heroDef不能为空")
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local fp_add  = recv_data.data.heroInfo[1].fightPower - heroDef.fight_power
            local att_add = recv_data.data.heroInfo[1].att - heroDef.att
            local def_add = recv_data.data.heroInfo[1].def - heroDef.def
            local maxHp_add = recv_data.data.heroInfo[1].maxHp - heroDef.hp_max

            local maxSp_add = recv_data.data.heroInfo[1].maxSp - heroDef.sp_max
            local hit_add = recv_data.data.heroInfo[1].hit - heroDef.hit
            local reduceDamage_add = recv_data.data.heroInfo[1].reduceDamage - heroDef.reduceDamage
            local antiCrit_add = recv_data.data.heroInfo[1].antiCrit - heroDef.antiCrit
            local dodge_add = recv_data.data.heroInfo[1].dodge - heroDef.dodge
            local extraDamage_add = recv_data.data.heroInfo[1].extraDamage - heroDef.extraDamage
            local multiAtt_add = recv_data.data.heroInfo[1].multiAtt - heroDef.multiAtt

            local crit_add = recv_data.data.heroInfo[1].crit - heroDef.crit
            local attr_add = {["att"] = att_add, ["def"] = def_add, ["maxHp"] = maxHp_add,
                                ["fightPower"] = fp_add, ["maxSp"] = maxSp_add, ["hit"] = hit_add,
                                ["reduceDamage"] = reduceDamage_add, ["antiCrit"] = antiCrit_add, ["dodge"] = dodge_add,
                                ["extraDamage"] = extraDamage_add, ["multiAtt"] = multiAtt_add, ["crit"] = crit_add}
            heroDef:SetData(recv_data.data.heroInfo[1])
            if callback then
                callback(heroDef.hero_vid, attr_add)
            end
        end
    end
    Network.Send_A("hero@getHeroInfo", {heroId = heroDef.hero_id}, Recv)
end

function HeroMgr.GetHeroLinkInfo(hero_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local link_data = recv_data.data
            if callback then
                callback(link_data)
            end
        end
    end
    Network.Send_A("hero@getLinkSimpleInfo", {["heroVid"] = hero_vid}, Recv)    
end

-- 英雄升级
function HeroMgr.UpgradeHeroLv(hero_vid, item_id, num, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local attributes_added = {}
            if recv_data.data["heroInfo"] then
                local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
                if nil == hero_def then return end
                attributes_added.fight_power = recv_data.data["heroInfo"]["fightPower"] - hero_def.fight_power
                attributes_added.att = recv_data.data["heroInfo"]["att"] - hero_def.att
                attributes_added.def = recv_data.data["heroInfo"]["def"] - hero_def.def
                attributes_added.hp = recv_data.data["heroInfo"]["maxHp"] - hero_def.hp_max
                hero_def:SetData(recv_data.data["heroInfo"])
            end

            HeroMgr.heroView:UpdateLeftCallfunc(hero_vid, true)
            if nil ~= callback then
                callback(hero_vid, item_id, num, attributes_added)
            end
        end
    end
    Network.Send_A("hero@useExpScroll", {["vid"] = hero_vid, ["itemId"] = item_id, ["num"] = num}, Recv)
end

-- 英雄升品
function HeroMgr.UpgradeHeroQuality(hero_vid, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
            if nil == hero_def then return end
            
            local qualityDef = HeroMgr.heroQualityCtrl:GetHeroQualityData(hero_vid)
            qualityDef.desc = recv_data.data.desc

            local hero_before_upgrade_def = {}
            hero_before_upgrade_def = clone(hero_def)
            hero_def:SetData(recv_data.data.heroInfo)
            HeroMgr.heroQualityCtrl:RecvUpgradeConditionData(recv_data)
            HeroMgr.heroQualityCtrl:RecvUpgradeOwnerData(recv_data)

            if nil ~= callback then
                callback(hero_vid, hero_before_upgrade_def)
            end
        end
    end
    Network.Send_A("hero@upHeroQualityLv", {["vid"] = hero_vid}, Recv)
end

-- 激活缘分
function HeroMgr.UpgradeHeroFate(hero_vid, fate_id, index, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local fateDef = HeroMgr.heroFateCtrl:GetFateByVid(hero_vid, index)
            fateDef.activate = 1
            local id = recv_data.data.juqing
            if id then
                StoryMgr.Show(id, function()
                    if callback then
                        callback()
                    end
                end, true)
            else
                if callback then
                    callback()
                end
            end
        end
    end
    Network.Send_A("hero@activeLink", {["heroVid"] = hero_vid, ["friendShipId"] = fate_id}, Recv)
end

-- 升阶
function HeroMgr.LoadUpgradeMaterial(type, hero_vid, index, callback)
    local model_data = HeroMgr.heroStarCtrl:GetHeroStarData(hero_vid)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)

            local fp_add  = recv_data.data.heroInfo.fightPower - hero_def.fight_power
            local att_add = recv_data.data.heroInfo.att - hero_def.att
            local def_add = recv_data.data.heroInfo.def - hero_def.def
            local maxHp_add = recv_data.data.heroInfo.maxHp - hero_def.hp_max
            local attr_add = {["att"] = att_add, ["def"] = def_add, ["maxHp"] = maxHp_add, ["fightPower"] = fp_add}

            hero_def:SetData(recv_data.data.heroInfo)

            local upstar_index = 1
            for i, conditions_info in ipairs(recv_data.data.conditions.loadItems) do
                local condition_def = model_data.conditions[i]
                condition_def:SetData(conditions_info)
                condition_def.can_load = true

                if condition_def.load_num >= condition_def.material.num then
                    upstar_index = upstar_index + 1
                end
            end
            model_data.upstar_index = upstar_index

            HeroMgr.heroView:UpdateLeftCallfunc(hero_vid)
            if nil ~= callback then
                callback(hero_vid, index, attr_add)
            end
        end
    end
    Network.Send_A("hero@loadItem", {["type"] = type, ["vid"] = hero_vid, ["index"] = index}, Recv)
end

function HeroMgr.UpgradeOfficial(hero_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
            HeroMgr.GetHeroInfo(hero_def, function()
                HeroMgr.heroView:UpdateLeftCallfunc(hero_vid)
            end)
            --
            local pre_lv = HeroMgr.heroOfficialCtrl:GetCurrOfficialLv(hero_vid)
            HeroMgr.heroOfficialCtrl:SetOfficialDef(hero_vid, recv_data.data)
            local aft_lv = HeroMgr.heroOfficialCtrl:GetCurrOfficialLv(hero_vid)
            --
            if callback then
                callback(hero_vid, aft_lv > pre_lv)
            end
        end
    end
    Network.Send_A("hero@upPeerageLv", {["heroVid"] = hero_vid}, Recv)
end
-- 觉醒升级
function HeroMgr.UpgradeAwakeLv(hero_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
            HeroMgr.GetHeroInfo(hero_def, function()
                HeroMgr.heroView:UpdateLeftCallfunc(hero_vid)
            end)
            --
            HeroMgr.heroAwakeCtrl:SetUpgradeInfo(hero_vid, recv_data.data)
            --
            if callback then
                callback(hero_vid, recv_data.data.guaPos, recv_data.data.guaSection)
            end
        else
            if callback then
                callback()
            end
        end

    end
    Network.Send_A("hero@upHeroGua", {["heroVid"] = hero_vid}, Recv)
end
-- 英雄觉醒
function HeroMgr.UpgradeHeroAwake(hero_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
            HeroMgr.GetHeroInfo(hero_def)
            --
            HeroMgr.heroAwakeCtrl:SetAwakeStatus(hero_vid, 1)
            --
            if callback then
                callback(hero_vid)
            end
        end
    end
    Network.Send_A("hero@heroJuexing", {["heroVid"] = hero_vid}, Recv)
end
-- 觉醒卦加成说明
function HeroMgr.GetHeroAwakeIntro(hero_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            if callback then
                callback(recv_data.data)
            end
        end
    end
    Network.Send_A("hero@guaAddInfo", {["heroVid"] = hero_vid}, Recv)
end

-- 升星
function HeroMgr.UpgradeHeroStar(hero_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
            if nil == hero_def then return end
            local hero_before_upgrade_def = {}
            hero_before_upgrade_def = clone(hero_def)
            hero_def:SetData(recv_data.data.heroInfo)
            HeroMgr.heroStarCtrl:RecvUpgradeConditionData(recv_data)
            HeroMgr.heroStarCtrl:RecvSkillsData(recv_data)
            
            local star_data = HeroMgr.heroStarCtrl:GetHeroStarData(hero_vid)
            star_data.upgrade_fate = recv_data.data.links

            HeroMgr.heroView:UpdateLeftCallfunc(hero_vid)
            if nil ~= callback then
                callback(hero_vid, hero_before_upgrade_def)
            end
        end
    end
    Network.Send_A("hero@upHeroStar", {["vid"] = hero_vid}, Recv)
end

-- 万能碎片转换
function HeroMgr.ConvertHeroPiece(target_hero_vid, num, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local star_data = HeroMgr.heroStarCtrl:GetHeroStarData(target_hero_vid)
            star_data.generic_piece_num = star_data.generic_piece_num - num
            if nil ~= callback then
                callback(target_hero_vid, num)
            end
        end
    end
    Network.Send_A("hero@convertChip", {["vid"] = target_hero_vid, ["num"] = num}, Recv)
end

-- 升级技能
function HeroMgr.UpgradeSkill(hero_vid, skill_id, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            HeroMgr.heroSkillCtrl:SetSkillsInfo(hero_vid, recv_data)

            HeroMgr.heroView:UpdateLeftCallfunc(hero_vid)
            if callback then
                callback(hero_vid)
            end
        end
    end
    Network.Send_A("hero@upSkill", {vid = hero_vid, skillId = skill_id}, Recv)
end

function HeroMgr.GetEquipChainLv(chain_type, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                local chain_type = recv_data.data.type
                local chain_lv = recv_data.data.level
                callback(chain_type, chain_lv)
            end
        end
    end
    HeroMgr.armyChainID = Network.Send_B("equip@getArmyChainLv", {type = chain_type}, Recv)
end

function HeroMgr.IsArmyChainOpened()
    if HeroMgr.heroCtrl:GetHerosArmyCnt() < 9 then
        MessageInfo.ShowMsgError("hero_armys_chain_opened_condition")
    end
    return UnLockMgr.GetUnLockState(UnLock.CHAIN) and HeroMgr.heroCtrl:GetHerosArmyCnt() >= 9
end

function HeroMgr.GetTreasureList(equip_pos, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if #(recv_data.data.treasures) == 0 then
                MessageInfo.ShowMsgError("equip_none_treasure_add")
            else
                local treasureList = NEquipmentData.FilterAddList(recv_data.data.treasures, "heroVid")
                if callback then
                    callback(treasureList)
                end
            end
        end
    end
    Network.Send_A("equip@getByType", {type = equip_pos}, Recv)
end

function HeroMgr.LoadEquip(hero_vid, equip_pos, bagVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            for pos, equip_info in pairs(recv_data.data.equip) do
                local equipDef = HeroMgr.equipCtrl:GetEquipDefByVid(hero_vid, tonumber(pos))
                if not equipDef then return end
                equipDef:SetData(equip_info)
            end
            --
            MessageInfo.ShowMsgNormal("equipment_dress_success")
            --
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("hero@loadEquip", {heroVid = hero_vid, pos = equip_pos, itemVid = bagVid}, Recv)
end




--引导:获取设置英雄技能第一个升级的按钮
function HeroMgr.SetSkillUp1Btn(btn)
    HeroMgr.skillUp1Btn = btn
end

--引导:获取英雄技能第一个升级的按钮
function HeroMgr.GetSkillUp1Btn()
    return HeroMgr.skillUp1Btn
end

--获取当前选中英雄HeroVid
function HeroMgr.GetSelectHeroVid()
    if HeroMgr.heroView then
        return HeroMgr.heroView:GetArgs()
    else
        return nil
    end
end

--获取武将属性的Tab
function HeroMgr.GetHeroTabBtn(index)
    if HeroMgr.heroView then
        HeroMgr.heroView:SetFirstTab(index)
        return HeroMgr.heroView:GetHeroTabBtn(index)
    else
        return nil
    end
end

--自动上阵宝物
function HeroMgr.SetAutoUseTreasure()
    local hero_vid = HeroMgr.GetSelectHeroVid()
    if HeroMgr.equipCtrl:GetEquipCurAttr(hero_vid, 5) ~= nil then
        return 0.0
    else
        Network.Send_A("equip@getByType", {type = 5}, function (evt_data)
            local equip_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == equip_data.state then
                Network.Send_A("hero@loadEquip", {heroVid = hero_vid, itemVid = equip_data.data.treasures[1].bagVid, pos = 5 }, function (evt_data)
                    local recv_data = Network.RecvEvt(evt_data)
                    if UserDefine.MsgRecvOK == recv_data.state then
                        --
                        GuideMgr.CheckShow()
                    end
                end)
            end
        end)
        return 20.0
    end
end

function HeroMgr.UpdateHeroRp()
    if HeroMgr.heroView then
        HeroMgr.heroView:UpdateHeroRp()
    end
end

--------------------------------show tips---------------------------------

local tips_map = {"att", "def", "maxHp"}
function HeroMgr.ShowTips(data)
    -- local tips_data = {}
    -- for k1, v1 in pairs(data.attr) do
    --     for _, v2 in pairs(tips_map) do
    --         if k1 == v2 then
    --             tips_data[k1] = v1
    --         end
    --     end
    -- end
    -- if not DrawCardView or not DrawCardView.ui or not DrawCardView.ui:IsVisible() then
    --     MessageInfo.ShowMsgAttr(tips_data)
    -- end
end

function HeroMgr.EquipOneKeyUpgrade(hero_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local hero_def = HeroMgr.heroCtrl:ResetHeroDefByInfo(recv_data.data.heroInfo)
            for i=1, #recv_data.data.equipInfo do
                HeroMgr.equipCtrl:ResetEquipDefByVid(recv_data.data.equipInfo[i])
            end
            if callback then
                callback(hero_def)
            end
        end
        HeroMgr.hero_attr_a   = {["fightPower"] = 0, ["att"] = 0, ["def"] = 0, ["maxHp"] = 0}
        HeroMgr.hero_attr_b   = {["fightPower"] = 0, ["att"] = 0, ["def"] = 0, ["maxHp"] = 0}
    end
    Network.Send_A("equip@oneTimeUpLv", {heroVid = hero_vid}, Recv)
end