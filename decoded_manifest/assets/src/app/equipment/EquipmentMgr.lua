EquipmentMgr = tableEx("EquipmentMgr", EquipmentMgr)

require("src.app.equipment.NEquipmentData")

EquipmentMgr.EQUIP_POS_NONE = -1
EquipmentMgr.DEFAULT_POS	= 5
EquipmentMgr.MAX_STAR       = 5
EquipmentMgr.EQUIP_MAX_QUALITY = 6
EquipmentMgr.EQUIP_MAX_REFINE_LV = 50
EquipmentMgr.TREASURE_MAX_REFINE_LV = 10
EquipmentMgr.TREASURE_MAX_CASTING_LV = 10

EquipmentMgr.FightPower = 0

EquipmentMgr.FLOAT_DIS = 10  -- 装备、宝物浮动幅度
EquipmentMgr.FLOAT_DELAY = 1 -- 装备、宝物浮动时间

EquipmentMgr.SHOW_TAB = {Equipment = 0, Treasure = 1}
EquipmentMgr.E_TAB_INDEX = {Strength = 0, Refine = 1, Merge = 2, Gem = 3}
EquipmentMgr.T_TAB_INDEX = {Attr = 0, Strength = 1, Exchange = 2, Refine = 3, Casting = 4}
EquipmentMgr.SUCCESS_TYPE = {TreasureUpStar = 0, EquipmentAwake = 1, EquipmentMerge = 2, TreasureAwake = 3,}
EquipmentMgr.MASTER_TYPE = {EquipStrength = 0, EquipRefine = 1, TreasureStrength = 2, TreasureAwake = 3}

function EquipmentMgr.Init()
end

function EquipmentMgr.Free()
end

function EquipmentMgr.Alloc()
	EquipmentMgr.layout_root = nil
    EquipmentMgr.ui_equip    = nil
    EquipmentMgr.ui_forbid   = nil

    EquipmentMgr.eqiupView   =  nil

    EquipmentMgr.equip_s_master_lv = 0  -- 装备强化大师等级
    EquipmentMgr.equip_a_master_lv = 0  -- 装备觉醒大师等级

    EquipmentMgr.heroCtrl    = nil
    EquipmentMgr.equipCtrl   = nil
    EquipmentMgr.treasureInfoCtrl = nil
    EquipmentMgr.treasureCastingCtrl = nil
    EquipmentMgr.equipStrengthCtrl = nil
    EquipmentMgr.equipTopCtrl = nil
    EquipmentMgr.gemListCtrl = nil

    EquipmentMgr.materials_list = nil  -- 宝物强化获得的物品列表
    EquipmentMgr.equip_master = {}
    EquipmentMgr.armyChainID = nil

    EquipmentMgr.equipment_info = {}
    EquipmentMgr.equipment_strength_info = nil -- 装备强化信息
end

function EquipmentMgr.Start(hero_vid, equip_pos, tab_idx, show_master, isFromHero)
	EquipmentMgr.Alloc()
	EquipmentMgr.layout_root = Utils.GetUI("Data/Art/Layout/equipment.layout")

    EquipmentMgr.ui_equip = wolf.UnitUIMgr:GetUINode(EquipmentMgr.layout_root, "root/panel_equip")
    EquipmentMgr.ui_equip:Hide()

    EquipmentMgr.ui_forbid = wolf.UnitUIMgr:GetUINode(EquipmentMgr.layout_root, "forbid_touch")
    EquipmentMgr.ui_forbid:Hide()

    -- 装备弹窗
    EquipmentMgr.equipTopCtrl = require("src.app.equipment.ctrl.EquipTopCtrl").new()
    EquipmentMgr.equipTopCtrl:Start()
    -- 武将信息
    EquipmentMgr.heroCtrl = require("src.app.hero.ctrl.HeroCtrl").new()
    EquipmentMgr.heroCtrl:Start()
    -- 武将装备宝物信息
    EquipmentMgr.equipCtrl = require("src.app.equipment.ctrl.EquipCtrl").new()
    EquipmentMgr.equipCtrl:Start()
    EquipmentMgr.treasureInfoCtrl = require("src.app.equipment.ctrl.TreasureInfoCtrl").new()
    EquipmentMgr.treasureInfoCtrl:Start()
    EquipmentMgr.equipStrengthCtrl = require("src.app.equipment.ctrl.EquipStrengthCtrl").new()
    EquipmentMgr.equipStrengthCtrl:Start()
    EquipmentMgr.treasureCastingCtrl = require("src.app.equipment.ctrl.TreasureCastingCtrl").new()
    EquipmentMgr.treasureCastingCtrl:Start()
    EquipmentMgr.gemListCtrl = require("src.app.gem.ctrl.GemListCtrl").new()
    EquipmentMgr.gemListCtrl:Start()

    EquipmentMgr.ShowEquipView(hero_vid, equip_pos, tab_idx, show_master, isFromHero)
    GuideMgr.CheckShow()

    if ValueModify.GetValue(ValueModify.type.player_lv) <= 25 then
        if not equip_pos or (equip_pos ~= 5 or equip_pos ~= 6) then
            MessageInfo.ShowMsgTips("equipment_can_recycle_tips", cc.pMul(cc.p(984, 594), wolf.SystemData:GetScaleMin()))
        else
            MessageInfo.ShowMsgTips("treasure_can_recycle_tips", cc.pMul(cc.p(984, 594), wolf.SystemData:GetScaleMin()))
        end
    end
end

function EquipmentMgr.Over()
    if EquipmentMgr.eqiupView then
        EquipmentMgr.eqiupView:Over()
        EquipmentMgr.heroCtrl:Over()
        EquipmentMgr.equipCtrl:Over()
        EquipmentMgr.treasureInfoCtrl:Over()
        EquipmentMgr.treasureCastingCtrl:Over()
        EquipmentMgr.equipStrengthCtrl:Over()
        EquipmentMgr.equipTopCtrl:Over()
        EquipmentMgr.gemListCtrl:Over()
    end
    if EquipmentMgr.layout_root then
        wolf.UnitUIMgr:GetInstance():RemoveUI(EquipmentMgr.layout_root)
    end
    if EquipmentMgr.armyChainID then
        Network.Remove_B(EquipmentMgr.armyChainID)
    end
    TipsMgr.RemoveAllActions()
    EquipmentMgr.Alloc()
end

function EquipmentMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/equipment.layout")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/equip_top.layout")
    EquipmentMgr.Alloc()
end

function EquipmentMgr.ForbidTouch()
    if EquipmentMgr.ui_forbid then
        EquipmentMgr.ui_forbid:Show()
    end
end

function EquipmentMgr.ActiveTouch()
    if EquipmentMgr.ui_forbid then
        EquipmentMgr.ui_forbid:Hide()
    end
end

function EquipmentMgr.ShowEquipView(hero_vid, equip_pos, tab_idx, show_master, isFromHero)
    EquipmentMgr.eqiupView = require("src.app.equipment.view.EquipmentView").new(EquipmentMgr.ui_equip)
    EquipmentMgr.eqiupView:Start(hero_vid, equip_pos, tab_idx, show_master, isFromHero)
    UITitle.SetTitle("EquipmentMgr", "equipment.layout", 0, "title_yangcheng")
end


function EquipmentMgr.GetTreasureUpMaterials(bagVid, up_type, callback)
    local function Recv(evt_data)
        local materials_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == materials_data.state then
            EquipmentMgr.materials_list = NEquipmentData.FilterAddList(materials_data.data.materials, "heroVid")
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("treasure@getMaterials", {vid = bagVid, type = up_type}, Recv)
end

function EquipmentMgr.GetTreasureExchangeList(hero_vid, equip_pos, callback)
    EquipmentMgr.exchange_list = {}
    local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
    local function Recv(evt_data)
        local equip_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_data.state then
            if #(equip_data.data.treasureList) == 0 then
                MessageInfo.ShowMsgError("equip_none_treasure_exchange")
            else
                for _, v in ipairs(equip_data.data.treasureList) do
                    EquipmentMgr.exchange_list[v.bagVid] = v
                end
                -- PageMgr.OpenView("src.app.equipment.view.TreasureExchangeView", Common.Pack(hero_vid, equip_pos, equip_data.data.treasureList,
                --     function(bagVid)
                --         callback(bagVid)
                --     end))
                PageMgr.OpenView("src.app.equipment.view.TreasureSelectView", Common.Pack(
                    "equip_select_treasure_add", 
                    "bag_item_equip",
                    equip_data.data.treasureList,
                    1,
                    nil,
                    callback))
            end
        end
    end
    Network.Send_A("treasure@getCanExchangeList", {vid = equip_def.bagVid}, Recv)
end

function EquipmentMgr.TreasureUpLv(hero_vid, bagVid, t_bagVid, t_itemId, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local function Recv(evt_data)
        local equip_info = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_info.state then
            local treasureDef = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(bagVid)
            if not treasureDef then return end

            EquipmentMgr.treasureInfoCtrl:SetChainLimit(equip_info.restraint)
            local isMasterAchive = equip_info.data.strLv > treasureDef.strLv
            treasureDef:SetData(equip_info.data)
            for _, itemId in ipairs(t_itemId) do
                local hasNum = EquipmentMgr.treasureInfoCtrl:GetHasNumByItemId(itemId)
                EquipmentMgr.treasureInfoCtrl:SetHasNumByItemId(itemId, hasNum-1)
            end
            --
            if isMasterAchive then
                for _, pos in ipairs({5, 6}) do
                    local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, pos)
                    if equipDef.bagVid ~= bagVid then
                        EquipmentMgr.treasureInfoCtrl:SetCommonLv(equipDef.bagVid, EquipmentMgr.MASTER_TYPE.TreasureStrength, equip_info.data.strLv)
                    end
                end
            end

            if callback then
                callback(isMasterAchive)
            end
        end
    end
    Network.Send_A("treasure@upLv", {vid = bagVid, choice = table.concat(t_bagVid, ","), heroVid = hero_vid}, Recv)
end

function EquipmentMgr.TreasureExchange(hero_vid, preVid, aftVid, callback)    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            EquipmentMgr.eqiupView:UpdateHeroAttr()
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("treasure@exchange", {beforeVid = preVid, afterVid = aftVid}, Recv)
end

function EquipmentMgr.TreasureUpStar(hero_vid, bagVid, tItem_id, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local function Recv(evt_data)
        local equip_info = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_info.state then  
            local preData = {}
            local treasureDef = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(bagVid)
            preData = clone(treasureDef)
            if not treasureDef then return end

            treasureDef:SetData(equip_info.data)
            EquipmentMgr.treasureInfoCtrl:SetHasNumByItemId(treasureDef.itemId, treasureDef.hasNum)
            EquipmentMgr.eqiupView:UpdateHeroAttr()
            if callback then
                callback(preData.current, preData.next)
            end
        end
    end
    -- test 
    local inherit_id = id
    Network.Send_A("treasure@upStar", {vid = bagVid, choice = table.concat(tItem_id, ","), inherit = inherit_id, heroVid = hero_vid}, Recv)
end

-- 宝物精炼
function EquipmentMgr.TreasureUpRefine(hero_vid, bagVid, selectVids, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local function Recv(evt_data)
        local equip_info = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_info.state then  
            local preData = {}
            local treasureDef = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(bagVid)
            preData = clone(treasureDef)
            if not treasureDef then return end
            --
            for _, pos in ipairs({5, 6}) do
                local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, pos)
                if equipDef.bagVid ~= bagVid then
                    EquipmentMgr.treasureInfoCtrl:SetCommonLv(equipDef.bagVid, EquipmentMgr.MASTER_TYPE.TreasureRefine, equip_info.data.strAwakeLv)
                end
            end

            treasureDef:SetData(equip_info.data)
            EquipmentMgr.treasureInfoCtrl:SetHasItemsCnt(bagVid)
            EquipmentMgr.eqiupView:UpdateHeroAttr()
            if callback then
                callback(preData.current, preData.next)
            end
        end
    end
    Network.Send_A("treasure@upStar", {vid = bagVid, heroVid = hero_vid, bagVids = table.concat(selectVids, ",")}, Recv)
end

-- 宝物觉醒
function EquipmentMgr.TreasureAwaken(hero_vid, bagVid, selectVids, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local function Recv(evt_data)
        local equip_info = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_info.state then  
            local preData = {}
            local treasureDef = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(bagVid)
            preData = clone(treasureDef)
            if not treasureDef then return end
            treasureDef:SetData(equip_info.data)
            EquipmentMgr.treasureInfoCtrl:SetHasItemsCnt(bagVid)
            EquipmentMgr.treasureInfoCtrl:SetHasItemsCnt(bagVid)
            if callback then
                callback(preData.current, treasureDef.current)
            end
        end
    end
    Network.Send_A("treasure@awaken", {vid = bagVid, heroVid = hero_vid, bagVids = table.concat(selectVids, ",")}, Recv)
end

-- 宝物觉醒
function EquipmentMgr.TreasureCasting(hero_vid, bagVid, lv, forgeSerial, selectVids, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

            EquipmentMgr.treasureInfoCtrl:ResetTreasureInfo(recv_data.data)

            local castingDef = EquipmentMgr.treasureCastingCtrl:GetCastingDef(bagVid, lv)
            if not castingDef then return end
            local curAttrDef = nil
            if forgeSerial < 9 then
                curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(bagVid, lv, forgeSerial+1)
            else
                curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(bagVid, lv, forgeSerial)
            end
            local jldCnt = EquipmentMgr.treasureCastingCtrl:GetRefineDanCtn()
            EquipmentMgr.treasureCastingCtrl:SetRefineDanCtn(jldCnt - curAttrDef.cost[1].num)
            EquipmentMgr.treasureInfoCtrl:SetRefineDanCtn(jldCnt - curAttrDef.cost[1].num)
            EquipmentMgr.treasureCastingCtrl:SetRefineDanCtn(recv_data.data.awakenHasItems[1].num)
            EquipmentMgr.treasureInfoCtrl:SetRefineDanCtn(recv_data.data.awakenHasItems[1].num)
            if castingDef.currentSerial < 9 then
                castingDef.currentSerial = castingDef.currentSerial + 1
            else
                -- if castingDef.currentLevel < EquipmentMgr.TREASURE_MAX_CASTING_LV then
                --     castingDef.currentLevel = castingDef.currentLevel + 1
                -- end
            end
            EquipmentMgr.treasureCastingCtrl:SetForgeLv(bagVid, recv_data.data.forgeLevel, recv_data.data.forgeSerial)
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("treasure@forge", {vid = bagVid, heroVid = hero_vid, bagVids = table.concat(selectVids, ",")}, Recv)
end

-- 宝物精炼同品质宝物材料
function EquipmentMgr.GetTreasureRefineMaterials(vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback(recv_data.data.treasureList)
            end
        end
    end
    Network.Send_A("treasure@getSameQuality", {bagVid = vid}, Recv)
end

function EquipmentMgr.LoadEquip(hero_vid, equip_pos, bagVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            for pos, equip_info in pairs(recv_data.data.equip) do
                local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, tonumber(pos))
                if not equipDef then return end
                if tonumber(pos) == equip_pos then
                    -- 同名宝物数量加1
                    if equipDef.current and (equipDef.current.star == 0 and equipDef.current.lv == 1) then
                        local hasNum = EquipmentMgr.treasureInfoCtrl:GetHasNumByItemId(equipDef.itemId)
                        EquipmentMgr.treasureInfoCtrl:SetHasNumByItemId(equipDef.itemId, hasNum+1)
                    end                     
                end
                equipDef:SetData(equip_info)
                if tonumber(pos) == equip_pos then
                    -- 同名宝物数量减1
                    if equipDef.current.star == 0 and equipDef.current.lv == 1 then
                        local hasNum = EquipmentMgr.treasureInfoCtrl:GetHasNumByItemId(equipDef.itemId)
                        EquipmentMgr.treasureInfoCtrl:SetHasNumByItemId(equipDef.itemId, hasNum-1)
                    end                     
                end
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


function EquipmentMgr.GetEquipmentInfo(hero_vid, equip_pos, info_type, callback)
    if EquipmentMgr.equipment_info[hero_vid] and EquipmentMgr.equipment_info[hero_vid][equip_pos] and EquipmentMgr.equipment_info[hero_vid][equip_pos][info_type] then
        EquipmentMgr.equipment_strength_info = EquipmentMgr.equipment_info[hero_vid][equip_pos][info_type]
        if callback then
            callback(hero_vid, equip_pos)
        end
        return
    end
    local attr = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
    if attr and attr.heroVid then
        local id = attr.bagVid

        local function Recv(evt_data)
            local equipment_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == equipment_data.state then           
                EquipmentMgr.equipment_strength_info = equipment_data.data
                EquipmentMgr.equip_s_master_lv = equipment_data.data.strLv
                EquipmentMgr.equip_a_master_lv = equipment_data.data.strLv
                if not EquipmentMgr.equipment_info[hero_vid] then
                    EquipmentMgr.equipment_info[hero_vid] = {}
                end
                if not EquipmentMgr.equipment_info[hero_vid][equip_pos] then
                    EquipmentMgr.equipment_info[hero_vid][equip_pos] = {}
                end
                EquipmentMgr.equipment_info[hero_vid][equip_pos][info_type] = equipment_data.data

                if callback then
                    callback(hero_vid, equip_pos)
                end
            end
        end
        Network.Send_A("equip@getInfo", {vid = id, type = info_type}, Recv)
    else
        EquipmentMgr.equipment_strength_info = nil
        if callback then
            callback(hero_vid, equip_pos)
        end
    end
end

function EquipmentMgr.EquipmentUpLv(hero_vid, equip_pos, times, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local id = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos).bagVid
    local function Recv(evt_data)
        local equip_info = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_info.state then
            EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Awake)
            EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Merge)
            EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Refine)

            local strengthDef = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Strength)
            
            local attr_growth = {} -- 属性变化量
            if equip_info.data.current.attr.maxHp then
                attr_growth.maxHp = math.ceil(equip_info.data.current.attr.maxHp - strengthDef.current.attr.maxHp)
            end
            if equip_info.data.current.attr.att then
                attr_growth.att = math.ceil(equip_info.data.current.attr.att - strengthDef.current.attr.att)
            end
            if equip_info.data.current.attr.def then
                attr_growth.def = math.ceil(equip_info.data.current.attr.def - strengthDef.current.attr.def)
            end
            attr_growth.lv = equip_info.data.current.lv - strengthDef.current.lv
            --
            local strLv = EquipmentMgr.equipStrengthCtrl:GetMasterLv(hero_vid, equip_info.data.strType-1)
            local isMasterAchive = equip_info.data.strLv > strLv
            EquipmentMgr.equipStrengthCtrl:SetMasterLv(hero_vid, equip_info.data.strType-1, equip_info.data.strLv)
            strengthDef:SetData(equip_info.data)
            if callback then
                callback(attr_growth, isMasterAchive)
            end
        end
    end
    Network.Send_A("equip@upLv", {vid = id, times = times, heroVid = hero_vid}, Recv)
end

-- 精炼升阶
function EquipmentMgr.EquipmentUpRefine(hero_vid, equip_pos, item_id, use_num, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local id = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos).bagVid
    local function Recv(evt_data)
        local equip_info = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_info.state then
            if equip_info.expCoeffi then -- 升级成功
                EquipmentMgr.equipStrengthCtrl:SetRefineAttr(id, equip_info)
                EquipmentMgr.eqiupView:UpdateHeroAttr()

                EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Strength)
                EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Merge)

                EquipmentMgr.equipStrengthCtrl:SetMasterLv(hero_vid, equip_info.data.strType-1, equip_info.data.strLv)
                local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
                equip_def.current = equip_info.data.current
                EquipmentMgr.eqiupView:UpdateEquipItems()
                if callback then
                    callback()
                end
            end
        end
    end
    Network.Send_A("equip@jinglian", {vid = id, itemId = item_id, heroVid = hero_vid, num = use_num}, Recv)
end

function EquipmentMgr.EquipmentUpStar(hero_vid, equip_pos, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    local id = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos).bagVid
    local function Recv(evt_data)
        local equip_info = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_info.state then

            local awakeDef = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Awake)
            local preData = {}
            preData = clone(awakeDef)
            awakeDef:SetData(equip_info.data)

            EquipmentMgr.equipStrengthCtrl:ResetAwakeStoneCnt(equip_info.data.hasNum)
            EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Strength)
            EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Merge)
            EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Refine)

            EquipmentMgr.eqiupView:UpdateHeroAttr()
            if callback then
                callback(preData.current, preData.next)
            end
        end
    end
    Network.Send_A("equip@upStar", {vid = id, heroVid = hero_vid}, Recv)
end

function EquipmentMgr.EquipmentMerge(hero_vid, equip_pos, callback)
    -- 记录当前玩家战力
    EquipmentMgr.FightPower = ValueModify.GetValue(ValueModify.type.player_fight)
    --
    --print( "EquipmentMgr.EquipmentMerge --------------------------------------" )
    --print( "hero_vid == " .. hero_vid )
    --print( "equip_pos == " .. equip_pos  )
    --print( EquipmentMgr.equipCtrl )
    if nil == EquipmentMgr.equipCtrl then --kzp 原先  EquipmentMgr.equipCtrl 为nil  报错，现在重新创建一个
        EquipmentMgr.equipCtrl = require("src.app.equipment.ctrl.EquipCtrl").new()
        EquipmentMgr.equipCtrl:Start()

        print( "EquipmentMgr.equipCtrl == nil -------------------" )
    end

    
    local id = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos).bagVid
    local function Recv(evt_data)
        local equip_info = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == equip_info.state then

            local mergeDef = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Merge)
            EquipmentMgr.equipStrengthCtrl:ResetMergeMaterialCnt(hero_vid, equip_pos, nil, true)

            local preData = {}
            preData = clone(mergeDef)
            mergeDef:SetData(equip_info.data)
            EquipmentMgr.equipStrengthCtrl:ResetMergeMaterialCnt(hero_vid, equip_pos, equip_info.data.hasNum)
            EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Strength)
            EquipmentMgr.equipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Awake)
            EquipmentMgr.gemListCtrl:ResetGemList(id)
            EquipmentMgr.eqiupView:UpdateHeroAttr()
            if callback then
                callback(preData.current, preData.next)
            end
        end
    end
    Network.Send_A("equip@synthesis", {vid = id, heroVid = hero_vid}, Recv)
end

function EquipmentMgr.GetEquipMaster(hero_vid, master_type, callback)
    if EquipmentMgr.equip_master[master_type] then
        if callback then
            callback()
        end
    else
        local function Recv(evt_data)
            local equip_master = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == equip_master.state then       
                EquipmentMgr.equip_master[master_type] = equip_master.data
                if callback then
                    callback()
                end
            end
        end
        Network.Send_A("equip@getMaster", {vid = hero_vid, type = master_type}, Recv)
    end
end

function EquipmentMgr.GetEquipChainLv(chain_type, callback)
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
    EquipmentMgr.armyChainID = Network.Send_B("equip@getArmyChainLv", {type = chain_type}, Recv)
end

function EquipmentMgr.StrengthMasterFinish(data)
    local t_title_txt = {"equip_strength_master_achive", "equipment_refine_master_achive", "equip_awake_master_achive"}
    local title_txt = ""
    if EquipmentMgr.MASTER_TYPE.EquipStrength == data.type-1 or EquipmentMgr.MASTER_TYPE.TreasureStrength == data.type-1 then
        title_txt = t_title_txt[1]
    elseif EquipmentMgr.MASTER_TYPE.EquipRefine == data.type-1 or EquipmentMgr.MASTER_TYPE.TreasureAwake == data.type-1 then
        title_txt = t_title_txt[2]
    else
        title_txt = t_title_txt[3]
    end
    local lv_str = string.format(Utils.GetString("hero_avatar_lv"), data.nextLv)
    local _tattr = string.split(data.newAddInfo, ";")
    local attr_list = {}
    for _, attribute_info in ipairs(_tattr) do
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attribute_info)
        attr_list[attribute_def.attribute_type] = attribute_def:GetValueString(true)
    end
    local _t_tips = {
        title = title_txt,
        sub_title = Utils.GenerateHtmlStr({"equip_master", "new_common", 30}, {lv_str, "new_ts2", 30}),
        fightPower = data.fightPower,
        fp_add = data.fightPower - EquipmentMgr.FightPower,
        attrs = attr_list,
        TipsType = 2,
        sp_disapear = true,
        sp_target_pos = cc.p(710, 700),
        callback = function()
            if EquipmentMgr.eqiupView then
                EquipmentMgr.eqiupView:ShowMasterChn(data.type-1, data.nextLv)
            end
        end
    }
    TipsMgr.AddTips(_t_tips)
end

function EquipmentMgr.RecvArmyChain(data)
    local current = data.achieve[1]
    local t_txt = {"hero_armys_chain_quality_achive", "hero_armys_chain_refine_achive", "hero_armys_chain_quality_achive",
                    "hero_armys_chain_tupo_achive", "hero_armys_chain_strength_achive"}

    local _t_tips = {
        title = t_txt[current.type],
        sub_title = Utils.GenerateHtmlStr({"hero_armys_chain", "new_common", 30}, {current.lv, "new_ts2", 30}),
        fightPower = data.fightPower,
        fp_add = data.fightPower - EquipmentMgr.FightPower,
        attrs = current.attr,
        TipsType = 2,
        sp_disapear = true,
        sp_target_pos = cc.p(1260, 700),
        callback = function()
            if EquipmentMgr.eqiupView then
                EquipmentMgr.eqiupView:ShowChainChn(current.type)
            end
        end
    }
    --
    if current.type ~= ChainMgr.chainTypes.GENERALS_QULITY and current.type ~= ChainMgr.chainTypes.OFFICIAL_LEVEL then
        TipsMgr.AddTips(_t_tips)
    end
end

function EquipmentMgr.JumpArmyChain(chain_type)
    PageMgr.OpenMgr("ChainMgr", Common.Pack(chain_type))
end

function EquipmentMgr.IsArmyChainOpened()
    if EquipmentMgr.heroCtrl:GetHerosArmyCnt() < 9 then
        MessageInfo.ShowMsgError("hero_armys_chain_opened_condition")
    end
    return UnLockMgr.GetUnLockState(UnLock.CHAIN) and EquipmentMgr.heroCtrl:GetHerosArmyCnt() >= 9
end


--引导:获取装备1的按钮
function EquipmentMgr.GetEquip1Btn()
    return EquipmentMgr.equip1btn 
end

function EquipmentMgr.SetEquip1Btn(btn)
    EquipmentMgr.equip1btn = btn
end

--装备合成Btn
function EquipmentMgr.GetCompsBtn()
    return PageMgr.GetCurPage().super:GetConfirmBtn()
end

--装备合成的Tab
function EquipmentMgr.GetEquipTabBtn(index)
    return EquipmentMgr.eqiupView:GetEquipTabBtn(index)
end

--宝物的Tab
function EquipmentMgr.GetTreasureTabBtn(index)
    return EquipmentMgr.eqiupView:GetTreasureTabBtn(index)
end

--获取选中项信息
--return：{heroVid, bagVid, isEquip}
function EquipmentMgr.GetSelectInfo()
    if EquipmentMgr.eqiupView then
        return EquipmentMgr.eqiupView:GetArgs()
    else
        print("error:GetSelectInfo nil")
    end
end

function EquipmentMgr.UpdateHeroRp()
    if EquipmentMgr.eqiupView then
        local herovid = EquipmentMgr.GetSelectInfo()
        EquipmentMgr.eqiupView.hero_vid = 0
        EquipmentMgr.eqiupView:_SelectHero(herovid)
    end
end

function EquipmentMgr.UpdateEquipItems()
    if EquipmentMgr.eqiupView then
        EquipmentMgr.eqiupView:UpdateEquipItems()
    end
end

