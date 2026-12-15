local BagCtrl = class("BagCtrl")

function BagCtrl:ctor()
    self.bagInfo = {}
    self.newItemCount = {
        [BagMgr.TabType.Type_Consumble] = 0,
        [BagMgr.TabType.Type_Equipment] = 0,
        [BagMgr.TabType.Type_Material] =  0,
        [BagMgr.TabType.Type_Chip] = 0,
        [BagMgr.TabType.Type_Deco] = 0,
        [BagMgr.TabType.Type_Gem] = 0,
        [BagMgr.TabType.Type_UnKnown] = 0,        
    }

    self.bagArray = {
        [BagMgr.TabType.Type_All] = {},
        [BagMgr.TabType.Type_Consumble] = {},   -- 消耗品（经验卷轴、宝箱）
        [BagMgr.TabType.Type_Equipment] = {},   -- 装备(装备、宝物)
        [BagMgr.TabType.Type_Material] = {},    -- 材料
        [BagMgr.TabType.Type_Chip] = {},        -- 碎片
        [BagMgr.TabType.Type_Deco] = {},
        [BagMgr.TabType.Type_Gem] = {},
        [BagMgr.TabType.Type_UnKnown] = {},        -- 未知
    }

    -- 宝物合成需要碎片数
    self._tNeed = Config.GetDataWithId("item_transfer", "item_id")
end

function BagCtrl:Start()
    local function Response(tab_idx)
        self:ResponseBagInfo(tab_idx)
    end
    DoEvent.AddListenEvent(Evt.Evt_BagView_Info, Response)
end

function BagCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_BagView_Info)
end

function BagCtrl:ResponseBagInfo(tab_idx)
    if #self.bagArray[BagMgr.TabType.Type_All] == 0 then
        self:ResetBagItemNum()
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.bagInfo = require("src.app.bag.data.BagData").new(recv_data.data)
                table.sort(self.bagInfo.itemList, function(a, b)
                    return a.quality > b.quality
                end)
                self.bagArray[BagMgr.TabType.Type_All] = self.bagInfo.itemList
                for _, item_data in pairs(self.bagArray[SanItemType.TYPE_ALL]) do
                    if item_data.type == SanItemType.TYPE_EQUIPMENT or item_data.type == SanItemType.TYPE_TREASURE then
                        -- 装备
                        table.insert(self.bagArray[BagMgr.TabType.Type_Equipment], item_data)
                    elseif item_data.type == SanItemType.TYPE_MATERIAL
                        or item_data.type == SanItemType.TYPE_EQUIPMENT_MATERIAL
                        or item_data.type == SanItemType.TYPE_DIVINE_WEAPON_CHIP 
                        or item_data.type == SanItemType.TYPE_HEROSTAR then
                        -- 材料
                        table.insert(self.bagArray[BagMgr.TabType.Type_Material], item_data)
                    elseif item_data.type == SanItemType.TYPE_CONSUMABLE or
                        item_data.type == SanItemType.TYPE_CHEST or
                        item_data.type == SanItemType.TYPE_VIPCARD or
                        item_data.type == SanItemType.TYPE_PHANTOM or
                        item_data.type == SanItemType.TYPE_DECO_ESSENCE then
                        -- 消耗品
                        table.insert(self.bagArray[BagMgr.TabType.Type_Consumble], item_data)
                    elseif item_data.type == SanItemType.TYPE_CHIP or
                        item_data.type == SanItemType.TYPE_TREASURE_CHIP or
                        item_data.type == SanItemType.TYPE_CHIP_CHARIOT or
                        item_data.type == SanItemType.TYPE_CHIP_HEROSTAR or
                        item_data.type == SanItemType.TYPE_DECO_CHIP then
                        -- 碎片
                        table.insert(self.bagArray[BagMgr.TabType.Type_Chip], item_data)
                    elseif item_data.type == SanItemType.TYPE_SUIT or
                        item_data.type == SanItemType.TYPE_EXP_SUIT then
                        table.insert(self.bagArray[BagMgr.TabType.Type_Deco], item_data)
                    elseif item_data.type == SanItemType.TYPE_GEM then
                        table.insert(self.bagArray[BagMgr.TabType.Type_Gem], item_data)                        
                    elseif  item_data.type == SanItemType.TYPE_DYN_CHEST or item_data.type == SanItemType.TYPE_VIP_CHEST or item_data.type == SanItemType.TYPE_DYN_RANDOM_CHEST then
                        table.insert(self.bagArray[BagMgr.TabType.Type_UnKnown], item_data)
                    end

                    -- 暂时不能
                    item_data.isNew = false
                    if item_data.isNew then
                        self:SetNewItemNum(item_data.type, 1)
                    end
                    item_data.canMerge = false
                end
                local list = {}
                table.mergeArray(list, self.bagArray[BagMgr.TabType.Type_UnKnown])
                local _tCanMerge, _tNodeMerge = self:DiverseTreasureChip()
                table.mergeArray(list, _tCanMerge)
                table.mergeArray(list, self.bagArray[BagMgr.TabType.Type_Consumble])
                table.mergeArray(list, self.bagArray[BagMgr.TabType.Type_Equipment])
                table.mergeArray(list, self.bagArray[BagMgr.TabType.Type_Deco])
                table.mergeArray(list, self.bagArray[BagMgr.TabType.Type_Gem])
                table.mergeArray(list, self.bagArray[BagMgr.TabType.Type_Material])
                table.mergeArray(list, _tNodeMerge)
                table.mergeArray(self.bagArray[BagMgr.TabType.Type_Equipment], self.bagArray[BagMgr.TabType.Type_UnKnown])
                self.bagArray[BagMgr.TabType.Type_All] = list
                self.bagArray[BagMgr.TabType.Type_Chip] = table.mergeArray(_tCanMerge, _tNodeMerge)
                DoEvent.ResponseEvent(Evt.Evt_BagView_Info, self.bagArray[tab_idx])

            else  
                DoEvent.ResponseEvent(Evt.Evt_BagView_Info)
            end
        end
        Network.Send_A("getBagInfo", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_BagView_Info, self.bagArray[tab_idx])
    end
end

-- 可合成/不可合成宝物区分开
function BagCtrl:DiverseTreasureChip()
    local _tcan, _tnone = {}, {}
    for _, item_info in ipairs(self.bagArray[BagMgr.TabType.Type_Chip]) do
        if item_info.needNum and item_info.needNum ~= 0 then
            if item_info.needNum <= item_info.num and not item_info.isRecruited then
                item_info.canMerge = true
                if not item_info.isNew then
                    self:SetNewItemNum(item_info.type, 1)
                end
                table.insert(_tcan, item_info)
            else
                table.insert(_tnone, item_info)
            end
        else
            table.insert(_tnone, item_info)
        end
    end
    return _tcan, _tnone
end

function BagCtrl:GetDataByType(item_type)
    return self.bagArray[item_type]
end

function BagCtrl:GetItemData(bagVid)
    for _, v in pairs(self.bagArray[BagMgr.TabType.Type_All]) do
        if v.bagVid == bagVid then
            return v
        end
    end
    return nil
end

function BagCtrl:GetBagNewItemSet()
    local _tIndex = {}
    for index, num in pairs(self.newItemCount) do
        if num > 0 then
            table.insert(_tIndex, index)
        end
    end
    return _tIndex
end

function BagCtrl:SetNewItemNum(item_type, num)
    if item_type == SanItemType.TYPE_EQUIPMENT or item_type == SanItemType.TYPE_TREASURE then
        self.newItemCount[BagMgr.TabType.Type_Equipment] = self.newItemCount[BagMgr.TabType.Type_Equipment] + num
    elseif item_type == SanItemType.TYPE_MATERIAL or item_type == SanItemType.TYPE_EQUIPMENT_MATERIAL then
        self.newItemCount[BagMgr.TabType.Type_Material] = self.newItemCount[BagMgr.TabType.Type_Material] + num
    elseif item_type == SanItemType.TYPE_CONSUMABLE or item_type == SanItemType.TYPE_CHEST then
        self.newItemCount[BagMgr.TabType.Type_Consumble] = self.newItemCount[BagMgr.TabType.Type_Consumble] + num
    elseif item_type == SanItemType.TYPE_CHIP or item_type == SanItemType.TYPE_TREASURE_CHIP or item_type == SanItemType.TYPE_DECO_CHIP then
        self.newItemCount[BagMgr.TabType.Type_Chip] = self.newItemCount[BagMgr.TabType.Type_Chip] + num
    elseif item_type == SanItemType.TYPE_SUIT or item_type == SanItemType.TYPE_EXP_SUIT then
        self.newItemCount[BagMgr.TabType.Type_Deco] = self.newItemCount[BagMgr.TabType.Type_Deco] + num
    elseif item_type == SanItemType.TYPE_GEM then
        self.newItemCount[BagMgr.TabType.Type_Gem] = self.newItemCount[BagMgr.TabType.Type_Gem] + num
    else
        self.newItemCount[BagMgr.TabType.Type_UnKnown] = self.newItemCount[BagMgr.TabType.Type_UnKnown] + num
    end
end

function BagCtrl:ResetBagItemNum(bagVid, num)
--    for _, v in pairs(self.bagArray[BagMgr.TabType.Type_All]) do
--        if v.bagVid == bagVid then
--            if num == 0 then
--                v = nil       
--            else
--                v.num = num
--            end
--        end
--    end
    self.bagArray = {
        [BagMgr.TabType.Type_All] = {},
        [BagMgr.TabType.Type_Consumble] = {},
        [BagMgr.TabType.Type_Equipment] = {},
        [BagMgr.TabType.Type_Material] = {},
        [BagMgr.TabType.Type_Chip] = {},
        [BagMgr.TabType.Type_Deco] = {},
        [BagMgr.TabType.Type_Gem] = {},
        [BagMgr.TabType.Type_UnKnown] = {},
    }
    self.newItemCount = {
        [BagMgr.TabType.Type_Consumble] = 0,
        [BagMgr.TabType.Type_Equipment] = 0,
        [BagMgr.TabType.Type_Material] =  0,
        [BagMgr.TabType.Type_Chip] = 0,
        [BagMgr.TabType.Type_Deco] = 0,
        [BagMgr.TabType.Type_Gem] = 0,
        [BagMgr.TabType.Type_UnKnown] = 0,
    }
end

function BagCtrl:ResetItemNew(item_type, bagVid)
    local data = self:GetItemData(bagVid)
    if data and data.isNew then
        data.isNew = false
        if not data.canMerge then
            self:SetNewItemNum(item_type, -1)
        end
    end
end

function BagCtrl:ResetMergeRed(item_type, bagVid)
    local data = self:GetItemData(bagVid)
    if data and data.canMerge then
        data.canMerge = false
        if not data.isNew then
            self:SetNewItemNum(item_type, -1)
        end
    end    
end

return BagCtrl