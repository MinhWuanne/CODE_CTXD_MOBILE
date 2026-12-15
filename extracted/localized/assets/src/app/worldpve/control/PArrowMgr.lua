--箭头提示
PArrowMgr = PArrowMgr or {}
PArrowMgr.__name = "PArrowMgr"
--箭头view
PArrowView = class("PArrowView")

function PArrowView:ctor()
	self.ivarrow = display.newFrame()
	self.ivarrow:NotReleaseByParent()
	self.ivarrow:SetFileInfo("Data/Art/UI_new/ui_world.plist")
	self.ivarrow:SetFrame("shijie_icon_kaishi")
	self.ivarrow:SetLocalRotate(90)
	self.ivarrow:SetRenderLayer(1)
end

function PArrowView:LeaveParent()
	self.ivarrow:LeaveParent()
end

function PArrowView:SetParent(pos)
	PViewMgr.MindNd:AddChild(self.ivarrow)
	pos = pos ~= nil and pos or cc.p(0,0)
	self.ivarrow:SetLocalPos(pos)
	print("XP:pos.."..pos.x.." "..pos.y)
end

function PArrowView:Play()
	if self.ivarrow:HasParent() then
		local fm = self.ivarrow:GetLocalPos()
		local to = cc.pAdd(fm,cc.p(0,-20))
		local a = wolf.DoMoveTo:Create(0.8, to)
		local b = wolf.DoMoveTo:Create(0.8, fm)
		self.ivarrow:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
	end
end

function PArrowView:Stop()
	self.ivarrow:RemoveAllAction()
end

function PArrowView:Free()
	if self.ivarrow then
		self.ivarrow:UnActive()
		self.ivarrow = nil
	end
end

function PArrowMgr.Init()
	PArrowMgr.view = PArrowView.new()
	PArrowMgr.isshow = false
end

function PArrowMgr.Show(pos)
	PArrowMgr.LeaveParent()
	if PArrowMgr.view then
		PArrowMgr.view:SetParent(pos)
		PArrowMgr.view:Play()
	end
	PArrowMgr.isshow = true
end

function PArrowMgr.ShowLimit(pos,limit)
	PArrowMgr.LeaveParent()
	if PArrowMgr.view then
		PArrowMgr.view:SetParent(pos)
		PArrowMgr.view:Play()
	end
	Utils.Delay(function ()
		PArrowMgr.LeaveParent()
	end,limit)
	PArrowMgr.isshow = true
end

function PArrowMgr.LeaveParent()
	PArrowMgr.isshow = false
	if PArrowMgr.view then
		PArrowMgr.view:LeaveParent()
		PArrowMgr.view:Stop()
	end
end

function PArrowMgr.Start()
end

function PArrowMgr.Over()
	PArrowMgr.LeaveParent()
end

function PArrowMgr.UpdatePos()
	if PArrowMgr.isshow then
		PArrowMgr.LeaveParent()
	end
end

function PArrowMgr.Free()
	if PArrowMgr.view then
		PArrowMgr.view:Free()
		PArrowMgr.view = nil
	end
end