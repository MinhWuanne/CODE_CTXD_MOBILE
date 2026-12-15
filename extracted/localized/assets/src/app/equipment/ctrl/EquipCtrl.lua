local EquipCtrl = class("EquipCtrl")

function EquipCtrl:ctor()
	self.equip_list = {}
end

function EquipCtrl:Start()
    local function Response(hero_vid)
    	self:ResponseEquipList(hero_vid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Equips_List, Response)
end

function EquipCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Equips_List)
end

function EquipCtrl:ResponseEquipList(hero_vid)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.equip_list[hero_vid] = {}
            for pos, equip_info in pairs(recv_data.data.equip) do
            	local equip_def = require("src.app.equipment.data.EquipDef").new()
            	equip_def:SetData(equip_info)
            	self.equip_list[hero_vid][tonumber(pos)] = equip_def
            end
            DoEvent.ResponseEvent(Evt.Evt_Equips_List, {self.equip_list[hero_vid], hero_vid})
        else
            DoEvent.ResponseEvent(Evt.Evt_Equips_List)
        end
    end
    Network.Send_A("hero@getEquipInfo", {vid = hero_vid}, Recv)
end

function EquipCtrl:GetEquipDefByVid(hero_vid, pos)
	if not self.equip_list[hero_vid] then
		return nil
	else
		return self.equip_list[hero_vid][pos]
	end
end

function EquipCtrl:ResetEquipDefByVid(equip_info)
	local hero_vid = tonumber(equip_info.heroVid)
    if not self.equip_list[hero_vid] or self.equip_list[hero_vid] == nil then
    	print("hero_vid === "..hero_vid)
		self.equip_list[hero_vid] = {}
	end

	if not self.equip_list[hero_vid][tonumber(equip_info.pos)] then
		local equip_def = require("src.app.equipment.data.EquipDef").new()
    	equip_def:SetData(equip_info)
    	self.equip_list[hero_vid][tonumber(equip_info.pos)] = equip_def
    else
    	self.equip_list[hero_vid][tonumber(equip_info.pos)]:SetData(equip_info)
	end
end

function EquipCtrl:GetEquipCurAttr(hero_vid, pos)
	local equip_def = self:GetEquipDefByVid(hero_vid, pos)
	local cur = nil
	if equip_def then
		cur = equip_def.current
	end
	return cur
end

function EquipCtrl:GetEquipNextAttr(hero_vid, pos)
	local equip_def = self:GetEquipDefByVid(hero_vid, pos)
	local nxt = nil
	if equip_def then
		nxt = equip_def.next
	end
	return nxt
end

function EquipCtrl:GetEquipRandomAttr(hero_vid, pos)
	local equip_def = self:GetEquipDefByVid(hero_vid, pos)
	local rand = nil
	if equip_def then
		rand = equip_def.randomAttr
	end
	return rand
end

return EquipCtrl