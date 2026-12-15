local GuideTask = class("GuideTask")

--当前进度
function GuideTask:ctor(id,module,pcfg)
	--引导id
	self.id    = id
	--进度
	self.idx   = 1
    --是否完成
	self.over  = false
	--正文引导
	self.list  = {}
	--前置引导
	self.pcfg  = pcfg
	--前置引导编号
	self.pid   = module.pid

	self.pcnt  = 0
	if type(self.pid) == "number" then
		self.list[1] = (require "src.app.guide.GuideItem").new(pcfg[self.pid],self)
		self.pcnt = 1
	end
	--引导列表
	for idx,item in ipairs(module.item) do
		self.list[idx+self.pcnt] = (require "src.app.guide.GuideItem").new(item,self)
	end
	--引数
	self.cnt   = table.GetN(self.list)  
end

--进度更新
function GuideTask:DriveIdx(cover)
	self.idx = self.idx + 1
	GLog("Guide Progress:".. #self.list,self.id.."-"..self.idx)
	GuideMgr.SetDtlPid(self.id.."-"..self.idx)
	
	if self.idx > #self.list then
		--
		if cover ~= nil and cover == false then
			GuideMgr.inGuide = false
		end
		--
		GLog(self.id.."completed")
		self.over,self.idx = true,1
		GuideMgr.SetDtlPid((tonumber(self.id)+10).."-1")
		GuideMgr.curpid = GuideMgr.PopQuene()
		--
		if GuideMgr.hasUpgrade then
			GuideMgr.CheckGuideCondition()
		end
	end
end

--当前进度的引导
function GuideTask:GetCurTask()
	local item = self.list[self.idx]
	if item and item.pre then
		if item.to == PageMgr.GetCurPageName() then
			self.idx = self.idx + 1
			return self:GetCurTask()
		else
			return item
		end
	end
	return item
end

--设置当前进度的引导
function GuideTask:SetCurIdx()
	self.idx = self.idx + 1
end

--获取当前进度的引导
function GuideTask:GetCurIdx()
	return self.idx
end

--获取当前的进度
function GuideTask:ChgId2Indx(pid)
	for idx,item in ipairs(self.list) do
		if item.tid and item.tid == pid then
			return idx
		end
	end
	return 1
end

--排序(排除已经走过引导)
function GuideTask:SortItems()
	local pid = GuideMgr.GetCurPid()
	local idx = tonumber(string.sub(tostring(pid),4,5))
	if idx == 1 then return end

	local tmplist = clone(self.list)
	local merges  = {}
	local function IsInTab(idx)
		for k,v in pairs(merges) do
			if v == idx then
				return true
			end
		end
		return false
	end
	for idx,item in ipairs(tmplist) do
		if item.tid > 0 and item.tid < GuideMgr.curpid and #item.binds > 0 then
			for i,v in ipairs(item.binds) do
				if not IsInTab(v + self.pcnt) then
					merges[#merges+1] = v + self.pcnt
				end
			end
		end
	end
	for idx=#merges,1,-1 do
		table.remove(self.list,merges[idx])
	end
end

return GuideTask
