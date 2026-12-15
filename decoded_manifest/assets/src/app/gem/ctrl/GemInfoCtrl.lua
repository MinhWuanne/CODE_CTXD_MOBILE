-- 宝石详细信息

local GemInfoCtrl = class("GemInfoCtrl")

function GemInfoCtrl:ctor()
	self.equipGemList = {}
end

function GemInfoCtrl:Start()
    local function Response(heroVid)
    	self:ResponseGemInfo(heroVid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Equip_Gem_Info, Response)
end

function GemInfoCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Equip_Gem_Info)
end

function GemInfoCtrl:ResponseGemInfo(heroVid)
	-- if self.gemList[heroVid] then
	-- 	DoEvent.ResponseEvent(Evt.Evt_Equip_Gem_Info, self.gemList[heroVid])
	-- else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	        	self.equipGemList = {}
	        	for _, info in ipairs(recv_data.data.equips) do
		        	local equipGemInfo = require("src.app.gem.data.EquipGemInfo").new()
		        	equipGemInfo:SetData(info)
		        	table.insert(self.equipGemList, equipGemInfo)
		        end
	            DoEvent.ResponseEvent(Evt.Evt_Equip_Gem_Info, self.equipGemList)
	        else
	            DoEvent.ResponseEvent(Evt.Evt_Equip_Gem_Info)
	        end
	    end
	    Network.Send_A("gem@getDetailsByHero", {heroVid = heroVid}, Recv)
	-- end
end

function GemInfoCtrl:GetGemInfoByEquipPos(equipPos)
	for idx, info in ipairs(self.equipGemList) do
		if info.equipPos == equipPos then
			return idx, info
		end
	end
end

function GemInfoCtrl:GetGemInfoByEquipVid(equipVid)
	for idx, info in ipairs(self.equipGemList) do
		if info.equipVid == equipVid then
			return idx, info
		end
	end	
end

function GemInfoCtrl:GetGemInfoByIndex(idx)
	return self.equipGemList[idx]
end

function GemInfoCtrl:GetGemInfoDef(equipPos, gemPos)
	local _, stoneInfo = self:GetGemInfoByEquipPos(equipPos)
	for _, info in ipairs(stoneInfo.gemstones) do
		if info.pos == gemPos then
			return info
		end
	end
end

function GemInfoCtrl:RemoveGemInfoDef(equipPos, gemPos)
	local _, stoneInfo = self:GetGemInfoByEquipPos(equipPos)
	for idx, info in ipairs(stoneInfo.gemstones) do
		if info.pos == gemPos then
			table.remove(stoneInfo.gemstones, idx)
		end
	end	
end

function GemInfoCtrl:IsAllGemActivate(equipVid)
	local _, stoneInfo = self:GetGemInfoByEquipVid(equipVid)
	for _, info in ipairs(stoneInfo.gemstones) do
		for _, attr in ipairs(info.attrs) do
			if not attr.isActivated then
				return false
			end
		end
	end
	return true
end

function GemInfoCtrl:GetNextActivateIdx(equipVid, gemPos)
	local _, stoneInfo = self:GetGemInfoByEquipVid(equipVid)
	for _, info in ipairs(stoneInfo.gemstones) do
		if info.pos == gemPos then
			for idx, attr in ipairs(info.attrs) do
				if not attr.isActivated then
					return (idx - 1)
				end
			end
		end
	end
end

function GemInfoCtrl:GetGemStoneInfo(equipVid, stoneVid)
	local _, stoneInfo = self:GetGemInfoByEquipVid(equipVid)
	for idx, info in ipairs(stoneInfo.gemstones) do
		if info.itemInfo.bagVid == stoneVid then
			return info
		end
	end	
end

function GemInfoCtrl:UpdateGemStoneInfo(equipVid, stoneVid, info)
	local gemStoneInfo = self:GetGemStoneInfo(equipVid, stoneVid)
	gemStoneInfo:SetData(info)
end

function GemInfoCtrl:GetDeltaAttr(preInfo, currInfo)
    local _tAttr = {}
    --
    for i, currattr in ipairs(currInfo.attrs) do
        local preattr = preInfo.attrs[i]
        if currattr.isActivated and not preattr.isActivated then
            local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
            attrDef:SetData(currattr.delta)
            local _t = string.split(currattr.delta, ",")
            _tAttr[_t[1]] = attrDef:GetValueString(true)
        else
            local _t1 = string.split(currattr.delta, ",")
            local _t2 = string.split(preattr.delta, ",")
            local addVal = tonumber(_t1[#_t1]) - tonumber(_t2[#_t2])
            if addVal > 0 then
                _t1[#_t1] = addVal
                local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
                attrDef:SetData(table.concat(_t1, ","))
                _tAttr[_t1[1]] = attrDef:GetValueString(true)
            end
        end
    end
    return _tAttr
end


return GemInfoCtrl