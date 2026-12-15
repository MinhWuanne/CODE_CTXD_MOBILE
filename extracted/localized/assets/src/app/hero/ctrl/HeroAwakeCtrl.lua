local HeroAwakeCtrl = class("HeroAwakeCtrl")

function HeroAwakeCtrl:ctor()
	self.info_list = {}
	self.jxHasNum = 0 		-- 英雄觉醒材料拥有数量
	self.costHasNum = 0 	-- 英雄觉醒升级材料拥有数量
end

function HeroAwakeCtrl:Start()
    local function Response(hero_vid)
    	self:ResponseAwakeInfo(hero_vid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Heros_Awake_Info, Response)
end

function HeroAwakeCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Heros_Awake_Info)
end

function HeroAwakeCtrl:ResponseAwakeInfo(hero_vid)
	if self.info_list[hero_vid] then
		DoEvent.ResponseEvent(Evt.Evt_Heros_Awake_Info, hero_vid)
	else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	        	self:SetAwakeDef(hero_vid, recv_data.data)

	            DoEvent.ResponseEvent(Evt.Evt_Heros_Awake_Info, hero_vid)
	        else
	            DoEvent.ResponseEvent(Evt.Evt_Heros_Awake_Info)
	        end
	    end
	    Network.Send_A("hero@getHeroJuexingInfo", {["heroVid"] = hero_vid}, Recv)
	end
end

----------------------------------------------------------------

function HeroAwakeCtrl:SetAwakeDef(hero_vid, data)
	local awakeDef = self.info_list[hero_vid]
	if awakeDef then
		awakeDef:SetData(data)
	else
		local awakeDef = require("src.app.hero.model.AwakeData").new()
		awakeDef:SetData(data)
		self.info_list[hero_vid] = awakeDef
	end
end
-- 升级时更新八卦每条数据信息
function HeroAwakeCtrl:SetUpgradeInfo(hero_vid, info)
	local awakeDef = self.info_list[hero_vid]
	awakeDef:SetItemGuaInfo(info)
	awakeDef:SetNextCost(info)
	awakeDef:SetAwakeStatus(info.isJuexing)
end
-- 设置觉醒状态
function HeroAwakeCtrl:SetAwakeStatus(hero_vid, isJuexing)
	local awakeDef = self.info_list[hero_vid]
	awakeDef:SetAwakeStatus(isJuexing)
end
-- 清空其他英雄數據
function HeroAwakeCtrl:ResetAwakeDatas(hero_vid)
	for vid, info in pairs(self.info_list) do
		if hero_vid ~= vid then
			self.info_list[vid] = nil
		end
	end
end



function HeroAwakeCtrl:CanAwake(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:CanAwake()
end
-- 判断是否已经完成觉醒
function HeroAwakeCtrl:IsAwake(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:IsAwake()
end
-- 判断是否满级
function HeroAwakeCtrl:IsFullLv(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:IsFullLv()
end
function HeroAwakeCtrl:GetHeroAwakeInfo(hero_vid)
	return self.info_list[hero_vid]
end
function HeroAwakeCtrl:GetBaGuaInfo(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetBaGuaInfo()
end
function HeroAwakeCtrl:GetAwakeCost(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetAwakeCost()
end
function HeroAwakeCtrl:GetCostInfo(hero_vid, idx)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetCostInfo(idx)
end

function HeroAwakeCtrl:GetHeroSkill(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetHeroSkill()
end

function HeroAwakeCtrl:GetOriginRewards(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetOriginRewards()
end

function HeroAwakeCtrl:GetUpgradeLv(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetUpgradeLv()
end

function HeroAwakeCtrl:GetAwakeLv(hero_vid)
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetAwakeLv()
end

function HeroAwakeCtrl:GetOrderLv( hero_vid )
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetAwakeOrder()
end

function HeroAwakeCtrl:GetMaxOrderLv( hero_vid )
	local awakeDef = self.info_list[hero_vid]
	return awakeDef:GetAwakeMaxOrder()
end

return HeroAwakeCtrl