local TreasureInfoCtrl = class("TreasureInfoCtrl")

function TreasureInfoCtrl:ctor()
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.treasure_info = {}
	self.tHasNum = {} 	   -- 以itemID存储宝物拥有数量
	self.refineDanCnt = 0  -- 宝物精炼丹数量
	self.chain_top_limit = 0 -- 宝物强化连锁限制
end

function TreasureInfoCtrl:Start()
    local function Response(args)
    	self.hero_vid = args[1]
    	self:ResponseTreasureInfo(args[2])
    end
    DoEvent.AddListenEvent(Evt.Evt_Treasure_Info, Response)
end

function TreasureInfoCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Treasure_Info)
end

function TreasureInfoCtrl:ResponseTreasureInfo(bagVid)
	if not self.treasure_info[bagVid] then
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
				local treasure_def = require("src.app.equipment.data.TreasureDef").new()
				treasure_def:SetData(recv_data.data)
				self.treasure_info[bagVid] = treasure_def

				self:SetChainLimit(recv_data.restraint)
				self:SetHasItemsCnt(bagVid)

	            DoEvent.ResponseEvent(Evt.Evt_Treasure_Info, {self.hero_vid, self.treasure_info[bagVid]})
	        else
	        	DoEvent.ResponseEvent(Evt.Evt_Treasure_Info)
	        end
	    end
	    Network.Send_A("treasure@getTreasureInfo", {vid = bagVid, uniqueId = PlayerData.uniqueId}, Recv)
	else
		DoEvent.ResponseEvent(Evt.Evt_Treasure_Info, {self.hero_vid, self.treasure_info[bagVid]})
	end
end

function TreasureInfoCtrl:GetTreasureDefByVid(bagVid)
	if not self.treasure_info[bagVid] then
		return nil
	else
		return self.treasure_info[bagVid]
	end
end

function TreasureInfoCtrl:GetHasNumByItemId(itemId)
	if itemId then
		return self.tHasNum[itemId] or 0, self.refineDanCnt
	else
		return 0, 0
	end
end

-- 设置大师达成等级（主要用于一个宝物达成 重置另一个宝物的等级）
function TreasureInfoCtrl:SetCommonLv(bagVid, master_type, lv)
	local treasureDef = self:GetTreasureDefByVid(bagVid)
	if treasureDef then
		if EquipmentMgr.MASTER_TYPE.TreasureStrength == master_type then
			treasureDef.strLv = lv
		else
			treasureDef.strAwakeLv = lv
		end
	end
end

-- 设置各个消耗品数量（初始化或者精炼成功时调用）
function TreasureInfoCtrl:SetHasItemsCnt(bagVid)
	local treasure_def = self:GetTreasureDefByVid(bagVid)
	for _, v in ipairs(treasure_def.hasItems) do
		if v.itemId == 19 then
			self.refineDanCnt = v.num
			EquipmentMgr.treasureCastingCtrl:SetRefineDanCtn(v.num)
		else
			self:SetHasNumByItemId(treasure_def.itemId, v.num)
		end
	end
	--
	for _, v in ipairs(treasure_def.awakenHasItems) do
		if v.itemId == 19 then
			self.refineDanCnt = v.num
			EquipmentMgr.treasureCastingCtrl:SetRefineDanCtn(v.num)
		else
			self:SetHasNumByItemId(treasure_def.itemId, v.num)
		end
	end
end

function TreasureInfoCtrl:SetRefineDanCtn(num)
	self.refineDanCnt = num
end

function TreasureInfoCtrl:SetHasNumByItemId(itemId, num)
	if num < 0 then num = 0 end
	if not itemId then return end
	self.tHasNum[itemId] = num
end

-- 获取宝物精炼消耗品
function TreasureInfoCtrl:GetNeedItems(bagVid)
	local treasure_def = self:GetTreasureDefByVid(bagVid) 
	--
	for _, v in ipairs(treasure_def.needItems) do
		if v.itemId == 19 then
			v.hasNum = self.refineDanCnt
		else
			v.hasNum = self.tHasNum[v.itemId]
		end
	end
	return treasure_def.needItems
end

-- 判断精炼条件是否达成
function TreasureInfoCtrl:IsTreasureRefine(bagVid)
	local needItems = self:GetNeedItems(bagVid)
	local bRet = true
	for _, v in ipairs(needItems) do
		if v.hasNum < v.num then
			bRet = false
			break
		end
	end
	return bRet
end

-- 判断觉醒条件是否达成
function TreasureInfoCtrl:IsTreasureAwaken(bagVid)
	local needItems = self:GetNeedItems(bagVid)
	local bRet = true
	for _, v in ipairs(needItems) do
		if v.hasNum < v.num then
			bRet = false
			break
		end
	end
	return bRet
end

function TreasureInfoCtrl:SetChainLimit(limit)
	self.chain_top_limit = limit or 0
end

function TreasureInfoCtrl:GetChainLimit()
	return self.chain_top_limit
end

function TreasureInfoCtrl:CanStrength(bagVid)
	local treasure_def = self:GetTreasureDefByVid(bagVid)
	if self.chain_top_limit == 0 then
		return true
	else
		return self.chain_top_limit > treasure_def.current.lv
	end
end

function TreasureInfoCtrl:ResetTreasureInfo(data)
	local treasure_def = require("src.app.equipment.data.TreasureDef").new()
	treasure_def:SetData(data)
	if self.treasure_info[data.bagVid] ~= treasure_def then
		self.treasure_info[data.bagVid] = treasure_def
	end
end

return TreasureInfoCtrl