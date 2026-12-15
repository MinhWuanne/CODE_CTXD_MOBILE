-- 城市基础数据
WCityData = class("WCityData")

function WCityData:ctor(data)
    --基础属性
	self.id 	 	 = tonumber(data.id)    		--编号
	self.type 	     = tonumber(data.type)    		--类型:1主城、2大城、3关卡1、4关卡、5大据点、6据点、7蛮族城、8大矿山、9大林场、10大农庄、11农庄、12矿山、13蛮族	
	self.terrain	 = tonumber(data.terrain)    	--地形:1城池、2山地、3水域 4.平原
	self.model 		 = tonumber(data.model)    		--模型
    self.name        = Utils.GetString(data.name)   --名称:城池名称,对应language，2001~2999
    self.andao       = tonumber(data.andao)         --暗道连接的据点

    self.ismbq       = tonumber(data.type) <= 2     --是否是募兵区
    self.isad        = tonumber(data.type) == 8     --是否是暗道
    self.isdc        = tonumber(data.type) == 2     --是否是大城

	--动态属性
	self.attackers   = {}                           --攻击者
	self.state   	 = 0    						--地点状态
	self.owner   	 = data.owner    				--占领:被那个势力占领 0没有人占领
    self.forcename   = ""                           --国号
	self.battleId	 = ""   						--战斗编号:如果该地点在战斗中,则有该节点,战斗唯一编号
	self.order       = {}
	self.celue       = WTag.CELUE_IDLE
    self.dartMark    = false                        --突进提示
 	self.guanyuan    = false
    self.pos         = WRoadMgr.GetCityPos(self.id)
    self.rect        = {x = self.pos.x - 90, y = self.pos.y - 90, width = 180, height = 180}

    if data.closeObj == nil then
    	data.closeObj = {closeType = ""}
    end
    self.closeType   = data.closeObj.closeType      --包围信息
end


function WCityData:InitNetData(data)
	self.owner   	 = data.owner
    self.forcename   = WXgghMgr.GetForceName(data.owner)
	if data.closeObj == nil then
    	data.closeObj = {closeType = ""}
    end
    self.closeType   = data.closeObj.closeType 
    self.state   	 = data.state
    self.areaEvents  = data.areaEvents
    if self.forcename:len() < 1 then
        self.forcename = Utils.GetAreaName(self.owner)
    end
end


function WCityData:PushNetData(data)
	self.owner     = data.data.owner
    self.forcename = WXgghMgr.GetForceName(data.data.owner)
	self.state     = data.data.state
	self.info      = data.data.lastArmyInfo or nil
end

function WCityData:IsHugePassCity()
    return self.type <= WTag.TERRAIN_GQ2 and self.type > WTag.TERRAIN_ZC
end

function WCityData:IsMainCity()
    return self.type == WTag.TERRAIN_ZC
end

function WCityData:PushNewNation(forcename)
    self.forcename = forcename
end