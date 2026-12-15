PDragMgr = PDragMgr or {}
PDragMgr.__name = "PDragMgr"

PDragView = class("PDragView")

function PDragView:ctor()
	self.ivhand = display.newFrame()
	self.ivhand:NotReleaseByParent()
    self.ivhand:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
    self.ivhand:SetFrame("new_shouzhi")
    self.ivhand:SetLocalScale(PViewMgr.Scale*0.7)
    PUIMgr.UILB2:AddChild(self.ivhand)

    self.lbmind = display.newText()
    self.lbmind:NotReleaseByParent()
    local namedata = self.lbmind:GetTextData()
    namedata:SetFontTemplate("new_touxiang_caozuo")
    namedata:SetHorAligment(HorAligment.center)
    namedata:SetText(Utils.GetString("world_mind_tdbd"))
    self.lbmind:SetText(namedata)
    self.lbmind:SetLocalScale(PViewMgr.Scale*0.8)
    PUIMgr.UILB2:AddChild(self.lbmind)

    self.ivhand:Hide()
    self.lbmind:Hide()
end

function PDragView:Show(fm,to)
	self.ivhand:SetLocalPos(fm)
    self.lbmind:SetLocalPos(cc.pAdd(to,cc.p(-40,140)))
    self.ivhand:RemoveAllAction()

    self.ivhand:Show()
	self.lbmind:Show()

	local a = wolf.DoMoveTo:Create(1.5, to)
	local b = wolf.DoMoveTo:Create(1.5, fm)
	self.ivhand:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
end

function PDragView:Close()
	self.ivhand:RemoveAllAction()
	self.ivhand:Hide()
	self.lbmind:Hide()
end

function PDragView:IsVisible()
	if self.ivhand then
		return self.ivhand:IsVisible()
	end
	return false
end

--销毁
function PDragView:Free()
	if self.ivhand then
		self.ivhand:LeaveParent()
		self.ivhand:UnActive()
		self.ivhand = nil
	end
	
	if self.lbmind then
		self.lbmind:LeaveParent()
		self.lbmind:UnActive()
		self.lbmind = nil
	end
end

function PDragMgr.Init()  
end

function PDragMgr.Over() 
	PDragMgr.CloseDrag(true)
	if PDragMgr.view then
		PDragMgr.view:Free()
		PDragMgr.view = nil
	end 
end

function PDragMgr.Start()
end

function PDragMgr.Free()
	if PDragMgr.view then
		PDragMgr.view:Free()
	end 
end

function PDragMgr.ShowDrag(armyId)
	PDragMgr.armyId = armyId
	if not PDragMgr.view then
		PDragMgr.view = PDragView.new()
	end

	local cid,aid = PCityMgr.GetSearchCity()
	if cid == 0 or aid == 0 then
		MessageInfo.ShowMsgError("world_info_bnyd")
		return
	end

	local fm = PViewMgr.GetDsnPos(PHandMgr.GetArmyWldPos(aid)) 
	local to = cc.pAdd(cc.p(40,0),PViewMgr.GetScnPos(PRoadMgr.GetCityPos(cid))) 
	PDragMgr.view:Show(fm,to)
end

function PDragMgr.CloseDrag(force,armyId)
	if not force then
		if PDragMgr.armyId ~= armyId then
			return
		end
	end
	if PDragMgr.view then
		PDragMgr.view:Close()
	end 
	PDragMgr.armyId = 0
end

function PDragMgr.IsVisible()
	if PDragMgr.view then
		return PDragMgr.view:IsVisible()
	end 
	return false
end
