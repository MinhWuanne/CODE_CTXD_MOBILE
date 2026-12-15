--部队
SSpriteModel = class("SSpriteModel")

function SSpriteModel:ctor(data)
	self.data = {}
	self.data.id              		= data.id                  --单位在世界上的唯一编号
	self.data.type            		= data.type                --单位类型
	self.data.force			  		= data.force               --单位所属势力
	self.data.serverId			  	= data.serverId	           --单位所属玩家所在服务器编号
	self.data.playerId			 	= data.playerId            --单位所属玩家编号
	self.data.playerName			= data.playerName          --单位所属玩家昵称
	self.data.armyId			    = data.armyId              --部队编号
	self.data.mainGeneralId			= data.mainGeneralId       --主将编号
	self.data.mainGeneralName		= data.mainGeneralName     --主将昵称
	self.data.mainGeneralPic		= data.mainGeneralPic      --主将头像
	self.data.mainGeneralTroopId	= data.mainGeneralTroopId  --主将部队编号
	self.data.isIn			  		= data.isIn                --true入城false出城
	self.data.areaId			  	= data.areaId              --世界地点编号
	self.data.way			  		= data.way                 --方式      

	self.view 	                    = nil
	self.inscreen                   = false
	self.pos                        = cc.p(0,0)
	self.rect 	                    = {x = self.pos.x-30, y = self.pos.y-30, width = 60, height = 60}
end

function SSpriteModel:Play(id,cb)
	self.view = SSpritePool.BorrowSprite()
	local fmpos = self:GetCirclePoint(self.pos, 300, math.random(0,360))
	local topos = self.pos
	self.view:Play(fmpos,topos,self.data,id,cb)
end

function SSpriteModel:Free()
	if self.view then
		SSpritePool.ReturnSprite(self.view)
		self.view = nil
	end
end

--获取圆上的点
--point:圆心
--radius:半径
--radian:弧度
function SSpriteModel:GetCirclePoint(point, radius, radian)
	local degree = radian*math.pi/180.0
	return cc.p(point.x + radius*math.cos(degree),point.y + radius*math.sin(degree))
end
