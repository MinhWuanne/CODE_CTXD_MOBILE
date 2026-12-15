SCardMgr = SCardMgr or {}
SCardMgr.NUM    = 15         --卡牌个数
SCardMgr.RADIUS = 700        --卡牌圆半径
SCardMgr.RADIAN = 0          --卡牌角度

SCardModel = class("SCardModel")

function SCardModel:ctor(id,parent)
	self.id    = id
	self.parent= parent
	self.view  = SCardPool.BorrowCard(parent)
	self.delay = id * 0.3
	self.timer = 0
	self.state = true
end

function SCardModel:Update(delta)
	if not self.state then return end

	self.timer = self.timer + delta
	if self.timer >= self.delay then
		self:Show()
	end
end

function SCardModel:Show()
	self.state = false
	SCardMgr.RADIAN = (SCardMgr.RADIAN + 45)%360

	local pos    = Utils:GetCirclePoint(SCardMgr.MP, SCardMgr.RADIUS, SCardMgr.RADIAN)
	local rotate = Utils.CalAngleByRadius(Utils.GetRotateByPoints(pos,SCardMgr.MP))
	local scale  = math.random(5,11)/5
	self.view:Show(SCardMgr.MP,pos,-rotate-90,scale,function()
		if self.parent then
			SCardPool.ReturnCard(self.view)
			self.view  = nil
			self.view  = SCardPool.BorrowCard(self.parent)
			self:Show()
		end
	end)
end

function SCardModel:Free()
	if self.view then
		SCardPool.ReturnCard(self.view)
	end
	self.parent = nil
	self.state = false
	self.timer = 0
end

function SCardMgr.Init()
end

function SCardMgr.Start()
end

function SCardMgr.Update(delta)
	if SCardMgr.show then
		for k,v in pairs(SCardMgr.list) do
			v:Update(delta)
		end
	end
end

function SCardMgr.ShowLx(parent)
	SCardMgr.MP   = cc.p(0,0)
	SCardMgr.list = {}

	for i=1,SCardMgr.NUM do
		local model = SCardModel.new(i,parent)
		table.insert(SCardMgr.list,model)
	end
	SCardMgr.show = true
end

function SCardMgr.Over()
	if SCardMgr.list then
		local cnt = #SCardMgr.list
		for i=cnt,1,-1 do
			SCardMgr.list[i]:Free()
		end
		SCardMgr.list = {}
		SCardMgr.show = false
	end
end

function SCardMgr.Free()
end



