require "src.app.common.helper.MeteorPool"

UIMeteor = UIMeteor or {}
UIMeteor.list = {}

MeteorModel = class("MeteorModel")
function MeteorModel:ctor(id,parent)
	self.id    = id
	self.parent= parent
	self.view  = MeteorPool.BorrowMeteor(parent)
	self.delay = math.random(1,12)
	self.timer = 0
	self.state = true
end

function MeteorModel:Update(delta)
	if not self.state then return end
	self.timer = self.timer + delta
	if self.timer >= self.delay/10 then
		self:Show()
	end
end

function MeteorModel:Show()
	self.state     = false
	local radian   = math.random(1,359)
	local position = Utils:GetCirclePoint(UIMeteor.pos, UIMeteor.radius+math.random(0,400), radian)
	local rotate   = Utils.CalAngleByRadius(Utils.GetRotateByPoints(position,UIMeteor.pos))
	local random   = math.random(1,11)/10
	local scale    = cc.p(UIMeteor.transx*random,UIMeteor.transy*random)

	local fm,to,ar = nil,nil,nil
	if UIMeteor.dirc == 1 then
		fm,to,ar = position,UIMeteor.pos,cc.p(1,0.5)
		if 0 ~= UIMeteor.inner then
			to = Utils:GetCirclePoint(UIMeteor.pos, UIMeteor.inner+math.random(0,100), radian)
		end
	else
		fm,to,ar = UIMeteor.pos,position,cc.p(0,0.5)
		if 0 ~= UIMeteor.inner then
			fm = Utils:GetCirclePoint(UIMeteor.pos, UIMeteor.inner+math.random(0,100), radian)
		end
	end

	self.view:Show(fm,to,-rotate,scale,UIMeteor.time,ar,function( ... )
		if (not UIMeteor.onceFlag) and self.parent then
			MeteorPool.ReturnMeteor(self.view)
			self.view  = nil
			self.view  = MeteorPool.BorrowMeteor(self.parent)
			self.delay = math.random(1,5)
			self.timer = 0
			-- self:Show()
			self.state = true
		else
			self:Free()
		end
	end)
end

function MeteorModel:Free()
	if self.view then
		MeteorPool.ReturnMeteor(self.view)
	end
	self.state = false
	self.timer = 0
	self.parent= nil
end

function UIMeteor.Init()
	MeteorPool.Init()
end

function UIMeteor.Free()
	UIMeteor.Close()
	MeteorPool.Free()
end

function UIMeteor.Start()
end

function UIMeteor.Over()
	UIMeteor.Close()
end

function UIMeteor.Update(delta)
	if UIMeteor.show then
		for k,v in pairs(UIMeteor.list) do
			v:Update(delta)
		end
	end
end

function UIMeteor.Close()
	AppUser.RemoveUpdate("UIMeteor")
	if UIMeteor.list then
		local cnt = #UIMeteor.list
		for i=cnt,1,-1 do
			UIMeteor.list[i]:Free()
		end
		UIMeteor.list = {}
		UIMeteor.show = false
	end
	MeteorPool.Over()
	print("XP:UIMeteor.Close")
end

--显示流星
--parent[父节点],pos[圆心],num[发射离子个数],radius[半径长度],inner[內圆半径]
--transx[翻转-1,不翻转1],transy[翻转-1,不翻转1],dirc[-1:外 1:内]
function UIMeteor.Show(parent,pos,num,radius,time,transx,transy,dirc,pic,inner,once)
	AppUser.AddUpdate("UIMeteor", UIMeteor.Update)

	UIMeteor.pos    = pos or cc.p(0,0)
	UIMeteor.num    = num or 150
	UIMeteor.radius = radius or 700
	UIMeteor.transx = transx or 1
	UIMeteor.transy = transy or 1
	UIMeteor.dirc   = dirc   or 1
	UIMeteor.time   = time   or 0.7
	UIMeteor.inner  = inner  or 0
	UIMeteor.onceFlag = once or false
	pic 		  = pic or "ctx_shenglin"

	-- UIMeteor.list = {}
	MeteorPool.SetPic(pic)
	-- MeteorPool.Start(pic)
	for i=1,UIMeteor.num do
		local model = MeteorModel.new(i,parent)
		table.insert(UIMeteor.list,model)
	end
	UIMeteor.show = true
end

function UIMeteor.SetOnceFlag(once)
	UIMeteor.onceFlag = once or false
end