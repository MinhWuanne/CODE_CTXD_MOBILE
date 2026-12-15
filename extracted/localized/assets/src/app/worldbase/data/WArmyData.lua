-- 部队数据
WArmyData = class("WArmyData")

function WArmyData:ctor(data)
	--基础属性--
	self.id 				= data.id            --部队唯一ID
	self.type 				= data.type          --部队类型(101玩家部队 102npc部队 103幻影)
	self.force 				= data.force         --部队所属势力(1魏 2蜀 3吴 4蛮 5黃)
	self.armyId 			= data.armyId        --部队编号
	self.serverId 			= data.serverId      --部队服务器编号  
	self.playerId 			= data.playerId      --部队所属玩家编号
	self.playerName			= data.playerName    --部队所属玩家名称
	self.areaId 			= data.areaId        --部队所在城池
	self.battleId 			= data.battleId      --部队战斗编号(如果单位在战斗中，战斗等待中，单挑中有该节点，为该对象所处战斗的战斗唯一编号)
	self.maxHp 				= data.maxHp         --最大血量
	self.hp 				= data.hp            --当前血量
	self.state              = data.state         --军团状态
	self.fstate             = WTag.UNIT_IDLE 	 --初始状态	
	self.dir                = 5                  --军团方向
	self.select             = false				 --军团是否选中
	self.movedart           = false              --军团突进
	self.isSelf             = data.isplayer      --是否是玩家的部队
	self.standMsCd          = data.standMsCd     --待命倒计时

	self.mainid 			= data.mainGeneralId      --主将编号
	self.mainGeneralName 	= data.mainGeneralName    --主将头像
	self.mainGeneralPic 	= data.mainGeneralPic     --主将头像
	self.maintid 			= data.mainGeneralTroopId --部队编号(待定)
    self.mainstate          = data.state              --主将状态
    self.officialNick       = data.officialNick       --官品名字
    self.officialLevel      = data.officialLevel or 99--官职类型  1.國王 2.正一品 3.副一品
    self.coliseumRank 		= data.coliseumRank	 or 0 --王者排名

    self.legionLead 		= false                   --军团长
    self.legionType 		= nil                     --军团ID
	self.legionPic 		    = ""                      --军团图
	self.legionName         = ""                      --军团名
	self.legionCd           = 0                       --倒计时

    self.killNum            = data.killNum or 0
    self.uniqueId           = data.uniqueId or 0
    self.uuid               = self.uniqueId.."_"..self.id
    self.teamtp 		    = WZdrwMgr.GetTeamType(self.uuid)
 
	--移动属性
	if self.state == WTag.UNIT_MOVE then
		self.fcity              = data.fromAreaId
		self.tcity              = data.toAreaId
		self.lmilsec            = data.leftMilsec	or 0
		self.tmilsec            = data.totalMilsec	or 0
		self.curpos 		    = data.currPos	or 0
		self.road               = WRoadMgr.GetRoad(self.fareaId, self.tareaId)  
		self.time               = self.tmilsec/1000
		self.timeper            = self.time/(#self.road-1)
		self.way                = data.way
		self.delta              = 0
		self.isSpeedUp          = data.isSpeedUp
	else
	    self.fcity              = 0                  --出发地
		self.tcity              = 0                  --目的地
		self.lmilsec            = 0                  --到达剩余时间(毫秒)
		self.tmilsec            = 0                  --总消耗时间(毫秒)
		self.curpos 		    = 0                  --位置进度(位置百分比 100为还没开始 0为到达)
		self.road               = {}                 --当前路线
		self.time               = 0
		self.timeper            = 0
		self.delta              = 0
		self.way                = WTag.WAY_IDLE --移动方式
	end

	--预览和策略
	self.pre_area               = nil                --预览到目标据点
	self.fre_celue              = false              --更新排队中策略

	--资源部队
	self.respic                 = data.resPic or ""
	self.restype                = data.resType or 0
	self.resname                = data.resName or ""
end

function WArmyData:PushArmyData(data)
	self.lstate    = self.state
	self.state     = data.state
	self.areaId    = data.areaId
	self.battleId  = data.battleId
	self.way       = data.way
	self.dir       = 0

	if data.state == WTag.UNIT_MOVE then
		self.fcity     = data.fromAreaId
		self.tcity     = data.toAreaId
		self.isSpeedUp = data.isSpeedUp
		self.coliseumRank = data.coliseumRank or 0
	end

	if self.uuid == nil then
		self.uuid  = self.uniqueId.."_"..self.id
	end
	self.teamtp  = WZdrwMgr.GetTeamType(self.uuid)
	print("data.teamtp "..self.teamtp)
	--？？？？
	-- if self.fromAreaId then
	--     self.fcity = self.fromAreaId
	-- end
end

function WArmyData:SetMoveData(data)
    self.fcity      = data.fromAreaId
    self.tcity      = data.toAreaId
    self.road       = WRoadMgr.GetRoad(self.fcity, self.tcity)
    self.time       = data.totalMilsec/1000
    self.timeper    = self.time/(#self.road-1)
    self.delta      = 0
    self.timer      = 0
	self.respic     = data.resPic or ""
	self.restype    = data.resType or 0
	self.resname    = data.resName or ""

	if self.uuid == nil then
		self.uuid  = self.uniqueId.."_"..self.id
	end
	self.teamtp  = WZdrwMgr.GetTeamType(self.uuid)
	print("data.teamtp "..self.teamtp)
end

function WArmyData:UdpateTeamTp()
	if self.uuid == nil then
		self.uuid  = self.uniqueId.."_"..self.id
	end
	self.teamtp  = WZdrwMgr.GetTeamType(self.uuid)
	print("data.teamtp "..self.teamtp)
end

function WArmyData:UpdateLegionData(isLeader,data)
	print("UpdateLegionData") print(data)
	self.legionLead = isLeader
	self.legionType = data.legionType
	self.legionPic  = data.legionPic
	self.legionCd   = data.setAreaCounDown
	if data.legionType ~= nil then
		self.legionName = Utils.GetString("world_jtxt_"..(4+data.legionType))
	end
end

function WArmyData:UpdateColiseumRank( rank )
	self.coliseumRank = rank or 0
end

function WArmyData:SetBuffData( data )
	self.buffData = clone(data)
end

function WArmyData:GetBuffData( )
	return self.buffData
end
