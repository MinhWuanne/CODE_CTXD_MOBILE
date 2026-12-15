SCrossMgr = SCrossMgr or {}
SCrossView = class("SCrossView")

function SCrossView:ctor(id,parent)
	self.id    = id
	self.parent= parent
	self.view  = MeteorPool.BorrowMeteor(parent)
	self.delay = math.random(1,12)
	self.timer = 0
	self.state = true
end

function SCrossView:Update(delta)
	if not self.state then return end
	self.timer = self.timer + delta
	if self.timer >= self.delay/3 then
		self:Show()
	end
end

function SCrossView:Show()
	self.state     = false
	local radian   = math.random(1,359)
	local position = Utils:GetCirclePoint(SCrossMgr.pos, SCrossMgr.radius+math.random(0,400), radian)
	local rotate   = Utils.CalAngleByRadius(Utils.GetRotateByPoints(position,SCrossMgr.pos))
	local random   = math.random(1,11)/10
	local scale    = cc.p(SCrossMgr.transx*random,SCrossMgr.transy*random)

	local fm,to,ar = nil,nil,nil
	if SCrossMgr.dirc == 1 then
		fm,to,ar = position,SCrossMgr.pos,cc.p(1,0.5)
	else
		fm,to,ar = SCrossMgr.pos,position,cc.p(0,0.5)
	end

	self.view:ShowCross(fm,to,-rotate,scale,SCrossMgr.time,ar,function( ... )
		if not SCrossMgr.show then return end
		MeteorPool.ReturnMeteor(self.view)
		self.view  = nil
		self.view  = MeteorPool.BorrowMeteor(self.parent)
		self:Show()
	end)
end

function SCrossView:Free()
	if self.view then
		MeteorPool.ReturnMeteor(self.view)
	end
	self.state = false
	self.timer = 0
end

function SCrossMgr.Init()

end

function SCrossMgr.Start()
end

function SCrossMgr.Update(delta)
	if SCrossMgr.show then
		for k,v in pairs(SCrossMgr.list) do
			v:Update(delta)
		end
	end
end

--显示流星
--parent[父节点],pos[圆心],num[发射离子个数],radius[半径长度],
--transx[翻转-1,不翻转1],transy[翻转-1,不翻转1],dirc[-1:外 1:内]
function SCrossMgr.ShowLx(parent,pos,num,radius,time,transx,transy,dirc)
	SCrossMgr.pos    = pos    or cc.p(0,0)
	SCrossMgr.num    = num    or 150
	SCrossMgr.radius = radius or 700
	SCrossMgr.transx = transx or 1
	SCrossMgr.transy = transy or 1
	SCrossMgr.dirc   = dirc   or 1
	SCrossMgr.time   = time   or 0.7

	SCrossMgr.list = {}

	for i=1,SCrossMgr.num do
		local model = SCrossView.new(i,parent)
		table.insert(SCrossMgr.list,model)
	end
	SCrossMgr.show = true
end

function SCrossMgr.Over()
	if SCrossMgr.list then
		local cnt = #SCrossMgr.list
		for i=cnt,1,-1 do
			SCrossMgr.list[i]:Free()
		end
		SCrossMgr.list = {}
		SCrossMgr.show = false
	end
end

function SCrossMgr.Free()
end



