-- 可镶嵌宝石的装备列表
local GemEquipListCtrl = class("GemEquipListCtrl")

function GemEquipListCtrl:ctor()
end

function GemEquipListCtrl:Start()
    local function Response()
    	self:ResponseGemEquipList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Gem_Equip_List, Response)
end

function GemEquipListCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Gem_Equip_List)
end

function GemEquipListCtrl:ResponseGemEquipList()
end

return GemEquipListCtrl