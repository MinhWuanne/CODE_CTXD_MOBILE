--软性对话提示
local WMindTalk = class("WMindTalk")
local MIND_DIRCS = {"arrow_down","arrow_right","arrow_up"}

function WMindTalk:ctor(tp)
	if tp == 1 then
		self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_mind_talk", true)
		self.ivframe  = wolf.UnitUIMgr:GetUINode(self.rootview, "frame")  
		self.lbname   = wolf.UnitUIMgr:GetUINode(self.rootview, "name")  
		self.rootview:SetLocalScale(WViewMgr.Scale)
	else
		self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_mind_arrow", true)
		self.rootview:SetLocalScale(WViewMgr.Scale)
	end
end

--显示
function WMindTalk:Show(item)
	--对话框
	if item.tp == 1 then
		self.lbname:SetTextStr(item.msg)
		if item.id == 11 then
			local rect = item.btn:GetAABBRect()
			local pos  = cc.pAdd(cc.p(rect.x,rect.y),cc.p(rect.w,0))
			self.rootview:SetLocalPos(pos)
			WViewMgr.MindNd:AddChildAt(self.rootview,1)
		else
			if item.inbtn then
				local rect = item.btn:GetAABBRect()
				local pos  = cc.p(rect.w/WViewMgr.Scale,0)
				self.rootview:SetLocalPos(pos)
				item.btn:AddChildAt(self.rootview,1)
			else
				local rect = item.btn:GetAABBRect()
				local pos  = cc.pAdd(cc.p(rect.x,rect.y),cc.p(rect.w,0))
				self.rootview:SetLocalPos(pos)
				WViewMgr.MindNd:AddChildAt(self.rootview,1)
			end
		end 
	else
		local rect = item.btn:GetAABBRect()
		self.rootview:SetLocalPos(item.pos)
		for k,v in pairs(MIND_DIRCS) do
			wolf.UnitUIMgr:GetUINode(self.rootview,v):Hide() 
		end
		self.rootview:Show()
		wolf.UnitUIMgr:GetUINode(self.rootview, "arrow_"..item.dirc):Show() 
		item.btn:AddChild(self.rootview)
	end
	self:RunAction(self.rootview,item.dirc)
end

--销毁
function WMindTalk:Free()
	if self.rootview then
		self.rootview:UnActive() 
		self.rootview = nil
	end
end

--显示
function WMindTalk:SetVisible(visible)
	if self.rootview then
		self.rootview:SetVisible(visible)
	end
end

--动作
function WMindTalk:RunAction(node,dirc)
	local fm = node:GetLocalPos()
	local to = nil
	if dirc == "right" then
		to = cc.pAdd(fm,cc.p(20,0))
	end

	if dirc == "left" then
		to = cc.pAdd(fm,cc.p(-20,0))
	end

	if dirc == "up" then
		to = cc.pAdd(fm,cc.p(0,20))
	end

	if dirc == "down" then
		to = cc.pAdd(fm,cc.p(0,-20))
	end

	local a = wolf.DoMoveTo:Create(0.8, to)
	local b = wolf.DoMoveTo:Create(0.8, fm)
	node:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
end

return WMindTalk