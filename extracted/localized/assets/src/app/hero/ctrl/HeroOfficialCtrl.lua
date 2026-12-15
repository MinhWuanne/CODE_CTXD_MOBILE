local HeroOfficialCtrl = class("HeroOfficialCtrl")

function HeroOfficialCtrl:ctor()
	self.info_list = {}
	self.jgCnt = 0      -- 军功数量

    self.chain_top_limit = 0  -- 晋升全年连锁限制

	self.lvColor = {
		["new_white"]    = {1},
		["new_green"]    = {2, 3, 4, 5, 6},
		["new_blue"]     = {7, 8, 9, 10, 11},
		["new_purple"]   = {12, 13, 14, 15, 16},
		["new_orange"]   = {17, 18, 19, 20, 21},
		["new_red"]      = {22, 23, 24, 25, 26},
		["new_golden"]   = {27, 28, 29, 30, 31},
		["new_platinum"] = {32, 33, 34, 35, 36},
	}
end

function HeroOfficialCtrl:Start()
    local function Response(hero_vid)
    	self:ResponseOfficialInfo(hero_vid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Heros_Official_Info, Response)
end

function HeroOfficialCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Heros_Official_Info)
end

function HeroOfficialCtrl:ResponseOfficialInfo(hero_vid)
	if self.info_list[hero_vid] then
		DoEvent.ResponseEvent(Evt.Evt_Heros_Official_Info, hero_vid)
	else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	        	self:SetOfficialDef(hero_vid, recv_data.data)

	            DoEvent.ResponseEvent(Evt.Evt_Heros_Official_Info, hero_vid)
	        else
	            DoEvent.ResponseEvent(Evt.Evt_Heros_Official_Info)
	        end
	    end
	    Network.Send_A("hero@getHeroPeerageInfo", {["heroVid"] = hero_vid}, Recv)
	end
end

function HeroOfficialCtrl:SetOfficialChainLimit(limit)
    self.chain_top_limit = limit or 0
end

function HeroOfficialCtrl:GetOfficialChainLimit()
    return self.chain_top_limit
end

----------------------------------------------------------------

function HeroOfficialCtrl:SetOfficialDef(hero_vid, data)
	local officialDef = self.info_list[hero_vid]
	if officialDef then
		officialDef:SetData(data)
	else
		local officialDef = require("src.app.hero.model.OfficialData").new()
		officialDef:SetData(data)
		self.info_list[hero_vid] = officialDef
	end
	self:SetOfficialChainLimit(data.restraint)
	self:SetJGCnt(data.achievement.num)
end

function HeroOfficialCtrl:SetJGCnt(cnt)
	self.jgCnt = cnt
end
-- 获取当前军功数量
function HeroOfficialCtrl:GetJGCnt()
	return self.jgCnt
end
-- 获取当前武将官职信息
function HeroOfficialCtrl:GetOfficialDefByVid(hero_vid)
	return self.info_list[hero_vid]
end
-- 获取当前官职信息
function HeroOfficialCtrl:GetCurrOfficialName(hero_vid)
	local officialDef = self:GetOfficialDefByVid(hero_vid)
	return string.format(Utils.GetString("hero_upgrade_official_name"), officialDef.currGuanzhi.peerageLv, officialDef.currGuanzhi.peerageName)
end
-- 获取下一等级官职信息
function HeroOfficialCtrl:GetNextOfficialName(hero_vid)
	local officialDef = self:GetOfficialDefByVid(hero_vid)
	return string.format(Utils.GetString("hero_upgrade_official_name"), officialDef.nextGuanzhi.peerageLv, officialDef.nextGuanzhi.peerageName)
end
-- 获取当前官职等级
function HeroOfficialCtrl:GetCurrOfficialLv(hero_vid)
	local officialDef = self:GetOfficialDefByVid(hero_vid)
	return officialDef.currGuanzhi.peerageLv
end
-- 获得当前官职颜色
function HeroOfficialCtrl:GetCurrColorOfficial(hero_vid)
	local officialDef = self:GetOfficialDefByVid(hero_vid)
	for color, _t in pairs(self.lvColor) do
		if table.indexof(_t, officialDef.currGuanzhi.peerageLv) then
			return color
		end
	end
	return "new_platinum"
end
-- 获得下一等级官职颜色
function HeroOfficialCtrl:GetNextColorOfficial(hero_vid)
	local officialDef = self:GetOfficialDefByVid(hero_vid)
	for color, _t in pairs(self.lvColor) do
		if table.indexof(_t, officialDef.nextGuanzhi.peerageLv) then
			return color
		end
	end
	return "new_platinum"
end
-- 获取当前官职属性加成
function HeroOfficialCtrl:GetCurrAttrs(hero_vid)
	local officialDef = self.info_list[hero_vid]
	return officialDef:GetCurrAttrs()
end
-- 获取下一级官职属性加成
function HeroOfficialCtrl:GetNextAttrs(hero_vid)
	local officialDef = self.info_list[hero_vid]
	return officialDef:GetNextAttrs()
end
-- 是否达到最高等级
function HeroOfficialCtrl:IsTopLevel(hero_vid)
	local officialDef = self.info_list[hero_vid]
	local isRef = false
	if officialDef then
		isRef = officialDef:IsTopLevel()
	end
	return isRef
end
-- 判断是否可以升级（全军连锁限制）
function HeroOfficialCtrl:CanUpOfficial(hero_vid)
	local isTop = self:IsTopLevel(hero_vid)
	local officialDef = self.info_list[hero_vid]
	if self.chain_top_limit == 0 then
		return true
	else
		if isTop then
			return false
		else
			return officialDef.currGuanzhi.peerageLv < self.chain_top_limit
		end
	end
end
-- 
function HeroOfficialCtrl:IsShowEffect(hero_vid)
	local officialDef = self.info_list[hero_vid]
	local isRef = false
	if officialDef then
		isRef = officialDef:IsShowEffect()
	end
	return isRef
end

return HeroOfficialCtrl