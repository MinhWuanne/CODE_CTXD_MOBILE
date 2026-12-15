local TreasureCastingCtrl = class("TreasureCastingCtrl")

function TreasureCastingCtrl:ctor()
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.foregeInfo = {}
	self.tHasNum = {} 	   -- 以itemID存储宝物拥有数量
	self.jlDan = 0
	self.refineDanCnt = 0  -- 宝物精炼丹数量
	self.chain_top_limit = 0 -- 宝物强化连锁限制
end

function TreasureCastingCtrl:Start()
    local function Response(args)
    	self:ResponseForegeInfo(args[1], args[2])
    end
    DoEvent.AddListenEvent(Evt.Evt_Treasure_Casting, Response)
end

function TreasureCastingCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Treasure_Casting)
end

function TreasureCastingCtrl:ResponseForegeInfo(bagVid, lv)
	if not self.foregeInfo[bagVid] or not self.foregeInfo[bagVid][lv] then
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
				local casting_def = require("src.app.equipment.data.TreasureCastingInfo").new()
				casting_def:SetData(recv_data.data)
				if not self.foregeInfo[bagVid] then
					self.foregeInfo[bagVid] = {}
				end
				self.foregeInfo[bagVid][lv] = casting_def
				--
				self:SetHasItemsCnt(bagVid, lv)

	            DoEvent.ResponseEvent(Evt.Evt_Treasure_Casting, self.foregeInfo[bagVid][lv])
	        else
	        	DoEvent.ResponseEvent(Evt.Evt_Treasure_Casting)
	        end
	    end
	    Network.Send_A("treasure@getForegeInfo", {vid = bagVid, level = lv}, Recv)
	else
		DoEvent.ResponseEvent(Evt.Evt_Treasure_Casting, self.foregeInfo[bagVid][lv])
	end
end

-- 查看某一宝物的锻造等级信息
function TreasureCastingCtrl:GetCastingDef(bagVid, lv)
	return self.foregeInfo[bagVid][lv]
end

-- 查看某一宝物某一等阶信息
function TreasureCastingCtrl:GetForgeLevelInfo(bagVid, lv, serial)
	if not self.foregeInfo[bagVid] or not self.foregeInfo[bagVid][lv] then
		return nil
	else
		if serial > 9 then serial = 9 end
		local info = self.foregeInfo[bagVid][lv]:GetForgeLevelInfo(serial)
		if info.cost then
			info.cost[1].hasNum = self.refineDanCnt
		end
		return info
	end
end
-- 获取当前等阶信息
function TreasureCastingCtrl:GetCurrSerialInfo(bagVid, lv)
	local castingDef = self:GetCastingDef(bagVid, lv)
	return self:GetForgeLevelInfo(bagVid, lv, castingDef.currentSerial+1)
end

-- 设置各个消耗品数量（初始化或者精炼成功时调用）
function TreasureCastingCtrl:SetHasItemsCnt(bagVid, lv)
	local castingDef = self:GetCastingDef(bagVid, lv)
	for _, v in ipairs(castingDef.has) do
		if v.itemId == 19 then
			self.refineDanCnt = v.num
			EquipmentMgr.treasureInfoCtrl:SetRefineDanCtn(v.num)
		else
			self:SetHasNumByItemId(castingDef.itemId, v.num)
		end
	end
end

function TreasureCastingCtrl:SetHasNumByItemId(itemId, num)
	if num < 0 then num = 0 end
	if not itemId then return end
	self.tHasNum[itemId] = num
end

function TreasureCastingCtrl:SetRefineDanCtn(num)
	self.refineDanCnt = num
end

function TreasureCastingCtrl:GetRefineDanCtn()
	return self.refineDanCnt
end

function TreasureCastingCtrl:SetForgeLv(bagVid, foregeLv, forgeSerial)
	local forgeInfo = self.foregeInfo[bagVid]
	if forgeInfo then
		for lv, info in pairs(forgeInfo) do
			if lv == foregeLv then
				info.currentSerial = forgeSerial
			end
			info.currentLevel = foregeLv
		end
	end
end

return TreasureCastingCtrl