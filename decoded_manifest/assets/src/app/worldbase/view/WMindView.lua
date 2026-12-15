--软性对话提示
local WMindView = class("WMindView")

function WMindView:ctor(tp)
	--对话框
	local scale = cc.p(WViewMgr.Scale, WViewMgr.Scale)
	if tp == 1 then
		self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_mind_talk", true)
		self.ivframe  = wolf.UnitUIMgr:GetUINode(self.rootview, "frame")  
		self.lbname   = wolf.UnitUIMgr:GetUINode(self.rootview, "name")  
		self.rootview:NotReleaseByParent()
		self.rootview:SetLocalScale(scale)
	end
		
	--箭头
	if tp == 2 then
		self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_mind_arrow", true)
		self.rootview:NotReleaseByParent()
		self.rootview:SetLocalScale(scale)
		self.plarrow  = wolf.UnitUIMgr:GetUINode(self.rootview, "plarrow")  
		self.plarrow:SetAnchorPoint(cc.p(0, 0))
	end

	--拖动
	if tp == 3 then
		if not UnLockMgr.GetUnLockState(UnLock.TDTX) then return end     

		local cid,aid = WCityMgr.GetSearchCity()
		if cid == 0 then
			MessageInfo.ShowMsgError("world_info_bnyd")
			return
		end
		local rect = WHandMgr.GetClickBtn(aid):GetAABBRect()
		local fm   = cc.pMul(cc.pAdd(cc.p(rect.x,rect.y),cc.p(rect.w,0)),1/WViewMgr.Scale)
		local to   = cc.pAdd(WViewMgr.GetNodePos(WRoadMgr.GetCityPos(cid)),cc.p(20,10))

		self.hand = display.newFrame()
		self.hand:NotReleaseByParent()
	    self.hand:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
	    self.hand:SetFrame("new_shouzhi")
	    self.hand:SetLocalScale(scale)
	    self.hand:SetLocalPos(fm)
	    WViewMgr.MindNd:AddChild(self.hand)

	    self.lbmind = display.newText()
	    self.lbmind:NotReleaseByParent()
	    local namedata = self.lbmind:GetTextData()
	    namedata:SetFontTemplate("ui_title")
	    namedata:SetHorAligment(HorAligment.center)
	    namedata:SetText(Utils.GetString("world_mind_tdbd"))
	    self.lbmind:SetText(namedata)
	    self.lbmind:SetLocalScale(scale)
	    self.lbmind:SetLocalPos(cc.pAdd(fm,cc.p(-650,90)))
	    WViewMgr.MindNd:AddChild(self.lbmind)

		local a = wolf.DoMoveTo:Create(1.5, to)
		local b = wolf.DoMoveTo:Create(1.5, fm)
		self.hand:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
	end
end

--显示
function WMindView:Show(item)
	--对话框
	if item.tp == 1 then
		local pos = cc.pAdd(cc.p(item.rect.x,item.rect.y),cc.p(item.rect.w,0))
		self.rootview:SetLocalPos(cc.pAdd(cc.pMul(pos,1/WViewMgr.Scale),item.pos))
		WViewMgr.MindNd:AddChildAt(self.rootview,1)
		self:RunAction(self.rootview,item.dirc)
		self.lbname:SetTextStr(item.msg)
	end

	if item.tp == 2 then
		self.rootview:Show()
		self.plarrow:SetLocalRotate(self:GetRotate(item.dirc))
		self:SetPosition(self.plarrow,self:GetRotate(item.dirc),item.msg)
		WViewMgr.MindNd:AddChild(self.rootview)

		local rect = self.plarrow:GetAABBRect()
		local pos = cc.p(item.rect.x-rect.w,item.rect.y+item.rect.h/2-rect.h/2)
		self.rootview:SetWorldPos(cc.pAdd(pos,cc.pMul(item.pos,WViewMgr.Scale)))

		self:RunAction(self.rootview,item.dirc)
	end 

	if item.tp == 4 then
		self.rootview:SetLocalPos(item.pos)
		self.plarrow:SetLocalRotate(self:GetRotate(item.dirc))
		self:SetPosition(self.plarrow,self:GetRotate(item.dirc),item.msg)
		self.rootview:Show()
		item.btn:AddChild(self.rootview)
		self:RunAction(self.rootview,item.dirc)
	end
end

--销毁
function WMindView:Free()
	if self.rootview then
		self.rootview:UnActive() 
		self.rootview = nil
	end

	if self.hand then
		self.hand:UnActive()
		self.hand = nil
	end
	
	if self.lbmind then
		self.lbmind:UnActive()
		self.lbmind = nil
	end
end

--显示
function WMindView:SetVisible(visible)
	if self.rootview then
		self.rootview:SetVisible(visible)
	end
end

--动作
function WMindView:RunAction(node,dirc)
	local fm = node:GetLocalPos()
	local to = nil
	if dirc == "R" then
		to = cc.pAdd(fm,cc.p(20,0))
	end

	if dirc == "L" then
		to = cc.pAdd(fm,cc.p(-20,0))
	end

	if dirc == "U" then
		to = cc.pAdd(fm,cc.p(0,20))
	end

	if dirc == "D" then
		to = cc.pAdd(fm,cc.p(0,-20))
	end

	local a = wolf.DoMoveTo:Create(0.8, to)
	local b = wolf.DoMoveTo:Create(0.8, fm)
	node:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
end

--获取旋转角度
function WMindView:GetRotate(dirc)
	local dircs = { ["R"] = 0,["L"] = 180,["U"] = -90,["D"] = 90}
	return dircs[dirc]
end

--设置旋转后设置位置
function WMindView:SetPosition(node,rotate,msg)
	local function AddText(msg)
		self.lbname = display.newText()
	    self.lbname:NotReleaseByParent()
	    local attr = self.lbname:GetTextData()
	    attr:SetFontTemplate("btn_yellow")
	    attr:SetText(msg)
		attr:SetRectW(node:GetRect().w)
		attr:SetRectH(node:GetRect().h)
	    attr:SetHorAligment(1)
	    self.lbname:SetText(attr)
	    self.rootview:AddChild(self.lbname)
	    return self.lbname
	end

	local rect = node:GetAABBRect()
	local midp = cc.pMul(cc.p(rect.w,rect.h),1/2)
	local ofs  = cc.p(0,0)	
	if rotate == 90 then
		ofs = cc.pMul(cc.p(0,rect.h),1/WViewMgr.Scale)
	end
	if rotate == -90 then
		ofs = cc.pMul(cc.p(rect.w,-midp.y),1/WViewMgr.Scale)
	end
	if rotate == 0 then
		ofs = cc.p(0,0)
		if msg then 
			local lbname = AddText(msg)
			lbname:SetLocalPos(cc.pMul(cc.p(-30,midp.y),1/WViewMgr.Scale))
		end
	end
	if rotate == 180 then
		ofs = cc.p(rect.w,rect.h)
		if msg then 
			local lbname = AddText(msg)
			lbname:SetLocalPos(cc.pMul(cc.p(rect.w+30,midp.y),1/WViewMgr.Scale))
		end
	end
	node:SetLocalPos(ofs)
end

return WMindView