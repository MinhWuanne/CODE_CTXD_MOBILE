-- 当前装备的镶嵌的宝石列表

local GemListCtrl = class("GemListCtrl")

function GemListCtrl:ctor()
	self.gemList = {}
end

function GemListCtrl:Start()
    local function Response(bagVid)
    	self:ResponseGemList(bagVid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Equip_Gem_List, Response)
end

function GemListCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Equip_Gem_List)
end

function GemListCtrl:ResponseGemList(bagVid)
	if self.gemList[bagVid] then
		DoEvent.ResponseEvent(Evt.Evt_Equip_Gem_List, self.gemList[bagVid])
	else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	        	self.gemList[bagVid] = {}
	        	self.gemList[bagVid].gemstones = {}
	        	self.gemList[bagVid].gemholes = recv_data.data.gemholes
	            for _, gemInfo in ipairs(recv_data.data.gemstones) do
	            	local gemDef = require("src.app.gem.data.GemDef").new()
	            	gemDef:SetData(gemInfo)
	            	table.insert(self.gemList[bagVid].gemstones, gemDef)
	            end
	            DoEvent.ResponseEvent(Evt.Evt_Equip_Gem_List, self.gemList[bagVid])
	        else
	            DoEvent.ResponseEvent(Evt.Evt_Equip_Gem_List)
	        end
	    end
	    Network.Send_A("gem@getListByEquip", {equipVid = bagVid}, Recv)
	end
end

function GemListCtrl:GetGemDefByPos(bagVid, pos)
	for _, info in ipairs(self.gemList[bagVid].gemstones) do
		if info.pos == pos then
			return info
		end
	end
	return nil
end

function GemListCtrl:GetGemDefByVid(bagVid, stoneVid)
	for _, info in ipairs(self.gemList[bagVid].gemstones) do
		if info.bagVid == stoneVid then
			return info
		end
	end
	return nil
end

function GemListCtrl:GetGemholeState(bagVid, pos)
	if pos <= self.gemList[bagVid].gemholes then
		if self:GetGemDefByPos(bagVid, pos) then
			return GemMgr.GemItemStatus.DRESS
		else
			return GemMgr.GemItemStatus.HAVE
		end
	else
		return GemMgr.GemItemStatus.NONE
	end
end

function GemListCtrl:LoadGem(bagVid, info)
	for _, gemDef in ipairs(self.gemList[bagVid].gemstones) do
		if gemDef.pos == info.pos then
			gemDef:SetData(info)
			return
		end
	end
	local gemDef = require("src.app.gem.data.GemDef").new()
	gemDef:SetData(info)
	table.insert(self.gemList[bagVid].gemstones, gemDef)	
end

function GemListCtrl:RemvoeGem(bagVid, gemPos)
	for idx, info in ipairs(self.gemList[bagVid].gemstones) do
		if info.pos == gemPos then
			table.remove(self.gemList[bagVid].gemstones, idx)
		end
	end
end

function GemListCtrl:UpdateGemStoneDef(equipVid, stoneVid, info)
	local gemStoneDef = self:GetGemDefByVid(equipVid, stoneVid)
	gemStoneDef:SetData(info)
end

function GemListCtrl:ResetGemList(bagVid)
	self.gemList[bagVid] = nil
end

return GemListCtrl