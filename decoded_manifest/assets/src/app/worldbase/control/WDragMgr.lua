WDragMgr = WDragMgr or {}
WDragMgr.__name = "WDragMgr"

WDragView = class("WDragView")
--引导玩家拖动部队到对应的城池
function WDragView:ctor()
	self.ivhand = display.newFrame()
	self.ivhand:NotReleaseByParent()
    self.ivhand:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
    self.ivhand:SetFrame("new_shouzhi")
    self.ivhand:SetLocalScale(WViewMgr.Scale*0.7)
    self.ivhand:SetRenderLayer(2)
    WUIMgr.UILB2:AddChild(self.ivhand)

    self.lbmind = display.newText()
    self.lbmind:NotReleaseByParent()
    local namedata = self.lbmind:GetTextData()
    namedata:SetFontTemplate("new_touxiang_caozuo")
    namedata:SetHorAligment(HorAligment.center)
    namedata:SetText(Utils.GetString("world_mind_tdbd"))
    self.lbmind:SetText(namedata)
    self.lbmind:SetLocalScale(WViewMgr.Scale*0.8)
    self.lbmind:SetRenderLayer(3)
    WUIMgr.UILB2:AddChild(self.lbmind)

    self.ivhand:Hide()
    self.lbmind:Hide()
end

function WDragView:Show(fm,to)
	self.ivhand:SetLocalPos(fm)
    self.lbmind:SetLocalPos(cc.pAdd(to,cc.p(-40,140)))
    self.ivhand:RemoveAllAction()

    self.ivhand:Show()
	self.lbmind:Show()

	local a = wolf.DoMoveTo:Create(1.5, to)
	local b = wolf.DoMoveTo:Create(1.5, fm)
	self.ivhand:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
end

function WDragView:Close()
	self.ivhand:RemoveAllAction()
	self.ivhand:Hide()
	self.lbmind:Hide()
end

function WDragView:IsVisible()
	if self.ivhand then
		return self.ivhand:IsVisible()
	end
	return false
end

--销毁
function WDragView:Free()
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

function WDragMgr.Init()  
end

function WDragMgr.Over() 
	WDragMgr.CloseDrag(true)
	if WDragMgr.view then
		WDragMgr.view:Free()
		WDragMgr.view = nil
	end 
end

function WDragMgr.Start()
end

function WDragMgr.Free()
	if WDragMgr.view then
		WDragMgr.view:Free()
	end 
end

function WDragMgr.ShowDrag(armyId)
	WRwjxMgr.SetVisible(false)
	WDragMgr.armyId = armyId
	if not WDragMgr.view then
		WDragMgr.view = WDragView.new()
	end

	local cid,aid = WCityMgr.GetSearchCity()
	if cid == 0 or aid == 0 then
		MessageInfo.ShowMsgError("world_info_bnyd")
	return
	end
    local fm = WViewMgr.GetDsnPos(WHandMgr.GetArmyWldPos(aid)) 
	local to = cc.pAdd(cc.p(40,0),WViewMgr.GetScnPos(WRoadMgr.GetCityPos(cid))) 
	WDragMgr.view:Show(fm,to)
end

function WDragMgr.CloseDrag(force,armyId)
	if not force then
		if WDragMgr.armyId ~= armyId then
			return
		end
	end
	if WDragMgr.view then
		WDragMgr.view:Close()
		WRwjxMgr.CheckRwjx()
	end 
	WDragMgr.armyId = 0
end

function WDragMgr.IsVisible()
	if WDragMgr.view then
		return WDragMgr.view:IsVisible()
	end 
	return false
end
