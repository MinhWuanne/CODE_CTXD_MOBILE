--箭头提示
WArrowMgr = WArrowMgr or {}
WArrowMgr.__name = "WArrowMgr"
--箭头view
WArrowView = class("WArrowView")

function WArrowView:ctor()
	self.ivarrow = display.newFrame()
	self.ivarrow:NotReleaseByParent()
	self.ivarrow:SetFileInfo("Data/Art/UI_new/ui_world.plist")
	self.ivarrow:SetFrame("shijie_icon_kaishi")
	self.ivarrow:SetLocalRotate(90)
	self.ivarrow:SetRenderLayer(1)
end

function WArrowView:LeaveParent()
	self.ivarrow:LeaveParent()
end

function WArrowView:SetParent(parent,pos)
	parent:AddChild(self.ivarrow)
	self.ivarrow:SetLocalPos(pos or cc.p(0,0))
end

function WArrowView:Play()
	if self.ivarrow:HasParent() then
		local fm = self.ivarrow:GetLocalPos()
		local to = cc.pAdd(fm,cc.p(0,-20))
		local a = wolf.DoMoveTo:Create(0.8, to)
		local b = wolf.DoMoveTo:Create(0.8, fm)
		self.ivarrow:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
	end
end

function WArrowView:Stop()
	self.ivarrow:RemoveAllAction()
end

function WArrowView:Free()
	if self.ivarrow then
		self.ivarrow:UnActive()
		self.ivarrow = nil
	end
end

function WArrowMgr.Init()
	WArrowMgr.view = WArrowView.new()
	WArrowMgr.isshow = false
end

function WArrowMgr.Show(pos)
	WArrowMgr.LeaveParent()
	if WArrowMgr.view then
		WArrowMgr.view:SetParent(WViewMgr.MindNd,pos)
		WArrowMgr.view:Play()
	end
	WArrowMgr.isshow = true
end

function WArrowMgr.ShowLimit(pos,limit)
	WArrowMgr.LeaveParent()
	if WArrowMgr.view then
		WArrowMgr.view:SetParent(WViewMgr.MindNd,pos)
		WArrowMgr.view:Play()
	end
	Utils.Delay(function ()
		WArrowMgr.LeaveParent()
	end,limit)
	WArrowMgr.isshow = true
end

function WArrowMgr.LeaveParent()
	WArrowMgr.isshow = false
	if WArrowMgr.view then
		WArrowMgr.view:LeaveParent()
		WArrowMgr.view:Stop()
	end
end

function WArrowMgr.Start()
end

function WArrowMgr.Over()
	WArrowMgr.LeaveParent()
end

function WArrowMgr.UpdatePos()
	if WArrowMgr.isshow then
		WArrowMgr.LeaveParent()
	end
end

function WArrowMgr.Free()
	if WArrowMgr.view then
		WArrowMgr.view:Free()
		WArrowMgr.view = nil
	end
end