local EquipStrengthCtrl = class("EquipStrengthCtrl")

function EquipStrengthCtrl:ctor()
    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.equip_pos = EquipmentMgr.EQUIP_POS_NONE
	self.bagVid = -1
	self.info_type = -1

    self.chain_top_limit = 0  -- 装备精炼全年连锁限制

    self.awake_stone_cnt = 0    -- 觉醒石数量
    self.merge_material_cnt = {} -- 合成材料数量
    self.refineRatio = {1, 1, 1, 1, 1, 1} -- 精炼升阶系数
    self.weaponList = {} -- 神兵技能列表

    self.strength_master_lv = {}  -- 强化大师等级
    self.refine_master_lv = {}    -- 精炼大师等级

	self.strength_info = {}     -- 装备强化信息
    self.refine_info = {}       -- 装备精炼信息
    self.awake_info = {}        -- 装备觉醒信息
    self.merge_info = {}        -- 装备合成信息
end

function EquipStrengthCtrl:Start()
    local function Response(args)
    	self.hero_vid = args[1]
        self.equip_pos = args[2]
    	self.info_type = args[3]
        self.bagVid = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos).bagVid
    	self:ResponseEquipStrengthInfo(self.bagVid, self.info_type)
    end
    DoEvent.AddListenEvent(Evt.Evt_Equip_Strength_Info, Response)
end

function EquipStrengthCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Equip_Strength_Info)
end

function EquipStrengthCtrl:ResponseEquipStrengthInfo(bagVid, info_type)
    local equip_info = self:GetEquipStrengthByVid(self.hero_vid, self.equip_pos, info_type)
	if not equip_info then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
            	self:SetEquipData(recv_data, bagVid, info_type)
            	DoEvent.ResponseEvent(Evt.Evt_Equip_Strength_Info, {self.hero_vid, self.equip_pos})
            else
                DoEvent.ResponseEvent(Evt.Evt_Equip_Strength_Info)
            end
        end
        Network.Send_A("equip@getInfo", {vid = bagVid, type = info_type}, Recv)
	else
		DoEvent.ResponseEvent(Evt.Evt_Equip_Strength_Info, {self.hero_vid, self.equip_pos})
	end
end

function EquipStrengthCtrl:SetEquipData(recv_data, bagVid, info_type)
    if EquipmentMgr.E_TAB_INDEX.Strength == info_type then
        local strengthDef = require("src.app.equipment.data.EquipStrengthData").new()
        strengthDef:SetData(recv_data.data)
        self.strength_info[bagVid] = {}
        self.strength_info[bagVid] = strengthDef
        self:SetMasterLv(self.hero_vid, recv_data.data.strType-1, recv_data.data.strLv)
    elseif EquipmentMgr.E_TAB_INDEX.Awake == info_type then  -- 删
        local awakeDef = require("src.app.equipment.data.EquipAwakeData").new()
        awakeDef:SetData(recv_data.data)
        self.awake_info[bagVid] = {}
        self.awake_info[bagVid] = awakeDef
        if recv_data.data.current.star < EquipmentMgr.MAX_STAR then
            self.awake_stone_cnt = recv_data.data.hasNum
        end
    elseif EquipmentMgr.E_TAB_INDEX.Refine == info_type then
        self:SetRefineAttr(bagVid, recv_data)
        self:SetRefineMaterial(recv_data.data.costs)
        self:SetRefineWeapon(bagVid, recv_data.shenB)
        self.refineRatio = string.split(recv_data.expCoeffi, ";")
        --
        table.walk(self.refineRatio, function(v, k) self.refineRatio[k] = tonumber(v) end)
        self:SetMasterLv(self.hero_vid, recv_data.data.strType-1, recv_data.data.strLv)
    elseif EquipmentMgr.E_TAB_INDEX.Merge == info_type then
        local mergeDef = require("src.app.equipment.data.EquipMergeData").new()
        mergeDef:SetData(recv_data.data)
        self.merge_info[bagVid] = {}
        self.merge_info[bagVid] = mergeDef
        if recv_data.data.costs[1] then
            local itemId = recv_data.data.costs[1].itemId
            self.merge_material_cnt[itemId] = recv_data.data.hasNum
        end
    end
end

function EquipStrengthCtrl:SetMasterLv(hero_vid, master_type, master_lv)
    if master_type == EquipmentMgr.MASTER_TYPE then
        self.strength_master_lv[hero_vid] = master_lv
    else
        self.refine_master_lv[hero_vid] = master_lv
    end
end

function EquipStrengthCtrl:GetMasterLv(hero_vid, master_type)
    if master_type == EquipmentMgr.MASTER_TYPE then
        return self.strength_master_lv[hero_vid] or 0
    else
        return self.refine_master_lv[hero_vid] or 0
    end    
end

-------------------------------------------refine stl-----------------------------------------------

function EquipStrengthCtrl:SetRefineAttr(bagVid, recv_data)
    local refineDef = self.refine_info[bagVid]
    if not refineDef then
        refineDef = require("src.app.equipment.data.EquipRefineData").new()
        self.refine_info[bagVid] = {}
        self.refine_info[bagVid] = refineDef
    end
    refineDef:SetData(recv_data.data)
    self:SetRefineChainLimit(recv_data.restraint)
end

-- 精炼卷轴材料
function EquipStrengthCtrl:SetRefineMaterial(material_list)
    self.refine_info.material_list = {}
    for k, v in ipairs(material_list) do
        local materialDef = self.refine_info.material_list[k]
        if not materialDef then
            materialDef = require("src.app.equipment.data.RefineMaterialData").new()
            table.insert(self.refine_info.material_list, materialDef)
        end
        materialDef:SetData(v)
    end
end

-- 神兵介绍
function EquipStrengthCtrl:SetRefineWeapon(bagVid, w_list)
    local weapon_list = self.weaponList[bagVid]
    if not weapon_list then
        self.weaponList[bagVid] = {}
        for k, v in ipairs(w_list) do
            local weaponDef = require("src.app.equipment.data.EquipRefineWeapon").new()
            weaponDef:SetData(v)
            table.insert(self.weaponList[bagVid], weaponDef)
        end
    else
        for k, v in ipairs(w_list) do
            local weaponDef = weapon_list[k]
            if not weaponDef then
                weaponDef = require("src.app.equipment.data.EquipRefineWeapon").new()
                table.insert(weapon_list, weaponDef)
            end
            weaponDef:SetData(v)
        end
    end
end

function EquipStrengthCtrl:GetRefineMaterial()
    return self.refine_info.material_list
end

function EquipStrengthCtrl:GetRefineRatio()
    return self.refineRatio
end

function EquipStrengthCtrl:GetRefineWeapon(bagVid)
    return self.weaponList[bagVid]
end

function EquipStrengthCtrl:GetRefineWeaponLv(bagVid, refineLv)
    for _, def in ipairs(self.weaponList[bagVid]) do
        if def.jlLv == refineLv then
            return def
        end
    end
end

function EquipStrengthCtrl:IsWeaponReach(bagVid, refineLv)
    local weaponDef = self:GetRefineWeapon(bagVid)
    for _, v in ipairs(weaponDef) do
        if refineLv == v.jlLv then
            return true
        end
    end
    return false
end

function EquipStrengthCtrl:SetRefineChainLimit(limit)
    self.chain_top_limit = limit or 0
end

function EquipStrengthCtrl:GetRefineChainLimit()
    return self.chain_top_limit
end

function EquipStrengthCtrl:CanRefine(bagVid)
    local refineDef = self.refine_info[bagVid]
    if self.chain_top_limit == 0 then
        return true
    else
        return refineDef.current.jlLv < self.chain_top_limit
    end
end

---------------------------------------------refine end---------------------------------------------

function EquipStrengthCtrl:GetEquipStrengthByVid(hero_vid, equip_pos, info_type)
    local bagVid = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos).bagVid
    if EquipmentMgr.E_TAB_INDEX.Strength == info_type then
        return self.strength_info[bagVid]
    elseif EquipmentMgr.E_TAB_INDEX.Awake == info_type then
        return self.awake_info[bagVid]
    elseif EquipmentMgr.E_TAB_INDEX.Refine == info_type then
        return self.refine_info[bagVid]
    elseif EquipmentMgr.E_TAB_INDEX.Merge == info_type then
        return self.merge_info[bagVid]
    end
end

function EquipStrengthCtrl:GetAwakeStoneCnt()
    return self.awake_stone_cnt
end

function EquipStrengthCtrl:ResetAwakeStoneCnt(num)
    self.awake_stone_cnt = num
end

function EquipStrengthCtrl:GetMergeMaterialCnt(hero_vid, equip_pos)
    local bagVid = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos).bagVid
    if self.merge_info[bagVid].costs[1] then
        local itemId = self.merge_info[bagVid].costs[1].itemId
        return self.merge_material_cnt[itemId] or 0
    else
        return 0
    end
end

function EquipStrengthCtrl:ResetMergeMaterialCnt(hero_vid, equip_pos, num, reset)
    local bagVid = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos).bagVid
    local material_cost = self.merge_info[bagVid].costs[1]
    if material_cost then
        local itemId = material_cost.itemId
        if self.merge_material_cnt[itemId] and true == reset then
            self.merge_material_cnt[itemId] = self.merge_material_cnt[itemId] - material_cost.num
        else
            self.merge_material_cnt[itemId] = num
        end
    end
end

function EquipStrengthCtrl:ResetEquipStrenghtData(hero_vid, equip_pos, info_type)
    local bagVid = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos).bagVid
    if EquipmentMgr.E_TAB_INDEX.Strength == info_type then
        self.strength_info[bagVid] = nil
    elseif EquipmentMgr.E_TAB_INDEX.Awake == info_type then
        self.awake_info[bagVid] = nil
    elseif EquipmentMgr.E_TAB_INDEX.Merge == info_type then
        self.merge_info[bagVid] = nil
    elseif EquipmentMgr.E_TAB_INDEX.Refine == info_type then
        self.refine_info[bagVid] = nil
    end
end

return EquipStrengthCtrl